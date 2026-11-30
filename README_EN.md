# Changhong C02 (H59MB) LineageOS 14.1

[简体中文](README.md) | [English](README_EN.md) | [日本語](README_JA.md)

LineageOS 14.1 (Android 7.1.2) port for the Changhong C02 (codename `H59MB`, MSM8909 / ARMv7 / 480×854 / 1GB RAM).

[![最新发行](https://img.shields.io/github/v/release/xilin883/H59MB-lineage14.1?label=Release&logo=github)](https://github.com/xilin883/H59MB-lineage14.1/releases/latest)
[![LineageOS](https://img.shields.io/badge/LineageOS-14.1-167C80.svg?logo=lineageos)](https://lineageos.org/)
[![Android](https://img.shields.io/badge/Android-7.1.2-3DDC84.svg?logo=android)](https://www.android.com/)
[![Kernel](https://img.shields.io/badge/Kernel-3.10.107-blue.svg?logo=linux)](https://www.kernel.org/)
[![Device](https://img.shields.io/badge/Device-Changhong%20C02-orange.svg)](https://github.com/xilin883/H59MB-lineage14.1)

## Features

1. Ported from the 3.10.107 kernel tree, with **SukiSU** (Manual Hook) integrated; SELinux Enforcing by default on `user` builds.
2. Camera: reuses the stock YunOS `camera.msm8909.so` (HAL1); flash LED `SL610W1D` detection restored.
3. Sensors: fixed the bma2x2 driver for the **BMA220** (chip_id `0xDD`), so the accelerometer / auto-rotate works.
4. WebView: replaced with a repaired `52.0.2743.100` (the in-tree APK was missing `classes.dex` and crashed the browser).
5. Fixed the warm-reboot deadlock (removed `dbg_step()` writing to the `misc` partition).
6. Wi-Fi, Bluetooth, dual-SIM RIL, audio and touch all work.

## Compatibility

- Target device: Changhong C02 (`H59MB`), MSM8909 (ARMv7), 480×854, 1GB RAM.
- System: LineageOS 14.1 / Android 7.1.2, Enforcing by default on `user` builds.
- Kernel: 3.10.107 + SukiSU (Manual Hook).
- Hardware note: this unit has **only an accelerometer** (BMA220); the light sensor (AP3426 0x1e) and magnetometer (AK09911 0x0c) are not populated, and their DT nodes have been removed.

## Repository layout

```text
├── device/changhong/H59MB/                         # Device tree (vendor camera HAL / sensor / chromatix / jpeg blobs)
├── device/changhong/msm8909-common/                # Common device tree (SELinux policy, kernel build config)
├── external/chromium-webview/prebuilt/arm/         # Repaired WebView 52.0.2743.100
├── patches/frameworks_av/                          # libcameraservice YunOS callback patch
└── patches/kernel/                                 # Kernel diffs and new files (KernelSU, ST7701 dtsi, defconfig, ...)
```

## Building

1. **Place the device trees**  
   Copy `device/changhong/H59MB` and `device/changhong/msm8909-common` into `device/changhong/` of a LineageOS 14.1 source tree.

2. **Replace the prebuilt WebView**  
   Overwrite the WebView APK in the source tree with `external/chromium-webview/prebuilt/arm/webview.apk`.

3. **Apply the patches**
   ```bash
   # frameworks/av camera callback patch
   git -C frameworks/av apply patches/frameworks_av/0001-libcameraservice-yunos-callbacks.patch

   # Kernel patches and new files (KernelSU, ST7701 panel dtsi, h59mb_defconfig, BMA220 fix)
   git -C kernel/changhong/H59MB apply patches/kernel/0001-h59mb-kernel.patch
   git -C kernel/changhong/H59MB apply patches/kernel/0002-bma220-accel.patch
   cp -a patches/kernel/files/. kernel/changhong/H59MB/
   ```

4. **Build**  
   The kernel uses `arch/arm/configs/h59mb_defconfig` (3.10.107 + SukiSU Manual Hook):
   ```bash
   source build/envsetup.sh
   lunch lineage_H59MB-user      # release build; use lineage_H59MB-userdebug for debugging
   make -j16
   ```

## Kernel patches

| Patch | Content |
|------|------|
| `0001-h59mb-kernel.patch` | KernelSU, ST7701 panel dtsi, `h59mb_defconfig`, board bring-up (flash, touch, speaker, ...) |
| `0002-bma220-accel.patch` | Adds BMA220 (`0xDD`) support to the bma2x2 driver |
| `frameworks_av/0001-...` | `set_yunos_CallBacks` in `CameraHardwareInterface.h`, fixing the 4-byte YunOS HAL1 offset |

## SukiSU Manager

The manager APK is bundled at `extras/ksu/SukiSU-v4.3.0-r2.apk` (v4.3.0-r2 / 41150-6):

- Signing certificate SHA-256: `a40da80a59d170caa950cf15c18c454d47a39b26989d8b640ecd745ba71bf5dc` ("ssu_fixed local re-sign"), matching the kernel allowlist `apk_sign_keys[]` in `drivers/kernelsu`;
- Install and open it to manage root. A manager with another signature/version will be rejected by the kernel.

## Troubleshooting

1. **Auto-rotate not working?**  
   Make sure `0002-bma220-accel.patch` is applied; `dmesg | grep bma` should show `bma2x2-accel 1-000a: BMA2x2 driver probe successfully`.

2. **Camera / flash issues?**  
   Use the bundled `camera.msm8909.so` and apply the frameworks/av patch; the flash node is `SL610W1D`.

3. **Power-off / warm-reboot hang?**  
   Make sure the kernel patch includes the `dbg_step()` removal (in `0001`).

4. **SELinux denials?**  
   `user` builds are Enforcing; legacy HAL1 is merged into `mediaserver`, and its access to `/data/misc/camera` is allowed. The misc rule in `kernel.te` and TWRP's permissive recovery only apply to `userdebug`.

## Porting notes

- **Camera**: the stock YunOS `camera.msm8909.so` (HAL1) is reused; `CameraHardwareInterface.h` gets `set_yunos_CallBacks` to fix a 4-byte offset introduced by YunOS.
- **Flash**: `SL610W1D`; `led_flash0` / `flashlight` DT nodes were added to restore `CameraFlashlight` detection.
- **Accelerometer**: `bosch@0a` is actually a **BMA220** (chip_id `0xDD`), while the in-tree bma2x2 driver only matched `0xFA/0xF9/0xF8/0xFB/0xEA` and failed with `mismatch chip_id:221`. Adding BMA220 to `sensor_type_map` (BMA222E type, resolution `0.153125`) fixes it.
- **Warm-reboot deadlock**: removed `dbg_step()` writing logs to the `misc` partition (`mmcblk0p13`) — mmc is already shut down by then and `O_SYNC` writes hang.
- **Flashing / rescue**: use TWRP; the TWRP build uses the stock 3.10.49 kernel and does not go through the ported kernel.

## License

- Kernel patches under `patches/kernel/` are [GPL-2.0](https://www.gnu.org/licenses/old-licenses/gpl-2.0.html).
- Device tree files are [Apache-2.0](https://www.apache.org/licenses/LICENSE-2.0).
- Vendor blobs in `device/changhong/H59MB/prebuilt/` are copyrighted by Changhong / Qualcomm and their respective owners; they are included for personal device porting only.

## Credits

- [LineageOS](https://github.com/LineageOS): upstream ROM and common device trees
- [SukiSU](https://github.com/SukiSU-Nova/SukiSU-Nova) / [KernelSU](https://github.com/tiann/KernelSU): kernel-based root
- [AOSP / CAF msm-3.10](https://source.android.com/): kernel base
- [TWRP](https://github.com/TeamWin/Team-Win-Recovery-Project): recovery and flashing tool
- YunOS stock firmware: source of the camera HAL and blobs

Pull requests and issues are welcome.
