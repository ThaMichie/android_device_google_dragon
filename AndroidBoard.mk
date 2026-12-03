#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := $(call my-dir)

-include device/nvidia/foster_tab/AndroidBoard.mk

# depthcharge boots FIT images (LZ4 kernel + device tree)
include $(LOCAL_PATH)/bootimage.mk
