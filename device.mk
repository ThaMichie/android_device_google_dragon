#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/google/dragon

# Platform choices made before foster's device.mk reads them
TARGET_MEDIA_C2_HAL := ffmpeg

# Audio: LineageOS's mainline audio HAL (tegra-common's default) with the Pixel C's UCM
# profile for its card (tegra-ape); no tegra-hda profile while USB-C DisplayPort is off
TARGET_AUDIO_HAL := mainline
TARGET_AUDIO_MAINLINE_UCM_PROFILES := base

# Graphics buffers in the GPU's own layout: minigbm-upstream (tegra-common's default) with
# its gbm_mesa backend, so Mesa allocates and nouveau picks block-linear (Tegra sector
# layout) unless the buffer has CPU usage; buffers with CPU usage stay linear
TARGET_MINIGBM_PLATFORM := gbm_mesa

# Sensors: the Chrome EC's accelerometer, gyroscope, magnetometer and light sensor
# through Intel's IIO sub-HAL (hardware/intel/sensors-iio)
TARGET_SENSORS_HAL          := iio
TARGET_SENSOR_HAL_FEATURES  := accelerometer compass gyroscope light

# No HDMI-CEC: the Pixel C has no HDMI output
TARGET_TV_HDMI_CEC_HAL :=

# No dEQP level declared until a dEQP run on the Pixel C shows which one holds
# (CDD 7.1.4.1/C-2-5; read by the tegra-common fork)
TARGET_TEGRA_DEQP_LEVEL :=

# Features the Pixel C does not have (compliance gap rows 1, 2): no Ethernet, no NVIDIA
# SHIELD features. Read by the foster fork's generic switches.
TARGET_TEGRA_ETHERNET        := false
TARGET_TEGRA_NVIDIA_FEATURES := false

# No AVF: GKI's kvm-arm.mode=protected cannot run on the Tegra X1's GICv2, so there is
# no /dev/kvm (read by the tegra-common fork, compliance gap 3)
TARGET_TEGRA_AVF := false

# No low-latency audio until a FAST path passes CDD 5.6 on the mainline HAL: the Pixel C
# does not declare android.hardware.audio.low_latency (compliance gap 30)
TARGET_TEGRA_AUDIO_LOW_LATENCY := false

# boot.img and recovery.img are the Pixel C's vboot-signed images (bootimage.mk):
# depthcharge boots only ChromeOS verified-boot kernels from the eMMC, and the target
# files, the install package and the recovery updater all take these two images
# (read by the foster fork's mkbootimg.mk, which then leaves both rules to the device)
TARGET_TEGRA_DEVICE_BOOTIMG := true

# The tablet model of the Tegra X1 platform
$(call inherit-product, device/nvidia/foster_tab/device.mk)

PRODUCT_SOONG_NAMESPACES += $(DEVICE_PATH)

# Keystore: software KeyMint only, so no hardware keystore feature
ifneq ($(TARGET_SUPPORTS_HARDWARE_BACKED_SECURITY),true)
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/permissions/dragon-no-hardware-keystore.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/dragon-no-hardware-keystore.xml
endif

# Encryption: dm-default-key options v2 for metadata encryption
PRODUCT_VENDOR_PROPERTIES += \
    ro.crypto.dm_default_key.options_format.version=2

# Init
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/init/init.dragon.common.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.dragon.common.rc

# Audio, board firmware, keyboard, media, power, device name, thermal, Vulkan, SystemUI
include $(DEVICE_PATH)/audio/audio.mk
include $(DEVICE_PATH)/firmware/firmware.mk
include $(DEVICE_PATH)/keyboard/keyboard.mk
-include $(DEVICE_PATH)/camera/camera.mk
include $(DEVICE_PATH)/media/media.mk
include $(DEVICE_PATH)/power/power.mk
include $(DEVICE_PATH)/sensors/sensors.mk
include $(DEVICE_PATH)/settings/settings.mk
include $(DEVICE_PATH)/thermal/thermal.mk
include $(DEVICE_PATH)/vulkan/vulkan.mk
-include $(DEVICE_PATH)/ui/ui.mk

# Proprietary files (extract-files.py; never committed)
$(call inherit-product-if-exists, vendor/google/dragon/dragon-vendor.mk)

# Private overlay (not public; absent in public builds)
$(call inherit-product-if-exists, vendor/dragon-private/dragon-private.mk)
