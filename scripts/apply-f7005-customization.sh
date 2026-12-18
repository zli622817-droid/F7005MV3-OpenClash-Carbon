#!/usr/bin/env bash
# F7005MV3 云端构建叠加（上游基线保留，只加三样）：
# 1. 把 Carbon 主题 + 中文界面配置片段幂等注入 zte_f7005mv3.config
# 2. 把出厂默认主题迁移到 Carbon（Design/Bootstrap 仍作为上游包保留）
# 3. 部署打印服务器品牌名（主机名），保留主题默认 logo
# 上游默认包、业务页、驱动和网口角色均不裁剪。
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
start = "# >>> F7005 print-server Carbon overlay >>>"
end = "# <<< F7005 print-server Carbon overlay <<<"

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

echo "=== Remove Design theme from F7005 image package lists ==="
for IMAGE_MK in \
  "$ZWRT_DIR/target/linux/zte/image/routers.mk" \
  "$ZWRT_DIR/target/linux/zte/image/pon-onus.mk"; do
  if [ -f "$IMAGE_MK" ]; then
    python3 - "$IMAGE_MK" <<'PY'
import re
import sys
from pathlib import Path

path = Path(sys.argv[1])
text = path.read_text(encoding="utf-8")
text = re.sub(r"(^|[ \t])luci-theme-design(?=[ \t]|$)", "", text, flags=re.M)
text = re.sub(r"[ \t]{2,}", " ", text)
path.write_text(text, encoding="utf-8")
PY
    echo "patched: $IMAGE_MK"
  else
    echo "WARN: image makefile not found: $IMAGE_MK" >&2
  fi
done

# Apart from the Design theme (removed above), upstream board-default packages,
# drivers and port roles are kept as-is. The F7005MV3 DTS keeps all four ports
# as LAN (nppt=lan1, lan2/lan3/lan4) with no dedicated WAN port. This build only
# overlays the Carbon theme, the Chinese UI, and the print-server branding on
# top of the ZWRT baseline.

echo "=== Deploy print-server hostname branding (theme default logo kept) ==="
BOARD_BASE="$ZWRT_DIR/target/linux/zte/zx279133/base-files"
BRAND_UCI="$BOARD_BASE/etc/uci-defaults"
mkdir -p "$BRAND_UCI"
cp "$BUILDER_DIR/branding/uci-defaults/30-print-server-brand" "$BRAND_UCI/30-print-server-brand"
chmod +x "$BRAND_UCI/30-print-server-brand"
echo "branding deployed: hostname only; Carbon/upstream default logo kept"

echo "=== F7005 customization applied ==="
