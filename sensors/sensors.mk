# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
# Pixel C (dragon) sensors: what the IIO sub-HAL reports for the EC's sensors
# (tegra-x1-lineage, docs/notes/android-sensors.md). device.mk includes this
# file; it sets TARGET_SENSORS_HAL itself.
#
# The sub-HAL takes each sensor type's vendor and power (mA) from
# ro.vendor.iio.<type>.*; without them every sensor reports an empty vendor and 0 mA.
#
# Vendor: the maker of the part behind the EC, from the EC firmware's sensor table
# (Chromium EC board/ryu/board.c, release-R47-7520.B: MOTIONSENSE_CHIP_BMI160 for the
# accelerometer, gyroscope and the compass on its aux bus, MOTIONSENSE_CHIP_SI1141 for
# light and proximity). A BMI160 with a BMM150 is Bosch Sensortec; the Si1141 is
# Silicon Labs. PRODUCT_VENDOR_PROPERTIES splits on spaces, so the values are the
# makers' one-word names, Bosch and SiLabs.
#
# Power (mA): each part's typical datasheet current in the mode the EC firmware sets.
# - accel 0.18, anglvel 0.85: BMI160 datasheet (BST-BMI160-DS000-09, rev 1.0),
#   section 2.2, Table 7: accelerometer normal mode 180 uA, gyroscope normal mode
#   850 uA (each with the other in suspend).
# - magn 0.5: BMM150 datasheet (BST-BMM150-DS001-05, rev 1.4), section 4.2.4, Table 3:
#   Regular preset, 0.5 mA at 10 Hz. The EC sets exactly that preset (Chromium EC
#   driver/mag_bmm150.c, release-R47-7520.B: 9 XY / 15 Z repetitions). Google's stock
#   5.0 mA was the high-accuracy preset (4.9 mA), which the EC does not use.
# - illuminance 0.06, proximity 0.27: Si1141/42/43 datasheet rev 1.41, section 1.1,
#   Table 2: Iactive 4.3 mA (VDD 3.3 V) for 285 us per ALS VIS+IR reading and 155 us
#   per proximity reading, standby 1.4 uA. Averaged at the highest rate the tablet
#   offers (cros-ec-light/-prox sampling_frequency_available up to 50 Hz, cv2 hw-scan
#   build 21): ALS 4.3 mA x 285 us x 50 + 1.4 uA = 0.06 mA. Proximity adds one LED
#   pulse per reading, 25.6 us (Table 2, tPS); at the datasheet's own 180 mA example
#   (front page) that is 4.3 mA x 155 us x 50 + 180 mA x 25.6 us x 50 + 1.4 uA =
#   0.27 mA. The LED current the EC programs is not read yet; correct this if it differs.
#   Stock (device/google/dragon sensor_hub/sensors.cpp) had 0.12 for both.
PRODUCT_VENDOR_PROPERTIES += \
    ro.vendor.iio.accel.vendor=Bosch \
    ro.vendor.iio.accel.power=0.18 \
    ro.vendor.iio.anglvel.vendor=Bosch \
    ro.vendor.iio.anglvel.power=0.85 \
    ro.vendor.iio.magn.vendor=Bosch \
    ro.vendor.iio.magn.power=0.5 \
    ro.vendor.iio.illuminance.vendor=SiLabs \
    ro.vendor.iio.illuminance.power=0.06 \
    ro.vendor.iio.proximity.vendor=SiLabs \
    ro.vendor.iio.proximity.power=0.27
