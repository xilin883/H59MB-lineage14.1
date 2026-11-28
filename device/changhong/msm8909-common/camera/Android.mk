# The camera HAL sources in this directory come from a Huawei msm8916 tree and
# depend on Huawei-specific kernel UAPI headers (media/msmb_camera_scale.h,
# media/msmb_isp_scale.h, media/msm_cam_sensor_scale.h) that this device's QRD
# msm8909 kernel does not provide.  The stock firmware ships a prebuilt QRD
# camera HAL (lib/hw/camera.msm8909.so) instead, so skip these sources.
ifeq ($(TARGET_BOARD_PLATFORM),msm8909_do_not_build)
  include $(call all-subdir-makefiles)
endif
