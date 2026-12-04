# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
# Pixel C cameras (roadmap F4): upstream libcamera with its simple pipeline handler
# and software ISP as the camera HAL3 module camera.libcamera, served by LineageOS's
# AIDL camera provider (hardware/lineage/interfaces/camera). libcamera comes from
# external/libcamera-upstream (setup/lineage-camera-deps.sh, lineage/apply.sh); without
# it the tablet builds without cameras.
# From the tegra-x1-lineage project (lineage/device-foster).

ifneq ($(wildcard external/libcamera-upstream/Android.bp),)

PRODUCT_SOONG_NAMESPACES += external/libcamera-upstream

PRODUCT_PACKAGES += \
    android.hardware.camera.provider-service.lineage \
    camera.libcamera \
    ipa_softisp \
    libcamera_softisp_uncalibrated.yaml

# cam, libcamera's capture tool, as /vendor/bin/cam
PRODUCT_PACKAGES_DEBUG += \
    libcamera-cam

# hw_get_module() picks camera.libcamera.so. The FMQ sizes are the provider's own
# defaults (1 MiB, CameraDeviceSession.cpp): set, they keep the provider from
# falling back to the platform names ro.camera.*.fmq.size
PRODUCT_VENDOR_PROPERTIES += \
    ro.hardware.camera=libcamera \
    ro.vendor.camera.req.fmq.size=1048576 \
    ro.vendor.camera.res.fmq.size=1048576

PRODUCT_COPY_FILES += \
    device/google/dragon/camera/camera_hal.yaml:$(TARGET_COPY_OUT_VENDOR)/etc/libcamera/camera_hal.yaml \
    device/google/dragon/camera/configuration.yaml:$(TARGET_COPY_OUT_VENDOR)/etc/libcamera/configuration.yaml

# No camera features declared: on build 20 no app can stream (configure_streams
# fails, cameras.md "First HAL run"), and a declared feature that doesn't work is
# against CDD 7/C-0-7. android.hardware.camera.xml and camera.front.xml come back
# once an app streams from both cameras and CtsCameraTestCases passes.

endif
