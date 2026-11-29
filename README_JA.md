# Changhong C02 (H59MB) LineageOS 14.1

[简体中文](README.md) | [English](README_EN.md)

Changhong C02（コードネーム `H59MB`、MSM8909 / ARMv7 / 480×854 / 1GB RAM）向け LineageOS 14.1（Android 7.1.2）移植リポジトリです。

[![最新发行](https://img.shields.io/github/v/release/xilin883/H59MB-lineage14.1?label=Release&logo=github)](https://github.com/xilin883/H59MB-lineage14.1/releases/latest)
[![LineageOS](https://img.shields.io/badge/LineageOS-14.1-167C80.svg?logo=lineageos)](https://lineageos.org/)
[![Android](https://img.shields.io/badge/Android-7.1.2-3DDC84.svg?logo=android)](https://www.android.com/)
[![Kernel](https://img.shields.io/badge/Kernel-3.10.107-blue.svg?logo=linux)](https://www.kernel.org/)
[![Device](https://img.shields.io/badge/Device-Changhong%20C02-orange.svg)](https://github.com/xilin883/H59MB-lineage14.1)

## 機能

1. 3.10.107 カーネルツリーをベースに移植。**SukiSU**（Manual Hook）を統合し、`user` ビルドでは SELinux Enforcing がデフォルト。
2. カメラ：純正 YunOS の `camera.msm8909.so`（HAL1）を再利用。フラッシュ LED `SL610W1D` の検出を修正。
3. センサー：bma2x2 ドライバを **BMA220**（chip_id `0xDD`）に対応させ、加速度センサー／自動回転が動作。
4. WebView：修正版 `52.0.2743.100` に置き換え（元の APK は `classes.dex` が欠けていてブラウザがクラッシュ）。
5. ウォームリブート時のデッドロックを修正（`misc` パーティションへの `dbg_step()` 書き込みを削除）。
6. Wi-Fi、Bluetooth、デュアル SIM の RIL、オーディオ、タッチはすべて動作。

## 互換性

- 対象デバイス：Changhong C02（`H59MB`）、MSM8909（ARMv7）、480×854、1GB RAM。
- システム：LineageOS 14.1 / Android 7.1.2、`user` ビルドで Enforcing。
- カーネル：3.10.107 + SukiSU（Manual Hook）。
- ハードウェア：本機には**加速度センサーのみ**搭載（BMA220）。照度センサー（AP3426 0x1e）と磁気センサー（AK09911 0x0c）は未実装で、DT ノードも削除済み。

## リポジトリ構成

```text
├── device/changhong/H59MB/                         # デバイスツリー（純正カメラ HAL / sensor / chromatix / jpeg blobs）
├── device/changhong/msm8909-common/                # 共通デバイスツリー（SELinux ポリシー、カーネル設定）
├── external/chromium-webview/prebuilt/arm/         # 修正版 WebView 52.0.2743.100
├── patches/frameworks_av/                          # libcameraservice YunOS コールバックパッチ
└── patches/kernel/                                 # カーネル差分と新規ファイル（KernelSU、ST7701 dtsi、defconfig など）
```

## ビルド手順

1. **デバイスツリーを配置**  
   `device/changhong/H59MB` と `device/changhong/msm8909-common` を LineageOS 14.1 ツリーの `device/changhong/` にコピーします。

2. **プリビルド WebView を置換**  
   `external/chromium-webview/prebuilt/arm/webview.apk` で同じパスの APK を上書きします。

3. **パッチを適用**
   ```bash
   # frameworks/av カメラコールバックパッチ
   git -C frameworks/av apply patches/frameworks_av/0001-libcameraservice-yunos-callbacks.patch

   # カーネルパッチと新規ファイル（KernelSU、ST7701 dtsi、h59mb_defconfig、BMA220 修正）
   git -C kernel/changhong/H59MB apply patches/kernel/0001-h59mb-kernel.patch
   git -C kernel/changhong/H59MB apply patches/kernel/0002-bma220-accel.patch
   cp -a patches/kernel/files/. kernel/changhong/H59MB/
   ```

4. **ビルド**  
   カーネル設定は `arch/arm/configs/h59mb_defconfig`（3.10.107 + SukiSU Manual Hook）：
   ```bash
   source build/envsetup.sh
   lunch lineage_H59MB-user      # リリースビルド。デバッグには lineage_H59MB-userdebug
   make -j16
   ```

## カーネルパッチ

| パッチ | 内容 |
|------|------|
| `0001-h59mb-kernel.patch` | KernelSU、ST7701 パネル dtsi、`h59mb_defconfig`、ボード対応（フラッシュ、タッチ、スピーカーなど） |
| `0002-bma220-accel.patch` | bma2x2 ドライバに BMA220（`0xDD`）サポートを追加 |
| `frameworks_av/0001-...` | `CameraHardwareInterface.h` に `set_yunos_CallBacks` を追加し、YunOS HAL1 の 4 バイトオフセットを修正 |

## SukiSU マネージャー

マネージャー APK は  + "xtras/ksu/SukiSU-v4.3.0-r2.apk" + （v4.3.0-r2 / 41150-6）に同梱されています：

- 署名証明書 SHA-256 は  + "40da80a59d170caa950cf15c18c454d47a39b26989d8b640ecd745ba71bf5dc" + （"ssu_fixed local re-sign"）で、カーネル  + "drivers/kernelsu" +  の  + "pk_sign_keys[]" +  ホワイトリストと一致します；
- インストールして起動するだけで root を管理できます。別署名・別バージョンのマネージャーはカーネルに拒否されます。

## トラブルシューティング

1. **自動回転が動かない？**  
   `0002-bma220-accel.patch` が適用されているか確認してください。`dmesg | grep bma` に `bma2x2-accel 1-000a: BMA2x2 driver probe successfully` が出るはずです。

2. **カメラ／フラッシュの問題？**  
   同梱の `camera.msm8909.so` を使い、frameworks/av パッチを適用してください。フラッシュノードは `SL610W1D` です。

3. **電源オフ／ウォームリブートでハング？**  
   カーネルパッチに `dbg_step()` の削除が含まれているか確認してください（`0001` 内）。

4. **SELinux の拒否？**  
   `user` ビルドは Enforcing です。legacy HAL1 は `mediaserver` に統合されており、`/data/misc/camera` へのアクセスは許可済みです。`kernel.te` の misc ルールと TWRP の permissive recovery は `userdebug` 限定です。

## 移植メモ

- **カメラ**：純正 YunOS の `camera.msm8909.so`（HAL1）を再利用。`CameraHardwareInterface.h` に `set_yunos_CallBacks` を追加して YunOS による 4 バイトのオフセットを修正。
- **フラッシュ**：`SL610W1D`。DT に `led_flash0` / `flashlight` ノードを追加し、`CameraFlashlight` の検出を復活。
- **加速度センサー**：`bosch@0a` は実際には **BMA220**（chip_id `0xDD`）ですが、カーネルの bma2x2 ドライバは `0xFA/0xF9/0xF8/0xFB/0xEA` のみ対応で `mismatch chip_id:221` で失敗していました。`sensor_type_map` に BMA220（BMA222E タイプ、分解能 `0.153125`）を追加して解決。
- **ウォームリブートのデッドロック**：`misc` パーティション（`mmcblk0p13`）への `dbg_step()` ログ書き込みを削除。シャットダウン時には mmc が停止済みで、`O_SYNC` 書き込みがハングします。
- **書き込み／復旧**：TWRP を使用。TWRP は純正 3.10.49 カーネルベースで、移植カーネルは経由しません。

## ライセンス

- `patches/kernel/` のカーネルパッチは [GPL-2.0](https://www.gnu.org/licenses/old-licenses/gpl-2.0.html)。
- デバイスツリー関連ファイルは [Apache-2.0](https://www.apache.org/licenses/LICENSE-2.0)。
- `device/changhong/H59MB/prebuilt/` の純正 blobs の著作権は Changhong / Qualcomm および各権利者に帰属します。本機の移植目的にのみ使用してください。

## 謝辞

- [LineageOS](https://github.com/LineageOS)：上流 ROM と共通デバイスツリー
- [SukiSU](https://github.com/SukiSU-Nova/SukiSU-Nova) / [KernelSU](https://github.com/tiann/KernelSU)：カーネル root ソリューション
- [AOSP / CAF msm-3.10](https://source.android.com/)：カーネルベース
- [TWRP](https://github.com/TeamWin/Team-Win-Recovery-Project)：リカバリ／フラッシュ用ツール
- YunOS 純正ファームウェア：カメラ HAL と blobs の提供元

PR や Issue は歓迎します。
