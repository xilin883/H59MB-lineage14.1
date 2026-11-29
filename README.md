# Changhong C02 (`H59MB`) — LineageOS 14.1

长虹 C02（代号 `H59MB`，MSM8909 / ARMv7 / 480×854 / 1GB RAM）的 LineageOS 14.1（Android 7.1.2）移植仓库。

基于 3.10.107 内核源码适配，集成 SukiSU（Manual Hook），`user` 编译模式下默认 SELinux Enforcing，日常基础功能已全部修通。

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
   用本仓库的 `external/chromium-webview/prebuilt/arm/webview.apk` 覆盖源码树同路径文件（原树里的包缺 `classes.dex`，会导致浏览器闪退）。

3. **打补丁**
   ```bash
   # frameworks/av 相机回调补丁
   git -C frameworks/av apply patches/frameworks_av/0001-libcameraservice-yunos-callbacks.patch

   # 内核补丁与新增文件（含 KernelSU、ST7701 面板 dtsi、h59mb_defconfig）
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

## 适配状态与踩坑记录

Wi-Fi、蓝牙、双卡 RIL、音频均已正常工作。以下是移植过程中主要解决的问题（另：本机硬件只有加速度计，光感/磁力计未焊，AP3426/AK09911 节点已从 DT 移除）：

* **相机**：复用原厂 YunOS 的 `camera.msm8909.so`（HAL1），在 `CameraHardwareInterface.h` 中补入 `set_yunos_CallBacks` 修正 YunOS 造成的 4 字节偏移。
* **闪光灯**：`SL610W1D`，在 DTS 中补全 `led_flash0` / `flashlight` 节点，恢复 `CameraFlashlight` 检测。
* **热重启死锁**：移除 `dbg_step()` 往 `misc` 分区（`mmcblk0p13`）写日志的逻辑（关机阶段 mmc 已经 shutdown，`O_SYNC` 写入会直接卡死）。
* **加速度计**：`bosch@0a` 实际焊的是 **BMA220**（chip_id `0xDD`），而内核里 bma2x2 驱动只认 `0xFA/0xF9/0xF8/0xFB/0xEA`，probe 报 `mismatch chip_id:221`。在 `bma2x2.c` 的 `sensor_type_map` 中补入 BMA220（按 BMA222E 类型/分辨率 `0.153125`）后，`bma2x2-accel` 正常注册，自动旋转恢复。详见 `patches/kernel/0002-bma220-accel.patch`。
* **SELinux**：`user` 版下全程 Enforcing。由于 legacy HAL1 合并进了 `mediaserver`，已放行其对 `/data/misc/camera` 的访问；`kernel.te` 的 misc 规则与 TWRP 的 `permissive recovery` 仅限定在 `userdebug` 生效。
* **锁屏壁纸**：开启 `persist.sys.force_highendgfx=true`，防止 1GB 内存触发低内存模式导致 SystemUI 把锁屏和通知栏刷成纯黑；预装 `SetKeyguardWallpaper` 助手。
* **实体按键**：配置 `qemu.hw.mainkeys=1` + `synaptics.kl`（`BACK` / `MENU` / `HOME`），关闭屏幕虚拟导航栏。
* **外置 SD 卡**：修正 `fstab` 中的控制器路径，由 `7824900.sdhci`（eMMC）改为 `7864900.sdhci`（实际 SD 槽），修复 `vold` 挂载。
* **WebView**：替换为 AOSP 7.1.2 的 WebView `52.0.2743.100`，并显式携带 `libwebviewchromium.so` 到 `system/app/webview/lib/arm/`。
* **perfd 刷屏**：在 `init.qcom.rc` 中改为 `oneshot`，避免服务每 5 秒重启一次疯狂刷日志。

## 注意事项

* `user` 版本（`ro.build.type=user`）默认关闭 `adb root`，日常提权请直接使用 SukiSU 管理器。
* 刷机与救砖请走 TWRP；本机 TWRP 基于原厂 3.10.49 内核，热重启不会经过本仓库的移植内核。
* 仓库内预置的私有 blobs 均提取自原厂 YunOS 固件，仅供个人设备移植与学习使用。
