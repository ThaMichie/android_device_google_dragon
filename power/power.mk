#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# The Pixel C's power HAL configuration (libperfmgr; vendor.powerhal.config, init):
# its own CPU and GPU tables, the memory clock as a boost node, caps for sustained
# performance and low power, and ADPF hint sessions. foster's powerhint.nouveau.json
# carries the SHIELD TV's tables.
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/power/powerhint.dragon.json:$(TARGET_COPY_OUT_VENDOR)/etc/powerhint.dragon.json
