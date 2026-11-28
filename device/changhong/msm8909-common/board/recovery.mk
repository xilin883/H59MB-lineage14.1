# Recovery
TARGET_RECOVERY_UPDATER_LIBS := librecovery_updater_cm
TARGET_RECOVERY_DEVICE_DIRS += $(VENDOR_PATH)
#RECOVERY_VARIANT := twrp
ifneq ($(RECOVERY_VARIANT),twrp)
TARGET_RECOVERY_FSTAB := $(VENDOR_PATH)/recovery/recovery.fstab
else
# ---- TWRP (ported from TWRP device tree, adapted for Changhong C02 / H59MB) ----
TARGET_RECOVERY_FSTAB := $(VENDOR_PATH)/recovery/twrp.fstab
RECOVERY_GRAPHICS_FORCE_USE_LINELENGTH := true
DEVICE_RESOLUTION := 480x854
TW_THEME := portrait_hdpi
TW_DEVICE_VERSION := H59MB-C02
RECOVERY_SDCARD_ON_DATA := true
TW_NEW_ION_HEAP := true
TW_BRIGHTNESS_PATH := /sys/class/leds/lcd-backlight/brightness
TW_MAX_BRIGHTNESS := 255
TW_DEFAULT_BRIGHTNESS := 160
TW_TARGET_USES_QCOM_BSP := true
TW_EXTRA_LANGUAGES := true
# C02 accel is bma2x2 (not lis3dh) - keep it out of the touch/input pick
TW_INPUT_BLACKLIST := "accelerometer\x0abma2x2-accel\x0abma_interrupt"
TARGET_RECOVERY_QCOM_RTC_FIX := true
BOARD_SUPPRESS_SECURE_ERASE := true
TW_NO_SCREEN_TIMEOUT := true
TW_SCREEN_BLANK_ON_BOOT := true
# device is not encrypted (ro.crypto.state=unencrypted) - keep crypto off
TW_INCLUDE_CRYPTO := false
TARGET_RECOVERY_PIXEL_FORMAT := "RGBX_8888"
endif
BOARD_NO_SECURE_DISCARD := true
