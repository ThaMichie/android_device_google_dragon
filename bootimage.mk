# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
# Pixel C (dragon) boot and recovery images for the unified foster product.
# Included from device/nvidia/foster/mkbootimg.mk. The Shield's images stay as they
# are; the Pixel C gets its own pair in $(PRODUCT_OUT)/install/, because its
# bootloader (depthcharge) needs a FIT kernel and reads the command line from the
# device tree (see mkbootimg-dragon.sh).
# Flash: fastboot flash boot install/boot-dragon.img
#        fastboot flash recovery install/recovery-dragon.img

ifneq ($(filter dragon,$(TARGET_TEGRA_MODELS)),)

DRAGON_MKBOOTIMG_SH := device/google/dragon/bootimage/mkbootimg-dragon.sh
# depthcharge takes uncompressed or LZ4 kernels, not gzip (BOARD_KERNEL_IMAGE_NAME).
# Both come from the kernel build's output directory, KERNEL_OBJ, which
# vendor/lineage's kernel.mk empties and refills each time it runs. That file is read
# after this one, so its variables (KERNEL_OUT, INSTALLED_KERNEL_TARGET,
# TARGET_PREBUILT_INT_KERNEL) are still empty here: name the paths directly. A
# prerequisite only has to name the file; make finds the rule that builds it later.
ifneq ($(TARGET_PREBUILT_KERNEL),)
DRAGON_KERNEL_DIR    := $(patsubst %/,%,$(dir $(TARGET_PREBUILT_KERNEL)))
DRAGON_KERNEL_TARGET := $(TARGET_PREBUILT_KERNEL)
else
DRAGON_KERNEL_DIR    := $(TARGET_OUT_INTERMEDIATES)/KERNEL_OBJ
DRAGON_KERNEL_TARGET := $(DRAGON_KERNEL_DIR)/$(BOARD_KERNEL_IMAGE_NAME)
endif
DRAGON_KERNEL_IMAGE  := $(DRAGON_KERNEL_DIR)/Image.lz4
DRAGON_DTB           := $(DRAGON_KERNEL_DIR)/tegra210-smaug-android.dtb
# $(DTC) is defined in a task makefile whose parse order isn't guaranteed
DRAGON_DTC          := $(HOST_OUT_EXECUTABLES)/dtc
# The build's own command line. Bring-up additions until clock and power-domain
# handling is verified on the Pixel C under Android (the boot test uses them).
# Set DRAGON_BRINGUP_CMDLINE empty (product makefile) for a build without them; test
# kernels drop them with KTEST_CMDLINE_REMOVE (lineage/kernel-test/ktest.sh).
DRAGON_BRINGUP_CMDLINE ?= clk_ignore_unused pd_ignore_unused
DRAGON_KERNEL_CMDLINE := $(strip $(INTERNAL_KERNEL_CMDLINE) $(DRAGON_BRINGUP_CMDLINE))

INSTALLED_BOOTIMAGE_TARGET_dragon     := $(PRODUCT_OUT)/install/boot-dragon.img
INSTALLED_RECOVERYIMAGE_TARGET_dragon := $(PRODUCT_OUT)/install/recovery-dragon.img

# The script turns the legacy-LZ4 kernel into an LZ4 frame (all depthcharge unpacks)
# and an xz ramdisk (BOARD_RAMDISK_USE_XZ) into LZ4 (all the GKI kernel unpacks),
# with the build's own tools; zstd only where LZ4 doesn't fit 32 MiB (recovery).
# XZ is passed by name so the arguments keep their positions even if it's empty.
DRAGON_TOOLS := $(LZ4) $(if $(XZ),$(XZ),xz) $(ZSTD)
DRAGON_TOOL_DEPS := $(LZ4) $(XZ) $(ZSTD)

$(INSTALLED_BOOTIMAGE_TARGET_dragon): $(DRAGON_KERNEL_TARGET) $(INSTALLED_RAMDISK_TARGET) \
		$(MKBOOTIMG) $(DRAGON_DTC) $(DRAGON_MKBOOTIMG_SH) $(DRAGON_TOOL_DEPS)
	$(call pretty,"Target boot image (Pixel C): $@")
	@mkdir -p $(dir $@)
	$(hide) bash $(DRAGON_MKBOOTIMG_SH) $(DRAGON_DTC) $(MKBOOTIMG) $(DRAGON_KERNEL_IMAGE) \
		$(DRAGON_DTB) $(INSTALLED_RAMDISK_TARGET) "$(DRAGON_KERNEL_CMDLINE)" $@ $(DRAGON_TOOLS)

$(INSTALLED_RECOVERYIMAGE_TARGET_dragon): $(DRAGON_KERNEL_TARGET) $(recovery_ramdisk) \
		$(MKBOOTIMG) $(DRAGON_DTC) $(DRAGON_MKBOOTIMG_SH) $(DRAGON_TOOL_DEPS)
	$(call pretty,"Target recovery image (Pixel C): $@")
	@mkdir -p $(dir $@)
	$(hide) bash $(DRAGON_MKBOOTIMG_SH) $(DRAGON_DTC) $(MKBOOTIMG) $(DRAGON_KERNEL_IMAGE) \
		$(DRAGON_DTB) $(recovery_ramdisk) "$(DRAGON_KERNEL_CMDLINE)" $@ $(DRAGON_TOOLS)

ALL_DEFAULT_INSTALLED_MODULES += $(INSTALLED_BOOTIMAGE_TARGET_dragon)
$(INSTALLED_BOOTIMAGE_TARGET): $(INSTALLED_BOOTIMAGE_TARGET_dragon)
$(INSTALLED_RECOVERYIMAGE_TARGET): $(INSTALLED_RECOVERYIMAGE_TARGET_dragon)
# The install package (mka bacon) takes $(PRODUCT_OUT)/install/ from the target files;
# releasetools writes install/boot-dragon.img to the Pixel C's boot partition
$(call intermediates-dir-for,PACKAGING,target_files)/$(TARGET_PRODUCT)-target_files.zip: \
		$(INSTALLED_BOOTIMAGE_TARGET_dragon) $(INSTALLED_RECOVERYIMAGE_TARGET_dragon)

endif
