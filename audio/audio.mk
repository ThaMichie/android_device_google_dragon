#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Audio policy at the default /vendor/etc paths (a dragon-only product needs no SKU
# folder) and the mixer set-up for the Pixel C's RT5677
AUDIO_POLICY_FWK := frameworks/av/services/audiopolicy/config

PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/audio/mixer_controls.dragon.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_controls.dragon.xml \
    $(DEVICE_PATH)/audio/audio_policy_configuration.dragon.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_configuration.xml \
    $(DEVICE_PATH)/audio/primary_audio_policy_configuration.dragon.xml:$(TARGET_COPY_OUT_VENDOR)/etc/primary_audio_policy_configuration.xml \
    $(AUDIO_POLICY_FWK)/bluetooth_audio_policy_configuration_7_0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/bluetooth_audio_policy_configuration_7_0.xml \
    $(AUDIO_POLICY_FWK)/r_submix_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/r_submix_audio_policy_configuration.xml \
    $(AUDIO_POLICY_FWK)/audio_policy_volumes.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_volumes.xml \
    $(AUDIO_POLICY_FWK)/default_volume_tables.xml:$(TARGET_COPY_OUT_VENDOR)/etc/default_volume_tables.xml

# Headphone detection from the jack's input device (ro.hardware=dragon only)
PRODUCT_PACKAGES += \
    DragonAudioOverlay
