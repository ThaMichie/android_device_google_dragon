# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
# Vulkan for the Pixel C: Mesa's NVK on the GM20B (roadmap stage F2, V-K5).
# From the tegra-x1-lineage project (lineage/device-foster).
#
# DRAGON_VULKAN (set when building, read by BoardConfig.mk and here):
#   off  (default) no Vulkan driver; GLES through gallium nouveau. What every build so
#        far shipped.
#   nvk  build /vendor/lib{,64}/hw/vulkan.nouveau.so (BoardConfig.mk adds nouveau to
#        BOARD_MESA3D_VULKAN_DRIVERS) and select it. Apps that ask for Vulkan through the
#        loader get NVK; nothing in the platform picks Vulkan unless the feature XMLs
#        below are installed too.
# DRAGON_VULKAN_FEATURES (only with nvk): the android.hardware.vulkan.* feature level
#   to declare, e.g. "1_3" for version 1.3 + level 0 + compute 0. Empty (default):
#   none declared, so HWUI, ANGLE and Play-filtered apps keep to GLES. Declare only
#   what dEQP-VK passes (CDD), see docs/notes/nvk-android.md.
#   An empty value with nvk (driver present, no level/version declared) is for test
#   builds only. CDD 7.1.4.2 wants a device with a Vulkan driver to report its level
#   and version, so a shipped nvk build must set this to exactly the level and
#   version dEQP-VK passes, with the Android Baseline 2021 profile as the minimum
#   (7.1.4.2/H-1-1, which tablets inherit).

ifeq ($(DRAGON_VULKAN),nvk)

PRODUCT_VENDOR_PROPERTIES += \
    ro.hardware.vulkan=nouveau

# NVK refuses SoC GPUs (nvk_is_conformant(): "Tegra is not currently supported")
# unless told otherwise. Mesa reads environment options on Android from properties:
# NVK_I_WANT_A_BROKEN_VULKAN_DRIVER -> [debug.|vendor.]mesa.nvk.i.want.a.broken.vulkan.driver
PRODUCT_VENDOR_PROPERTIES += \
    vendor.mesa.nvk.i.want.a.broken.vulkan.driver=1

ifneq ($(DRAGON_VULKAN_FEATURES),)
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.vulkan.level-0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.vulkan.level.xml \
    frameworks/native/data/etc/android.hardware.vulkan.version-$(DRAGON_VULKAN_FEATURES).xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.vulkan.version.xml \
    frameworks/native/data/etc/android.hardware.vulkan.compute-0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.vulkan.compute.xml
endif

endif # DRAGON_VULKAN
