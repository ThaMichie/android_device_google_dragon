#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# The Pixel C's thermal HAL configuration (vendor.thermal.config, init)
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/thermal/thermal-dragon.json:$(TARGET_COPY_OUT_VENDOR)/etc/thermal-dragon.json
