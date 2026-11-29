# 长虹 C02 (H59MB) LineageOS 14.1

[简体中文](README.md) | [English](README_EN.md) | [日本語](README_JA.md)

长虹 C02（代号 `H59MB`，MSM8909 / ARMv7 / 480×854 / 1GB RAM）的 LineageOS 14.1（Android 7.1.2）移植仓库。

[![最新发行](https://img.shields.io/github/v/release/xilin883/H59MB-lineage14.1?label=Release&logo=github)](https://github.com/xilin883/H59MB-lineage14.1/releases/latest)
[![LineageOS](https://img.shields.io/badge/LineageOS-14.1-167C80.svg?logo=lineageos)](https://lineageos.org/)
[![Android](https://img.shields.io/badge/Android-7.1.2-3DDC84.svg?logo=android)](https://www.android.com/)
[![Kernel](https://img.shields.io/badge/Kernel-3.10.107-blue.svg?logo=linux)](https://www.kernel.org/)
[![设备](https://img.shields.io/badge/Device-Changhong%20C02-orange.svg)](https://github.com/xilin883/H59MB-lineage14.1)

## 特性

1. 基于 3.10.107 内核源码适配，集成 **SukiSU**（Manual Hook），`user` 编译模式下默认 SELinux Enforcing。
2. 相机：复用原厂 YunOS 的 `camera.msm8909.so`（HAL1），修复闪光灯 `SL610W1D` 检测。
3. 传感器：修正 bma2x2 驱动对 **BMA220**（chip_id `0xDD`）的支持，加速度计/自动旋转正常。
4. WebView：替换为修复后的 `52.0.2743.100`（原树包缺 `classes.dex`，会导致浏览器闪退）。
5. 修复热重启死锁（移除 `dbg_step()` 写 `misc` 分区的逻辑）。
6. Wi-Fi、蓝牙、双卡 RIL、音频、触摸均已正常工作。

## 兼容状态

- 目标设备：长虹 C02（`H59MB`），MSM8909（ARMv7），480×854，1GB RAM。
- 系统：LineageOS 14.1 / Android 7.1.2，`user` 构建默认 Enforcing。
- 内核：3.10.107 + SukiSU（Manual Hook）。
- 硬件说明：本机**只有加速度计**（BMA220）；光感（AP3426 0x1e）与磁力计（AK09911 0x0c）未焊，相关 DT 节点已移除。

## 仓库结构

```text
├── device/changhong/H59MB/                         # 设备树（含原厂相机 HAL / sensor / chromatix / jpeg 等 blobs）
├── device/changhong/msm8909-common/                # 公共设备树（SELinux 策略、内核编译配置等）
├── external/chromium-webview/prebuilt/arm/         # 修复后的 WebView 52.0.2743.100
├── patches/frameworks_av/                          # libcameraservice 的 YunOS 回调补丁
└── patches/kernel/                                 # 内核改动 diff 及新增文件（KernelSU、ST7701 dtsi、defconfig 等）
```

## 编译步骤

1. **放置设备树**  
   将 `device/changhong/H59MB` 和 `device/changhong/msm8909-common` 复制到 LineageOS 14.1 源码树的 `device/changhong/` 目录下。

2. **替换预编译 WebView**  
   用本仓库的 `external/chromium-webview/prebuilt/arm/webview.apk` 覆盖源码树同路径文件。

3. **打补丁**
   ```bash
   # frameworks/av 相机回调补丁
   git -C frameworks/av apply patches/frameworks_av/0001-libcameraservice-yunos-callbacks.patch

   # 内核补丁与新增文件（KernelSU、ST7701 面板 dtsi、h59mb_defconfig、BMA220 修复）
   git -C kernel/changhong/H59MB apply patches/kernel/0001-h59mb-kernel.patch
   git -C kernel/changhong/H59MB apply patches/kernel/0002-bma220-accel.patch
   cp -a patches/kernel/files/. kernel/changhong/H59MB/
   ```

4. **开始编译**  
   内核配置使用 `arch/arm/configs/h59mb_defconfig`（3.10.107 + SukiSU Manual Hook）：
   ```bash
   source build/envsetup.sh
   lunch lineage_H59MB-user      # 正式版；调试请用 lineage_H59MB-userdebug
   make -j16
   ```

## 内核补丁说明

| 补丁 | 内容 |
|------|------|
| `0001-h59mb-kernel.patch` | KernelSU、ST7701 面板 dtsi、`h59mb_defconfig`、闪光灯/触摸/扬声器等板级适配 |
| `0002-bma220-accel.patch` | bma2x2 驱动新增 BMA220（`0xDD`）支持，修复加速度计 |
| `frameworks_av/0001-...` | `CameraHardwareInterface.h` 补 `set_yunos_CallBacks`，修正 YunOS HAL1 的 4 字节偏移 |

## SukiSU 管理器

管理器 APK 已预置在  + "xtras/ksu/SukiSU-v4.3.0-r2.apk" + （v4.3.0-r2 / 41150-6）：

- 签名证书 SHA-256 为  + "40da80a59d170caa950cf15c18c454d47a39b26989d8b640ecd745ba71bf5dc" + （"ssu_fixed local re-sign"），与本仓库内核  + "drivers/kernelsu" +  中  + "pk_sign_keys[]" +  白名单一致；
- 安装后打开即可管理 root；若换用其他签名/版本的管理器，内核会拒绝识别。

## 故障排除

1. **自动旋转不工作？**  
   确认内核已应用 `0002-bma220-accel.patch`；`dmesg | grep bma` 应看到 `bma2x2-accel 1-000a: BMA2x2 driver probe successfully`。

2. **相机/闪光灯异常？**  
   确认已使用仓库内的 `camera.msm8909.so` 并打好 frameworks/av 补丁；闪光灯节点为 `SL610W1D`。

3. **关机/热重启卡死？**  
   确认内核补丁已包含 `dbg_step()` 的移除（`0001` 补丁内）。

4. **SELinux 相关拒绝？**  
   `user` 版全程 Enforcing；legacy HAL1 合并进 `mediaserver`，其对 `/data/misc/camera` 的访问已放行。`kernel.te` 的 misc 规则与 TWRP 的 permissive recovery 仅限 `userdebug`。

## 适配记录（踩坑）

- **相机**：复用原厂 YunOS 的 `camera.msm8909.so`（HAL1），在 `CameraHardwareInterface.h` 中补入 `set_yunos_CallBacks` 修正 YunOS 造成的 4 字节偏移。
- **闪光灯**：`SL610W1D`，在 DTS 中补全 `led_flash0` / `flashlight` 节点，恢复 `CameraFlashlight` 检测。
- **加速度计**：`bosch@0a` 实际焊的是 **BMA220**（chip_id `0xDD`），而内核 bma2x2 驱动只认 `0xFA/0xF9/0xF8/0xFB/0xEA`，probe 报 `mismatch chip_id:221`。在 `sensor_type_map` 补入 BMA220（按 BMA222E 类型/分辨率 `0.153125`）后正常。
- **热重启死锁**：移除 `dbg_step()` 往 `misc` 分区（`mmcblk0p13`）写日志的逻辑（关机阶段 mmc 已 shutdown，`O_SYNC` 写入会卡死）。
- **SELinux**：`user` 版全程 Enforcing，详见上节。
- **刷机/救砖**：请走 TWRP；本机 TWRP 基于原厂 3.10.49 内核，热重启不经过本仓库的移植内核。

## 许可证

- `patches/kernel/` 下内核补丁遵循 [GPL-2.0](https://www.gnu.org/licenses/old-licenses/gpl-2.0.html)。
- 设备树相关文件遵循 [Apache-2.0](https://www.apache.org/licenses/LICENSE-2.0)。
- `device/changhong/H59MB/prebuilt/` 中的原厂 blobs 版权归长虹/高通及其各自权利人所有，仅供本机适配使用。

## 鸣谢

- [LineageOS](https://github.com/LineageOS)：上游 ROM 与通用设备树参考
- [SukiSU](https://github.com/SukiSU-Nova/SukiSU-Nova) / [KernelSU](https://github.com/tiann/KernelSU)：内核 root 方案
- [AOSP / CAF msm-3.10](https://source.android.com/)：内核源码基础
- [TWRP](https://github.com/TeamWin/Team-Win-Recovery-Project)：恢复/刷机工具
- YunOS 原厂固件：相机 HAL 与 blobs 的来源

欢迎提交 PR 或 Issue。
