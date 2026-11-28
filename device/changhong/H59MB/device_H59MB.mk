# H59MB device product configuration
$(call inherit-product, device/changhong/msm8909-common/msm8909.mk)

DEVICE_PACKAGE_OVERLAYS += device/changhong/H59MB/overlay

# Screen
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := mdpi

# Properties
PRODUCT_PROPERTY_OVERRIDES += \
    ro.sf.lcd_density=160 \
    qemu.hw.mainkeys=1 \
    persist.sys.force_highendgfx=true \
    persist.radio.multisim.config=dsds \
    ro.telephony.default_network=8 \
    ro.cutoff_voltage_mv=3200

# Stock Qualcomm libraries that must win over the source-built ones.
# PRODUCT_COPY_FILES rules are evaluated at the end of build/core/Makefile,
# so they replace the module output at the same /system path -- this is the
# former /data bind-mount, now baked into system.img (survives data wipe).
PRODUCT_COPY_FILES += \
    device/changhong/H59MB/prebuilt/lib/hw/audio.primary.msm8909.so:system/lib/hw/audio.primary.msm8909.so \

PRODUCT_COPY_FILES += \
    device/changhong/H59MB/prebuilt/etc/mixer_paths_skua.xml:system/etc/mixer_paths_skua.xml
PRODUCT_COPY_FILES += device/changhong/H59MB/prebuilt/lib/libshim_props.so:system/lib/libshim_props.so

# Lock-screen wallpaper helper (preinstalled; see kgwp/ source)
PRODUCT_COPY_FILES += \
    device/changhong/H59MB/prebuilt/app/SetKeyguardWallpaper/SetKeyguardWallpaper.apk:system/app/SetKeyguardWallpaper/SetKeyguardWallpaper.apk

# WebView JNI lib: the prebuilt-APK JNI extraction does not work with the
# newer chromium-webview Android.mk on this 7.1 tree, so ship it explicitly.
PRODUCT_COPY_FILES += \
    device/changhong/H59MB/prebuilt/lib/webview/libwebviewchromium.so:system/app/webview/lib/arm/libwebviewchromium.so

PRODUCT_COPY_FILES += \
    device/changhong/H59MB/prebuilt/vendor/lib/libril-qc-radioconfig.so:system/vendor/lib/libril-qc-radioconfig.so \
    device/changhong/H59MB/prebuilt/vendor/lib/liblqe.so:system/vendor/lib/liblqe.so

# Camera HAL and sensor blobs
PRODUCT_COPY_FILES += \
    device/changhong/H59MB/prebuilt/lib/hw/camera.msm8909.so:system/lib/hw/camera.msm8909.so \
    device/changhong/H59MB/prebuilt/lib/libmmjpeg_interface.so:system/lib/libmmjpeg_interface.so \
    device/changhong/H59MB/prebuilt/lib/libqomx_core.so:system/lib/libqomx_core.so \
    device/changhong/H59MB/prebuilt/vendor/lib/libmmcamera2_q3a_core.so:system/vendor/lib/libmmcamera2_q3a_core.so \
    device/changhong/H59MB/prebuilt/vendor/lib/libmmcamera_gc2365_back.so:system/vendor/lib/libmmcamera_gc2365_back.so \
    device/changhong/H59MB/prebuilt/vendor/lib/libmmcamera_gc2365.so:system/vendor/lib/libmmcamera_gc2365.so \
    device/changhong/H59MB/prebuilt/vendor/lib/libmmcamera_gc030a.so:system/vendor/lib/libmmcamera_gc030a.so \
    device/changhong/H59MB/prebuilt/vendor/lib/libchromatix_gc2365_back_common.so:system/vendor/lib/libchromatix_gc2365_back_common.so \
    device/changhong/H59MB/prebuilt/vendor/lib/libchromatix_gc2365_back_preview.so:system/vendor/lib/libchromatix_gc2365_back_preview.so \
    device/changhong/H59MB/prebuilt/vendor/lib/libchromatix_gc2365_common.so:system/vendor/lib/libchromatix_gc2365_common.so \
    device/changhong/H59MB/prebuilt/vendor/lib/libchromatix_gc2365_preview.so:system/vendor/lib/libchromatix_gc2365_preview.so \
    device/changhong/H59MB/prebuilt/vendor/lib/libchromatix_gc030a_common.so:system/vendor/lib/libchromatix_gc030a_common.so \
    device/changhong/H59MB/prebuilt/vendor/lib/libchromatix_gc030a_preview.so:system/vendor/lib/libchromatix_gc030a_preview.so
