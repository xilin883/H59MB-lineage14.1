# Changhong C02 (H59MB) — LineageOS 14.1 port

长虹 C02 / H59MB（MSM8909，ARMv7，480×854，1GB RAM）的 LineageOS 14.1（Android 7.1.2）
移植，含 SukiSU 内核集成与一圈功能修复。

## 仓库结构

```
device/changhong/H59MB/          设备树（含原厂相机 HAL/sensor/chromatix/jpeg 等 blobs）
device/changhong/msm8909-common/ 公共设备树（含 SELinux 策略、kernel 构建配置）
external/chromium-webview/prebuilt/arm/webview.apk   修复后的 WebView 52.0.2743.100
patches/frameworks_av/           libcameraservice 的 YunOS 回调补丁
patches/kernel/                  内核补丁（tracked 改动 diff + 新增文件）
```

## 使用方式

1. 把 `device/changhong/H59MB` 和 `device/changhong/msm8909-common` 放到
   LineageOS 14.1 源码树的 `device/changhong/` 下。
2. 用本仓库的 `external/chromium-webview/prebuilt/arm/webview.apk`
   替换源码树同路径文件（原树里的包缺 classes.dex，会导致浏览器崩溃）。
3. 打补丁：
   ```bash
   git -C frameworks/av apply patches/frameworks_av/0001-libcameraservice-yunos-callbacks.patch
   git -C kernel/changhong/H59MB apply patches/kernel/0001-h59mb-kernel.patch
   cp -a patches/kernel/files/. kernel/changhong/H59MB/
   ```
   （`patches/kernel/files/` 里是 KernelSU、ST7701 面板 dtsi 和 h59mb_defconfig 等新增文件）
4. 内核：3.10.107 + SukiSU（Manual Hook），使用 `arch/arm/configs/h59mb_defconfig`。
5. 编译：
   ```bash
   source build/envsetup.sh
   lunch lineage_H59MB-user        # 正式版；调试可用 -userdebug
   make -j16
   ```

## 已修复/已验证

| 功能 | 说明 |
|---|---|
| 相机 | 原厂 YunOS camera.msm8909.so HAL1；`CameraHardwareInterface.h` 修正 YunOS `set_yunos_CallBacks` 造成的 4 字节偏移 |
| 闪光灯 | SL610W1D，DTS 补全 `led_flash0`/`flashlight`，CameraFlashlight 恢复检测 |
| WiFi / 蓝牙 / RIL / 音频 | 正常 |
| 锁屏壁纸 | `persist.sys.force_highendgfx=true` 让 SystemUI 不把通知面板刷成纯黑（低内存模式；否则锁屏全黑）；预装 `SetKeyguardWallpaper` 助手 |
| 实体键 | `qemu.hw.mainkeys=1` + synaptics.kl（BACK/MENU/HOME），去掉虚拟导航栏 |
| 热重启死锁 | 移除 `dbg_step()` 往 misc 分区（mmcblk0p13）写日志的代码（关机时 mmc 已 shutdown，O_SYNC 写会挂死） |
| WebView | 预编译包替换为 AOSP 7.1.2 WebView 52.0.2743.100，并显式携带 `libwebviewchromium.so` 到 `system/app/webview/lib/arm/` |
| SD 卡 | fstab 的 SD 控制器路径由 `7824900.sdhci`（eMMC）改为 `7864900.sdhci`（实际 SD 槽），vold 才能挂载 |
| SELinux | user 构建下 `mediaserver` 需要访问 `/data/misc/camera`（legacy HAL1 合并进 mediaserver）；`kernel.te` 的 misc 规则与 TWRP 的 `permissive recovery` 限定到 userdebug |
| perfd | init.qcom.rc 中 `oneshot`，避免每 5 秒重启刷屏 |

## 注意

- user 版（`ro.build.type=user`）没有 `adb root`，需要 root 请用 SukiSU 管理器。
- 刷机/修复类操作走 TWRP；本机的 TWRP 是原厂 3.10.49 内核，热重启不经过该移植内核。
- 预置 blobs 来自原厂 YunOS 系统，仅用于个人设备移植。
