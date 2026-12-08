#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# The Pixel C is the tablet model of NVIDIA's Tegra X1 platform: LineageOS's foster_tab
# product, with the Pixel C's own partitions, bootloader and boot image.
include device/nvidia/foster_tab/BoardConfig.mk

DEVICE_PATH := device/google/dragon

# Partitions: KERN-A and recovery are 32 MiB, VNR 304 MiB (the Shields' are 25.5 MiB
# and 540 MiB)
BOARD_BOOTIMAGE_PARTITION_SIZE     := 33554432
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 33554432
BOARD_VENDORIMAGE_PARTITION_SIZE   := 318767104

# The vendor side first shipped with Android 6.0 (API 23) on the Pixel C:
# ro.board.first_api_level, which VTS and the frozen vendor API checks read
BOARD_SHIPPING_API_LEVEL := 23

# Assert
TARGET_OTA_ASSERT_DEVICE := dragon
TARGET_BOARD_INFO_FILE   := $(DEVICE_PATH)/board-info.txt

# Kernel modules
include $(DEVICE_PATH)/modules.mk

# Recovery: the Pixel C's own partition names (VNR, MD1) and /data encryption flags
TARGET_RECOVERY_FSTAB := device/nvidia/foster/initfiles/fstab.dragon

# Boot and recovery images: foster's, plus the Pixel C's FIT images
BOARD_CUSTOM_BOOTIMG_MK := $(DEVICE_PATH)/mkbootimg.mk

# Release tools: foster's, plus the Pixel C's FIT boot image
TARGET_RELEASETOOLS_EXTENSIONS := $(DEVICE_PATH)

# Properties: foster's bluetooth.prop names the device "SHIELD Android TV"; vendor.prop
# names it "Pixel C", and the build refuses the same property assigned twice
TARGET_VENDOR_PROP := $(filter-out device/nvidia/foster/bluetooth.prop,$(TARGET_VENDOR_PROP))
TARGET_VENDOR_PROP += $(DEVICE_PATH)/vendor.prop

# Vulkan through Mesa NVK, only with DRAGON_VULKAN=nvk when building (vulkan/vulkan.mk)
ifeq ($(DRAGON_VULKAN),nvk)
BOARD_MESA3D_VULKAN_DRIVERS += nouveau
endif

# Wi-Fi: no bcmdhd driver-command library (foster sets it). Its commands use a private
# ioctl that only bcmdhd has; on the mainline brcmfmac driver each one fails, and after
# five in a row wpa_supplicant reports the driver hung. Empty means the built-in stub.
BOARD_HOSTAPD_PRIVATE_LIB        :=
BOARD_WPA_SUPPLICANT_PRIVATE_LIB :=

# SELinux
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/vendor

# Private overlay (not public; absent in public builds)
-include vendor/dragon-private/BoardConfig.mk
