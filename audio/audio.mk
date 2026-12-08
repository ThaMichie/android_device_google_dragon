#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# LineageOS's mainline audio HAL builds the audio policy from the card, so no policy
# XML is installed. The Pixel C's part is its ALSA UCM profile (ucm2/Android.bp, with
# alsa-ucm-conf's base files) and the headphone-detection overlay.
PRODUCT_PACKAGES += \
    dragon-ucm-conf-card-tegra-ape \
    DragonAudioOverlay
