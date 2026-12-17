#!/usr/bin/env bash
# make defconfig 后强制关闭会被默认值重新打开的选项，并校验关键包。
set -euo pipefail

ZWRT_DIR="${1:?Usage: finalize-f7005-config.sh <zwrt_dir>}"
CONFIG="$ZWRT_DIR/.config"

[ -f "$CONFIG" ] || { echo "Missing .config: $CONFIG" >&2; exit 1; }

echo "=== Force F7005 custom options after defconfig ==="
sed -i 's/^CONFIG_RUBY_ENABLE_YJIT=y$/# CONFIG_RUBY_ENABLE_YJIT is not set/' "$CONFIG"
sed -i 's/^CONFIG_PACKAGE_luci-theme-design=y$/# CONFIG_PACKAGE_luci-theme-design is not set/' "$CONFIG"
sed -i '/^CONFIG_DEFAULT_luci-theme-design=y$/d' "$CONFIG"

# User requested OpenClash only: force-disable FlowProxy, Prism and the legacy
# Prism RS (pig) UI/core even if upstream defaults or dependency selection
# re-enable them after `make defconfig`.
for pkg in \
  luci-app-flowproxy luci-i18n-flowproxy-zh-cn flowproxy \
  luci-app-prism luci-i18n-prism-zh-cn prism \
  luci-app-prism-rs luci-i18n-prism-rs-zh-cn pig; do
  sed -i "s/^CONFIG_PACKAGE_${pkg}=y\$/# CONFIG_PACKAGE_${pkg} is not set/" "$CONFIG"
  sed -i "s/^CONFIG_PACKAGE_${pkg}=m\$/# CONFIG_PACKAGE_${pkg} is not set/" "$CONFIG"
done

REQUIRED_PACKAGES=(
  luci-app-openclash
  luci-compat
  luci-i18n-base-zh-cn
  dnsmasq-full
  dnsmasq_full_nftset
  bash
  curl
  ca-bundle
  ip-full
  ruby
  ruby-yaml
  kmod-npu-tun
  unzip
  kmod-inet-diag
  kmod-nft-tproxy
  kmod-usb-net
  kmod-usb-net-cdc-ether
  kmod-usb-net-cdc-subset
  kmod-usb-net-cdc-eem
  kmod-usb-net-rndis
  kmod-usb-net-cdc-ncm
  kmod-usb-net-ipheth
  usbutils
  coreutils
  coreutils-nohup
  libcap
  libcap-bin
  luci-theme-carbon
  luci-i18n-carbon-zh-cn
  flock
)

missing=0
for pkg in "${REQUIRED_PACKAGES[@]}"; do
  if ! grep -Eq "^CONFIG_PACKAGE_${pkg}=y$" "$CONFIG"; then
    echo "MISSING: CONFIG_PACKAGE_${pkg}=y" >&2
    missing=1
  fi
done

if grep -q '^CONFIG_RUBY_ENABLE_YJIT=y$' "$CONFIG"; then
  echo "CONFIG_RUBY_ENABLE_YJIT remains enabled" >&2
  missing=1
fi

if grep -q '^CONFIG_PACKAGE_luci-theme-design=y$' "$CONFIG"; then
  echo "luci-theme-design remains enabled" >&2
  missing=1
fi

if [ "$missing" -ne 0 ]; then
  echo "=== Relevant .config lines ===" >&2
  grep -E 'openclash|carbon|design|dnsmasq|nft-tproxy|ruby|luci-compat|coreutils|libcap|flock|npu-tun' "$CONFIG" >&2 || true
  exit 1
fi

echo "=== F7005 config verification passed ==="
grep -E '^(CONFIG_PACKAGE_luci-app-openclash|CONFIG_PACKAGE_luci-theme-carbon|CONFIG_PACKAGE_dnsmasq-full|CONFIG_PACKAGE_kmod-npu-tun|CONFIG_PACKAGE_kmod-nft-tproxy|CONFIG_RUBY_ENABLE_YJIT|CONFIG_PACKAGE_luci-theme-design)=' "$CONFIG" || true
