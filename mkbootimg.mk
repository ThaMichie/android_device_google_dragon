#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# The build reads BOARD_CUSTOM_BOOTIMG_MK after it has defined the ramdisk targets
# (INSTALLED_RAMDISK_TARGET, recovery_ramdisk). AndroidBoard.mk is read before that, so
# from there the Pixel C's images had no dependency on the ramdisk and could be built
# from one still being written.
include device/nvidia/foster/mkbootimg.mk

# depthcharge boots FIT images (LZ4 kernel + device tree)
include device/google/dragon/bootimage.mk
