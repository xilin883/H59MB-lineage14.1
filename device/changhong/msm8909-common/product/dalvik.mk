# Dalvik / memory properties (H59MB = 1GB RAM, low-ram device)
# ro.config.low_ram=true makes AMS low-RAM mode active (lighter SystemUI /
# fewer cached processes), heapgrowthlimit is capped at 96m for 32-bit 1GB.
PRODUCT_PROPERTY_OVERRIDES += \
    ro.config.low_ram=true \
    dalvik.vm.heapstartsize=5m \
    dalvik.vm.heapgrowthlimit=96m \
    dalvik.vm.heapsize=192m \
    dalvik.vm.heaptargetutilization=0.75 \
    dalvik.vm.heapminfree=512k \
    dalvik.vm.heapmaxfree=2m
