#!/bin/bash
# Post-build verification. $1 = absolute path to the ImmortalWrt source tree.
set -e

SRC="$1"
FW_DIR="$SRC/bin/targets/rtl9617c/generic"

echo "===== [verify] firmware images ====="
ls -lh "$FW_DIR"/*.itb
compgen -G "$FW_DIR/*squashfs-sysupgrade.itb" >/dev/null || { echo "FAIL: sysupgrade.itb missing"; exit 1; }
compgen -G "$FW_DIR/*initramfs-recovery.itb" >/dev/null || { echo "FAIL: recovery itb missing"; exit 1; }

MANIFEST=$(ls "$FW_DIR"/*.manifest | head -n1)
[ -s "$MANIFEST" ] || { echo "FAIL: manifest missing"; exit 1; }
echo "manifest: $MANIFEST"
echo "===== [verify] required packages in manifest ====="
for pkg in rtl9617c-pe-offload kmod-rtl9617c-pe rtl9617c-pon-control luci-app-rtl9617c-pon luci; do
  if grep -qE "^${pkg}([[:space:]]|$)" "$MANIFEST"; then
    echo "  OK: $pkg"
  else
    echo "  FAIL: package missing from manifest: $pkg"
    exit 1
  fi
done

echo "===== [verify] AES hardware crypto compiled into kernel ====="
KCFG=$(find "$SRC/build_dir" -path '*/linux-rtl9617c_generic/linux-*/.config' -print -quit)
if [ -z "$KCFG" ]; then
  KCFG=$(find "$SRC/build_dir" -path '*linux-rtl9617c_generic*' -name .config -print -quit)
fi
[ -n "$KCFG" ] || { echo "FAIL: compiled kernel .config not found"; exit 1; }
echo "kernel config: $KCFG"
for sym in \
  CONFIG_CRYPTO_DEV_REALTEK_TAURUS \
  CONFIG_CRYPTO_AES_ARM64 \
  CONFIG_CRYPTO_AES_ARM64_CE
do
  grep -qx "${sym}=y" "$KCFG" || { echo "FAIL: ${sym}=y not present in compiled kernel config"; exit 1; }
  echo "  OK: ${sym}=y"
done

echo "===== [verify] PE bare-metal firmware built from source ====="
PEBIN=$(find "$SRC/build_dir" -name 'pe-offload.bin' -print -quit)
[ -n "$PEBIN" ] || { echo "FAIL: pe-offload.bin not found in build_dir"; exit 1; }
ls -lh "$PEBIN"
echo "===== all post-build verifications passed ====="
