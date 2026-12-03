# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
# Pixel C (dragon) boot and recovery images for the unified foster product.
# Included from device/nvidia/foster/mkbootimg.mk. The Shield's images stay as they
# are; the Pixel C gets its own pair in $(PRODUCT_OUT)/install/, because its
# bootloader (depthcharge) needs a FIT kernel and reads the command line from the
# device tree (see mkbootimg-dragon.sh).
# Try:   fastboot boot install/boot-dragon.img (bare image, RAM only)
# Flash: fastboot flash boot install/boot-dragon-vboot.img
#        fastboot flash recovery install/recovery-dragon-vboot.img
# (depthcharge boots from the eMMC only ChromeOS verified-boot kernels, see below)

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
# The build's own command line. clk_ignore_unused and pd_ignore_unused were bring-up
# switches (unused clocks and power domains stay on); gone since they were tested off.
# DRAGON_BRINGUP_CMDLINE can still add them back for a bisect; test kernels add or
# drop words with KTEST_CMDLINE_ADD / KTEST_CMDLINE_REMOVE (lineage/kernel-test/ktest.sh).
DRAGON_BRINGUP_CMDLINE ?=
# foster's BoardConfig.mk sets cpufreq.default_governor=performance for the Shield. On the
# battery-powered Pixel C it pins the CPU at 1.9 GHz from kernel start until init's
# `on boot` writes schedutil (t210-common), and for good wherever that write misses the
# policy (charger mode, recovery, a late cpufreq probe). Without the parameter the GKI
# default applies, schedutil on arm64, the governor Android expects with the power HAL
# (source.android.com/docs/core/power/power-hal). The Shield's images keep theirs.
DRAGON_KERNEL_CMDLINE := $(strip $(filter-out cpufreq.default_governor=%,$(INTERNAL_KERNEL_CMDLINE)) \
                                 $(DRAGON_BRINGUP_CMDLINE))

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

# depthcharge boots from the eMMC (boot and recovery partitions) only a ChromeOS
# verified-boot kernel: key block, signed preamble, signed body = the image above.
# With the bootloader unlocked (developer mode) vboot_reference's public developer
# keys are accepted; the stock Pixel C install carries the same kernel.keyblock on
# KERN-A, LNX and recovery. Signed with the tree's own futility (external/
# vboot_reference, module futility-host), in the layout Google's dragon build used
# (config and bootloader stub are the one-space dummy file it passed); the
# independent check is lineage/boot-sign/vboot_kernel.py in build-check.sh.
# DRAGON_VBOOT_KEYS may point at other keys (a key block and its data key).
DRAGON_FUTILITY       := $(HOST_OUT_EXECUTABLES)/futility-host
DRAGON_VBOOT_KEYS     ?= external/vboot_reference/tests/devkeys
DRAGON_VBOOT_KEYBLOCK := $(DRAGON_VBOOT_KEYS)/kernel.keyblock
DRAGON_VBOOT_PRIVKEY  := $(DRAGON_VBOOT_KEYS)/kernel_data_key.vbprivk
INSTALLED_BOOTIMAGE_VBOOT_dragon     := $(PRODUCT_OUT)/install/boot-dragon-vboot.img
INSTALLED_RECOVERYIMAGE_VBOOT_dragon := $(PRODUCT_OUT)/install/recovery-dragon-vboot.img

# $(1) = bare image, $@ = signed image
define dragon-vboot-sign
	$(hide) echo " " > $@.dummy
	$(hide) $(DRAGON_FUTILITY) vbutil_kernel --pack $@ --keyblock $(DRAGON_VBOOT_KEYBLOCK) \
		--signprivate $(DRAGON_VBOOT_PRIVKEY) --version 1 --flags 0x1 --arch arm \
		--vmlinuz $(1) --config $@.dummy --bootloader $@.dummy
	$(hide) rm -f $@.dummy
	$(hide) size=$$(stat -c %s $@); [ $$size -le 33554432 ] || \
		{ echo "$@: $$size bytes, the partition is 33554432" >&2; rm -f $@; exit 1; }
endef

$(INSTALLED_BOOTIMAGE_VBOOT_dragon): $(INSTALLED_BOOTIMAGE_TARGET_dragon) $(DRAGON_FUTILITY) \
		$(DRAGON_VBOOT_KEYBLOCK) $(DRAGON_VBOOT_PRIVKEY)
	$(call pretty,"Target boot image, vboot-signed (Pixel C): $@")
	$(call dragon-vboot-sign,$<)

$(INSTALLED_RECOVERYIMAGE_VBOOT_dragon): $(INSTALLED_RECOVERYIMAGE_TARGET_dragon) $(DRAGON_FUTILITY) \
		$(DRAGON_VBOOT_KEYBLOCK) $(DRAGON_VBOOT_PRIVKEY)
	$(call pretty,"Target recovery image, vboot-signed (Pixel C): $@")
	$(call dragon-vboot-sign,$<)

ALL_DEFAULT_INSTALLED_MODULES += $(INSTALLED_BOOTIMAGE_TARGET_dragon) \
	$(INSTALLED_BOOTIMAGE_VBOOT_dragon) $(INSTALLED_RECOVERYIMAGE_VBOOT_dragon)
ifeq ($(TARGET_TEGRA_DEVICE_BOOTIMG),true)
# The tablet product (full_foster_tab.mk sets TARGET_TEGRA_DEVICE_BOOTIMG, so foster's
# mkbootimg.mk leaves these two targets to this file, foster patch 0012): its own
# boot.img and recovery.img are the signed images, so everything built from them
# carries what depthcharge boots: the target files (BOOTABLE_IMAGES/, which
# releasetools takes as prebuilt), the install package's boot.img, and
# /vendor/etc/recovery* with install-recovery.sh (LineageOS's "update recovery"
# option writes the signed recovery). The bare FIT images stay in install/ for
# `fastboot boot`.
$(INSTALLED_BOOTIMAGE_TARGET): $(INSTALLED_BOOTIMAGE_VBOOT_dragon)
	$(call pretty,"Target boot image (Pixel C, vboot-signed): $@")
	$(hide) cp $< $@
$(INSTALLED_RECOVERYIMAGE_TARGET): $(INSTALLED_RECOVERYIMAGE_VBOOT_dragon)
	$(call pretty,"Target recovery image (Pixel C, vboot-signed): $@")
	$(hide) cp $< $@
else
$(INSTALLED_BOOTIMAGE_TARGET): $(INSTALLED_BOOTIMAGE_TARGET_dragon) $(INSTALLED_BOOTIMAGE_VBOOT_dragon)
$(INSTALLED_RECOVERYIMAGE_TARGET): $(INSTALLED_RECOVERYIMAGE_TARGET_dragon) $(INSTALLED_RECOVERYIMAGE_VBOOT_dragon)
endif
# The install package (mka bacon) takes $(PRODUCT_OUT)/install/ from the target files;
# releasetools writes install/boot-dragon-vboot.img to the Pixel C's boot partition
$(call intermediates-dir-for,PACKAGING,target_files)/$(TARGET_PRODUCT)-target_files.zip: \
		$(INSTALLED_BOOTIMAGE_TARGET_dragon) $(INSTALLED_RECOVERYIMAGE_TARGET_dragon) \
		$(INSTALLED_BOOTIMAGE_VBOOT_dragon) $(INSTALLED_RECOVERYIMAGE_VBOOT_dragon)

endif
