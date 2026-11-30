#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

# Modify default IP
sed -i 's/192.168.1.1/192.168.6.1/g' package/base-files/files/bin/config_generate

# Modify default theme
#sed -i 's/luci-theme-bootstrap/luci-theme-argon/g' feeds/luci/collections/luci/Makefile

# Modify hostname
#sed -i 's/OpenWrt/P3TERX-Router/g' package/base-files/files/bin/config_generate

# ------------------------------------------------------------------
# 1. 无线日志级别降为 0（减少刷屏，登录可见）
#
#    新驱动用 ucode 版 mtwifi-cfg-ucode，没有 Lua 版的
#    'wireless_add_vif ... iwpriv set Debug=0' 钩子。
#    ucode 版在 driver.uc 里提供了现成的 exec_iwpriv()，
#    且 apply_runtime_hooks() 在每个 AP 接口起来时被调用。
#    在 case "ap": 后插入一行，对该接口执行 Debug=0。
# ------------------------------------------------------------------
DRIVER_UC="package/mtk/applications/mtwifi-cfg-ucode/files/usr/share/ucode/mtwifi/driver.uc"
if [ -f "$DRIVER_UC" ]; then
  if grep -q 'exec_iwpriv(mtwifi_ifname, "Debug", "0")' "$DRIVER_UC"; then
    echo "[1] Debug=0 已存在，跳过"
  elif grep -q 'export function apply_runtime_hooks' "$DRIVER_UC" && grep -q 'case "ap":' "$DRIVER_UC"; then
    sed -i '/^[[:space:]]*case "ap":/a\			exec_iwpriv(mtwifi_ifname, "Debug", "0");' "$DRIVER_UC"
    echo "[1] driver.uc 已加入 iwpriv Debug=0（AP 接口建立时执行）"
  else
    echo "[1] !! 警告: driver.uc 锚点变化，跳过（请人工检查）"
  fi
else
  echo "[1] !! 警告: $DRIVER_UC 不存在，跳过"
fi

# ====== Slim down: ea0326gmp 只保留 squashfs-sysupgrade.itb ======
# 原理：initramfs-recovery.itb 由 KERNEL_INITRAMFS 链生成；把它置空即可
# 同时阻止编译 initramfs 内核和生成 recovery.itb，不影响 sysupgrade.itb。
# ARTIFACTS 三行仍删除，避免 preloader/bl31 缺失导致打包报错。
MK="target/linux/mediatek/image/filogic.mk"
if [ -f "$MK" ]; then
  sed -i '/^define Device\/nokia_ea0326gmp$/,/^endef$/ {
    /^  KERNEL_INITRAMFS_SUFFIX := -recovery.itb$/d
    /^  KERNEL_INITRAMFS := kernel-bin | lzma | \\$/ {
      s/.*/  KERNEL_INITRAMFS :=/
      n
      d
    }
    /ARTIFACTS := preloader.bin bl31-uboot.fip/d
    /ARTIFACT\/preloader.bin/d
    /ARTIFACT\/bl31-uboot.fip/d
  }' "$MK"
  echo "---- ea0326gmp device (initramfs + artifacts removed) ----"
  sed -n '/define Device\/nokia_ea0326gmp/,/^endef/p' "$MK"
fi

# ------------------------------------------------------------------
# 1. 无线日志级别降为 0（减少刷屏，登录可见）
#
#    新驱动用 ucode 版 mtwifi-cfg-ucode，没有 Lua 版的
#    'wireless_add_vif ... iwpriv set Debug=0' 钩子。
#    ucode 版在 driver.uc 里提供了现成的 exec_iwpriv()，
#    且 apply_runtime_hooks() 在每个 AP 接口起来时被调用。
#    在 case "ap": 后插入一行，对该接口执行 Debug=0。
# ------------------------------------------------------------------
DRIVER_UC="package/mtk/applications/mtwifi-cfg-ucode/files/usr/share/ucode/mtwifi/driver.uc"
if [ -f "$DRIVER_UC" ]; then
  if grep -q 'exec_iwpriv(mtwifi_ifname, "Debug", "0")' "$DRIVER_UC"; then
    echo "[1] Debug=0 已存在，跳过"
  elif grep -q 'export function apply_runtime_hooks' "$DRIVER_UC" && grep -q 'case "ap":' "$DRIVER_UC"; then
    sed -i '/^[[:space:]]*case "ap":/a\			exec_iwpriv(mtwifi_ifname, "Debug", "0");' "$DRIVER_UC"
    echo "[1] driver.uc 已加入 iwpriv Debug=0（AP 接口建立时执行）"
  else
    echo "[1] !! 警告: driver.uc 锚点变化，跳过（请人工检查）"
  fi
else
  echo "[1] !! 警告: $DRIVER_UC 不存在，跳过"
fi
