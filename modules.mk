#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Kernel modules the Pixel C loads, on top of foster's list (modules.mk, included by
# foster's BoardConfig.mk)
BOARD_VENDOR_KERNEL_MODULES_LOAD += \
    cros_ec_i2c \
    cros_ec_dev \
    cros_ec_chardev \
    cros_ec_sysfs \
    cros_ec_lightbar \
    cros-ec-sensorhub \
    cros_ec_sensors \
    cros_ec_lid_angle \
    cros_ec_light_prox \
    cros_ec_hwmon \
    i2c-cros-ec-tunnel \
    extcon-usbc-cros-ec \
    rtc-cros-ec \
    panel-jdi-lpm102a188a \
    lp855x_bl \
    i2c-hid-of \
    snd-soc-rt5677 \
    snd-soc-rt5677-spi \
    snd-soc-max98357a \
    snd-soc-nau8825 \
    tpm \
    tpm_i2c_infineon \
    v4l2-cci \
    tegra-video \
    imx219 \
    imx208 \
    ad5823 \
    tegra_wdt \
    cros_usbpd_notify \
    cros_usbpd-charger \
    cros-ec-typec \
    gpio-cros-ec \
    brcmfmac-cyw

# Recovery: the panel, backlight, touch and Chrome EC (battery, keyboard) modules
DRAGON_RECOVERY_MODULES := \
    panel-jdi-lpm102a188a \
    lp855x_bl \
    i2c-hid \
    i2c-hid-of \
    cros-ec-proto \
    cros_ec \
    cros_ec_i2c \
    cros_ec_dev \
    i2c-cros-ec-tunnel
RECOVERY_KERNEL_MODULES += $(addsuffix .ko,$(DRAGON_RECOVERY_MODULES))
BOARD_RECOVERY_KERNEL_MODULES_LOAD += $(DRAGON_RECOVERY_MODULES)
