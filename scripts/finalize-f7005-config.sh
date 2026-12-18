#!/usr/bin/env bash
# make defconfig 后强制关闭会被默认值重新打开的选项，并校验纯打印固件关键包。
set -euo pipefail

ZWRT_DIR="${1:?Usage: finalize-f7005-config.sh <zwrt_dir>}"
CONFIG="$ZWRT_DIR/.config"

[ -f "$CONFIG" ] || { echo "Missing .config: $CONFIG" >&2; exit 1; }

echo "=== Force F7005 print-server options after defconfig ==="
sed -i 's/^CONFIG_PACKAGE_luci-theme-design=y$/# CONFIG_PACKAGE_luci-theme-design is not set/' "$CONFIG"
sed -i '/^CONFIG_DEFAULT_luci-theme-design=y$/d' "$CONFIG"

# Lean print build: force-disable proxy / retired plugins even if upstream defaults
# or dependency selection re-enable them after `make defconfig`.
for pkg in \
  luci-app-openclash luci-i18n-openclash-zh-cn \
  luci-app-flowproxy luci-i18n-flowproxy-zh-cn flowproxy \
  luci-app-prism luci-i18n-prism-zh-cn prism \
  luci-app-prism-rs luci-i18n-prism-rs-zh-cn pig \
  luci-app-zte-pon luci-i18n-zte-pon-zh-cn zte-pon-tools \
  luci-app-zte-sqm luci-i18n-zte-sqm-zh-cn npu-qos sqm-npu-policy; do
  sed -i "s/^CONFIG_PACKAGE_${pkg}=y\$/# CONFIG_PACKAGE_${pkg} is not set/" "$CONFIG"
  sed -i "s/^CONFIG_PACKAGE_${pkg}=m\$/# CONFIG_PACKAGE_${pkg} is not set/" "$CONFIG"
done

REQUIRED_PACKAGES=(
  # Chinese UI
  luci-i18n-base-zh-cn
  # Base system / maintenance
  luci-app-fwupdate
  luci-app-ttyd
  curl
  ca-bundle
  # Carbon theme
  luci-theme-carbon
  luci-i18n-carbon-zh-cn
  flock
  # Print server (9100 RAW)
  kmod-usb-printer
  p910nd
  luci-app-p910nd
  usbutils
)

missing=0
for pkg in "${REQUIRED_PACKAGES[@]}"; do
  if ! grep -Eq "^CONFIG_PACKAGE_${pkg}=y$" "$CONFIG"; then
    echo "MISSING: CONFIG_PACKAGE_${pkg}=y" >&2
    missing=1
  fi
done

if grep -q '^CONFIG_PACKAGE_luci-theme-design=y$' "$CONFIG"; then
  echo "luci-theme-design remains enabled" >&2
  missing=1
fi

if [ "$missing" -ne 0 ]; then
  echo "=== Relevant .config lines ===" >&2
  grep -E 'carbon|design|p910|usb-printer|usbutils|fwupdate|ttyd|curl|ca-bundle|flock' "$CONFIG" >&2 || true
  exit 1
fi

echo "=== F7005 print-server config verification passed ==="
grep -E '^(CONFIG_PACKAGE_kmod-usb-printer|CONFIG_PACKAGE_p910nd|CONFIG_PACKAGE_luci-app-p910nd|CONFIG_PACKAGE_luci-theme-carbon|CONFIG_PACKAGE_usbutils)=' "$CONFIG" || true
