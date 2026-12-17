# PT1500-H01 ImmortalWrt 云编译（v2，全新重建）

面向友华 PT1500-H01（RTL9617C / Taurus）的最小可用 ImmortalWrt 固件云编译配置。

## 来源与分支
- 源码：`https://github.com/crysister/rtl9617c-immortalwrt`（`master`）
- Target：`rtl9617c` / `generic`
- Device profile：`youhua_pt1500_h01_2p5g`
- 配置符号：`CONFIG_TARGET_rtl9617c_generic_DEVICE_youhua_pt1500_h01_2p5g=y`

## v2 修正的两个根因
1. **不再用 `make olddefconfig`**：OpenWrt 没有 olddefconfig 目标，它会落入万能规则并触发交互式 `menuconfig`（无 TTY 时报 `Error opening terminal: unknown.`）。改为标准 `make defconfig`。
2. **不再 `feeds install -a`**：只安装所需包（luci、luci-theme-argon、luci-app-rtl9617c-pon、rtl9617c-pon-control、rtl9617c-pe-offload），避免拉入无关包（video/qt5、fwknop、rtl9617c qos v1/v2、openwrt-fttr）的 Kconfig 递归依赖错误。
3. 修正设备 profile 符号（应为 `CONFIG_TARGET_rtl9617c_generic_DEVICE_youhua_pt1500_h01_2p5g=y`）。

## 不可裁剪项（diy.sh / verify.sh 双重校验）
- PE 硬件卸载：`rtl9617c-pe-offload` + `kmod-rtl9617c-pe`，编译期生成 `pe-offload.bin`
- AES 硬件加密：内核内建 `CONFIG_CRYPTO_DEV_REALTEK_TAURUS` + `CONFIG_CRYPTO_AES_ARM64*`

## 产物
- `pt1500-h01-firmware`：`*-squashfs-sysupgrade.itb`、`*-initramfs-recovery.itb`
- `pt1500-h01-ipk`：同次编译的全套 ipk
- `pt1500-h01-config`：`.config` 与 manifest
