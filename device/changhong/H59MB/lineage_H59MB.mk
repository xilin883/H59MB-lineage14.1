$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit device configuration
$(call inherit-product, device/changhong/H59MB/device_H59MB.mk)

# Inherit some common LineageOS stuff
$(call inherit-product, vendor/cm/config/common_full_phone.mk)

# Boot animation
TARGET_SCREEN_HEIGHT := 854
TARGET_SCREEN_WIDTH := 480
TARGET_BOOTANIMATION_HALF_RES := true

# Device identifications
PRODUCT_DEVICE := H59MB
PRODUCT_NAME := lineage_H59MB
PRODUCT_BRAND := Changhong
PRODUCT_MODEL := ChanghongC02
PRODUCT_MANUFACTURER := Changhong
