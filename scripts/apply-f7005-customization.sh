#!/usr/bin/env bash
# F7005MV3 云端构建定制（精简纯打印分支）：
# 1. 把纯打印 + Carbon 配置片段幂等注入 zte_f7005mv3.config
# 2. 把 ZTE 出厂默认主题从 Design 改为 Carbon
# 3. 从镜像包列表移除 Design，Bootstrap 仅作为兜底主题
set -euo pipefail

ZWRT_DIR="${1:?Usage: apply-f7005-customization.sh <zwrt_dir> [builder_dir]}"
BUILDER_DIR="${2:-$PWD}"
PROFILE="zte_f7005mv3"
PROFILE_CFG="$BUILDER_DIR/configs/${PROFILE}.config"
FRAGMENT="$BUILDER_DIR/configs/${PROFILE}-openclash-carbon.config"

[ -d "$ZWRT_DIR" ] || { echo "ZWRT_DIR not found: $ZWRT_DIR" >&2; exit 1; }
[ -f "$PROFILE_CFG" ] || { echo "Profile config not found: $PROFILE_CFG" >&2; exit 1; }
[ -f "$FRAGMENT" ] || { echo "Custom fragment not found: $FRAGMENT" >&2; exit 1; }

echo "=== Inject print-server/Carbon fragment into $PROFILE_CFG ==="
python3 - "$PROFILE_CFG" "$FRAGMENT" <<'PY'
from pathlib import Path
import sys

cfg_path = Path(sys.argv[1])
fragment = Path(sys.argv[2]).read_text(encoding="utf-8").strip()
start = "# >>> F7005 OpenClash Carbon customization >>>"
end = "# <<< F7005 OpenClash Carbon customization <<<"

text = cfg_path.read_text(encoding="utf-8")
block = f"{start}\n{fragment}\n{end}\n"

if start in text and end in text:
    before = text.split(start, 1)[0]
    after = text.split(end, 1)[1]
    text = before + block + after
else:
    if text and not text.endswith("\n"):
        text += "\n"
    text += "\n" + block

cfg_path.write_text(text, encoding="utf-8")
PY

echo "=== Replace ZTE default theme migration with Carbon ==="
THEME_SCRIPT="$ZWRT_DIR/target/linux/zte/zx279133/base-files/etc/uci-defaults/99-zx279133-theme"
if [ ! -f "$THEME_SCRIPT" ]; then
  echo "Missing ZTE theme script: $THEME_SCRIPT" >&2
  exit 1
fi
cat > "$THEME_SCRIPT" <<'EOF'
#!/bin/sh
# F7005MV3: fresh installs and old Design/Bootstrap defaults migrate to Carbon.
# User-selected third-party themes are left untouched.
marker="$(uci -q get luci.main.zx279133_theme)"
current="$(uci -q get luci.main.mediaurlbase)"

if [ "$marker" = carbon-v1 ] && [ "$current" = /luci-static/carbon ]; then
	exit 0
fi

case "$current" in
	""|/luci-static/design|/luci-static/bootstrap)
		uci -q set luci.main.mediaurlbase=/luci-static/carbon
		uci -q set luci.main.zx279133_theme=carbon-v1
		uci -q commit luci
		;;
esac

exit 0
EOF
chmod +x "$THEME_SCRIPT"

echo "=== Remove Design theme + ZTE business pages / NPU SQM from image package lists ==="
# Lean print build: strip board-default ZTE management LuCI pages and the NPU
# QoS/SQM stack. These are hard-coded in the ZTE_ONU_COMMON_PACKAGES make var,
# so they must be deleted from the .mk list — .config comments cannot disable them.
STRIP_PACKAGES=(
  # themes
  luci-theme-design
  # ZTE PON management page
  luci-app-zte-pon luci-i18n-zte-pon-zh-cn
  zte-pon-tools
  # NPU QoS / Smart SQM stack
  npu-qos sqm-npu-policy luci-app-zte-sqm luci-i18n-zte-sqm-zh-cn
)
for IMAGE_MK in \
  "$ZWRT_DIR/target/linux/zte/image/routers.mk" \
  "$ZWRT_DIR/target/linux/zte/image/pon-onus.mk"; do
  if [ -f "$IMAGE_MK" ]; then
    python3 - "$IMAGE_MK" "${STRIP_PACKAGES[@]}" <<'PY'
import re, sys
from pathlib import Path

path = Path(sys.argv[1])
pkgs = sys.argv[2:]
text = path.read_text(encoding="utf-8")
for pkg in pkgs:
    text = re.sub(r"(^|[ \t])" + re.escape(pkg) + r"(?=[ \t]|$)", "", text, flags=re.M)
text = re.sub(r"[ \t]{2,}", " ", text)
path.write_text(text, encoding="utf-8")
PY
    echo "patched: $IMAGE_MK"
  else
    echo "WARN: image makefile not found: $IMAGE_MK" >&2
  fi
done

echo "=== Reassign first port (nppt lan1) to WAN ==="
DTS="$ZWRT_DIR/target/linux/zte/files/arch/arm64/boot/dts/zte/zx279133-zte-f7005mv3.dts"
if [ -f "$DTS" ]; then
  python3 - "$DTS" <<'PY'
from pathlib import Path
import sys, re

p = Path(sys.argv[1])
text = p.read_text(encoding="utf-8")
# The &nppt node (2.5G RTL8221B) is the first port; relabel it lan1 -> wan.
# Only touch the nppt node label, not the LED `function = "lan1"` entries.
new = re.sub(r'(&nppt\s*\{\s*\n\s*label = )"lan1"', r'\1"wan"', text)
if new == text:
    raise SystemExit("nppt lan1 label not found in DTS")
p.write_text(new, encoding="utf-8")
PY
  echo "patched DTS: nppt lan1 -> wan"
else
  echo "WARN: DTS not found: $DTS" >&2
fi

echo "=== Deploy print-server branding (hostname + custom logo) ==="
BOARD_BASE="$ZWRT_DIR/target/linux/zte/zx279133/base-files"
BRAND_UCI="$BOARD_BASE/etc/uci-defaults"
BRAND_WWW="$BOARD_BASE/www/luci-static/carbon/custom"
mkdir -p "$BRAND_UCI" "$BRAND_WWW"
cp "$BUILDER_DIR/branding/uci-defaults/30-print-server-brand" "$BRAND_UCI/30-print-server-brand"
chmod +x "$BRAND_UCI/30-print-server-brand"
cp "$BUILDER_DIR/branding/luci-static/carbon/custom/logo.svg" "$BRAND_WWW/logo.svg"
echo "branding deployed: hostname + logo.svg"

echo "=== F7005 customization applied ==="
