#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Inherit some common stuff
$(call inherit-product, vendor/lineage/config/common_full_tablet_wifionly.mk)
include device/nvidia/foster/lineage.mk

# Inherit device configuration
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base.mk)
$(call inherit-product, device/google/dragon/device.mk)

# Boot animation
TARGET_SCREEN_HEIGHT := 1800
TARGET_SCREEN_WIDTH := 2560

# Device identifier. This must come after all inclusions
PRODUCT_NAME := lineage_dragon
PRODUCT_DEVICE := dragon
PRODUCT_BRAND := google
PRODUCT_MANUFACTURER := Google
PRODUCT_MODEL := Pixel C
