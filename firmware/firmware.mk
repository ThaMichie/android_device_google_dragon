#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Board firmware that is not a plain stock file (those come from
# proprietary-files.txt): the Wi-Fi firmware, stock fw_bcmdhd.bin or its WPA3 build,
# as a module that replaces linux-firmware's Cypress package and its CLM blob; the
# SC7 entry firmware built from the tegra-x1-lineage sources; Google's signed
# warm-boot (LP0 resume) image from the stock bootloader. Staged outside git; a file
# that is not staged is left out.
DRAGON_FW_DIR ?= vendor/google/dragon/firmware

ifneq ($(wildcard $(DRAGON_FW_DIR)/Android.bp),)
PRODUCT_PACKAGES += dragon_bcm4354
endif

DRAGON_FW_FILES := \
    tegra_sc7_entry.fw:nvidia/tegra210/tegra_sc7_entry.fw \
    tegra_lp0_resume.fw:nvidia/tegra210/tegra_lp0_resume.fw

PRODUCT_COPY_FILES += \
    $(foreach f,$(DRAGON_FW_FILES), \
        $(if $(wildcard $(DRAGON_FW_DIR)/$(call word-colon,1,$(f))), \
            $(DRAGON_FW_DIR)/$(call word-colon,1,$(f)):$(TARGET_COPY_OUT_VENDOR)/firmware/$(call word-colon,2,$(f))))
