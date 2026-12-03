#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Widevine L3, from the owner's own LineageOS downloads, staged outside the tree
# (stage.sh, never committed); without them the build has no Widevine service.
DRAGON_WIDEVINE_DIR ?= vendor/google/dragon/widevine
-include $(DRAGON_WIDEVINE_DIR)/config.mk

ifeq ($(DRAGON_WIDEVINE_STAGED),true)
ifneq ($(words $(filter none aidl-redfin aidl hidl,$(DRAGON_WIDEVINE_SERVICE)))|$(words $(DRAGON_WIDEVINE_SERVICE)),1|1)
$(error DRAGON_WIDEVINE_SERVICE in $(DRAGON_WIDEVINE_DIR)/config.mk must be one of none, aidl-redfin, aidl, hidl; it is '$(DRAGON_WIDEVINE_SERVICE)')
endif

ifeq ($(DRAGON_WIDEVINE_SERVICE),aidl-redfin)
PRODUCT_SOONG_NAMESPACES += $(DRAGON_WIDEVINE_DIR)/redfin
PRODUCT_PACKAGES += \
    android.hardware.drm-service.widevine-v17
endif

ifneq ($(filter aidl hidl,$(DRAGON_WIDEVINE_SERVICE)),)
PRODUCT_SOONG_NAMESPACES += $(DRAGON_WIDEVINE_DIR)
ifeq ($(DRAGON_WIDEVINE_SERVICE),aidl)
PRODUCT_PACKAGES += \
    android.hardware.drm-service.widevine-dragon
endif
ifeq ($(DRAGON_WIDEVINE_SERVICE),hidl)
PRODUCT_PACKAGES += \
    android.hardware.drm@1.3-service.widevine \
    hwservicemanager
endif
endif
endif # DRAGON_WIDEVINE_STAGED
