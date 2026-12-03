#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# SELinux policy of the Widevine service, only where widevine.mk installs one
DRAGON_WIDEVINE_DIR ?= vendor/google/dragon/widevine
-include $(DRAGON_WIDEVINE_DIR)/config.mk
ifneq ($(and $(filter true,$(DRAGON_WIDEVINE_STAGED)),$(filter aidl-redfin aidl hidl,$(DRAGON_WIDEVINE_SERVICE))),)
BOARD_VENDOR_SEPOLICY_DIRS += device/google/dragon/widevine/sepolicy
endif
