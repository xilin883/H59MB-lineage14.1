# H59MB (Changhong C02) - MSM8909 QRD/SKUA
include device/changhong/msm8909-common/BoardConfigCommon.mk

DEVICE_PATH := device/changhong/H59MB

# Platform variant (used by msm8909-common/Android.mk)
TARGET_BOARD_PLATFORM_VARIANT := msm8909

# Assert
TARGET_OTA_ASSERT_DEVICE := ChanghongC02,C02,H59MB,Changhong

# Lights: build the CAF liblight instead of the QRD one
TARGET_PROVIDES_LIBLIGHT := false

# Device resolution / density
TARGET_SCREEN_HEIGHT := 854
TARGET_SCREEN_WIDTH := 480

# Recovery
TARGET_RECOVERY_PIXEL_FORMAT := "RGBX_8888"
