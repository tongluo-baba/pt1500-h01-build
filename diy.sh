#!/bin/bash
# Runs inside the cloned ImmortalWrt source tree (cwd = source root).
# $1 = absolute path to this repo's seed.config
#
# IMPORTANT: OpenWrt has no "olddefconfig" target. `make olddefconfig` falls through
# to the catch-all pattern rule, which unconditionally runs interactive menuconfig
# (because the seed lacks CONFIG_HAVE_DOT_CONFIG) and dies with
# "Error opening terminal: unknown." in a headless runner. Use `make defconfig`.
set -e

SEED="$1"

echo "===== [diy] apply seed config ====="
cp "$SEED" .config

echo "===== [diy] run make defconfig ====="
make defconfig

echo "===== [diy] verify mandatory OpenWrt config ====="
check() {
  if grep -qx "$1" .config; then
    echo "  OK: $2"
  else
    echo "  FAIL: $2 (expected line: $1)"
    exit 1
  fi
}

check 'CONFIG_TARGET_rtl9617c=y'                               'target rtl9617c'
check 'CONFIG_TARGET_rtl9617c_generic=y'                       'subtarget generic'
check 'CONFIG_TARGET_rtl9617c_generic_DEVICE_youhua_pt1500_h01_2p5g=y' 'PT1500-H01 device profile'
check 'CONFIG_PACKAGE_rtl9617c-pon-control=y'                  'PON control (rtl9617c-pon-control)'
check 'CONFIG_PACKAGE_rtl9617c-pe-offload=y'                   'PE hardware offload (rtl9617c-pe-offload)'
check 'CONFIG_PACKAGE_kmod-rtl9617c-pe=y'                      'PE kernel driver (kmod-rtl9617c-pe)'
check 'CONFIG_PACKAGE_luci=y'                                  'LuCI web UI'
check 'CONFIG_PACKAGE_luci-app-rtl9617c-pon=y'                 'LuCI PON app'
check 'CONFIG_PACKAGE_luci-theme-argon=y'                      'LuCI argon theme'

echo "===== [diy] verify AES built-in kernel symbols in target config ====="
for sym in \
  CONFIG_CRYPTO_DEV_REALTEK_TAURUS \
  CONFIG_CRYPTO_AES_ARM64 \
  CONFIG_CRYPTO_AES_ARM64_CE
do
  if grep -qx "${sym}=y" target/linux/rtl9617c/config-6.18; then
    echo "  OK: ${sym}=y (target/linux/rtl9617c/config-6.18)"
  else
    echo "  FAIL: ${sym}=y missing from target/linux/rtl9617c/config-6.18"
    exit 1
  fi
done

echo "=== critical OpenWrt config verified ==="
grep -E '^(CONFIG_TARGET_rtl9617c|CONFIG_TARGET_.*DEVICE_youhua_pt1500_h01|CONFIG_PACKAGE_(rtl9617c|kmod-rtl9617c|luci|omcproxy))' .config
