#!/bin/bash
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
# Builds a boot (or recovery) image for the Pixel C (dragon/smaug) from the foster
# build outputs. The Pixel C's bootloader (depthcharge, Google_Smaug.7900) differs
# from the Shield's cboot:
#   - the "kernel" in the Android boot image must be a FIT image holding the kernel
#     (uncompressed, or LZ4 in the *frame* format; no gzip) and an uncompressed device
#     tree; depthcharge picks the FIT configuration whose DT compatible matches
#     google,smaug-rev<board id>
#   - the kernel command line comes from the DT's /chosen/bootargs; the boot image
#     header's cmdline is ignored
#   - Android boot image header v1, base 0x10000000, page size 2048
# Sources: depthcharge firmware-smaug-7900.B (board/smaug, src/boot/fit.c,
# src/vboot/boot_policy.c), and the RAM-only boot test that boots this way.
#
# Two formats are converted here (both found on the tablet, 2026-11-30):
#   - The kernel build's Image.lz4 is in LZ4's legacy format (magic 02 21 4c 18), the
#     one Linux uses. Depthcharge only unpacks the frame format (04 22 4d 18): with a
#     legacy kernel it doesn't start it and stays in fastboot. Recompressed as a frame.
#   - foster sets BOARD_RAMDISK_USE_XZ, but the GKI kernel can't unpack xz ("RAMDISK:
#     xz decompressor not configured!", then a panic 0.5 s into the boot). An xz ramdisk
#     is recompressed as legacy LZ4, the way the build itself makes LZ4 ramdisks (the
#     kernel's initramfs loader takes LZ4's legacy format).
#
# Usage: mkbootimg-dragon.sh DTC MKBOOTIMG KERNEL(Image|Image.lz4) DTB RAMDISK "CMDLINE" OUT [LZ4] [XZ] [ZSTD]
set -euo pipefail
DTC=$1 MKBOOTIMG=$2 KERNEL=$3 DTB=$4 RAMDISK=$5 CMDLINE=$6 OUT=$7 LZ4=${8:-lz4} XZ=${9:-xz} ZSTD=${10:-zstd}
# dtc resolves /incbin/ paths relative to the .its file (in $W), so the kernel needs an
# absolute path; the build passes paths relative to the source root
KERNEL=$(realpath "$KERNEL")
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
magic() { od -An -tx1 -N4 "$1" | tr -d ' \n'; }
case "$KERNEL" in *.lz4) COMP=lz4 ;; *) COMP=none ;; esac
if [ $COMP = lz4 ] && [ "$(magic "$KERNEL")" = 02214c18 ]; then
  # -12 (LZ4 HC max): same frame format for depthcharge, ~80 KB smaller; build 22 recovery was 99.15% of 32 MiB at -9
  "$LZ4" -d -q -c "$KERNEL" | "$LZ4" -12 -q --no-frame-crc -c > "$W/Image.lz4"
  KERNEL=$W/Image.lz4
fi
ORIG_XZ=
if [ "$(magic "$RAMDISK")" = fd377a58 ]; then
  ORIG_XZ=$RAMDISK
  "$XZ" -d -c "$RAMDISK" | "$LZ4" -l -12 --favor-decSpeed -q -c > "$W/ramdisk.lz4"
  RAMDISK=$W/ramdisk.lz4
fi

# 1. Device tree with the Android command line in /chosen/bootargs. A second root
#    node in the source merges into the first, so no other DT change is needed.
"$DTC" -q -I dtb -O dts -o "$W/dragon.dts" "$DTB"
esc=$(printf '%s' "$CMDLINE" | sed 's/\\/\\\\/g; s/"/\\"/g')
printf '\n/ {\n\tchosen {\n\t\tbootargs = "%s";\n\t};\n};\n' "$esc" >> "$W/dragon.dts"
"$DTC" -q -I dts -O dtb -o "$W/dragon.dtb" "$W/dragon.dts"

# 2. FIT image: dtc compiles the image tree source (what `mkimage -f` does, without
#    needing U-Boot's host tools); no hashes needed. The timestamp property is what
#    mkimage adds and U-Boot's FIT checks expect; SOURCE_DATE_EPOCH keeps it reproducible.
TS=${SOURCE_DATE_EPOCH:-$(date +%s)}
cat > "$W/dragon.its" <<EOF
/dts-v1/;
/ {
	description = "LineageOS for Pixel C";
	timestamp = <$TS>;
	#address-cells = <1>;
	images {
		kernel-1 {
			description = "Linux kernel";
			data = /incbin/("$KERNEL");
			type = "kernel";
			arch = "arm64";
			os = "linux";
			compression = "$COMP";
			load = <0x80000000>;
			entry = <0x80000000>;
		};
		fdt-1 {
			description = "tegra210-smaug-android";
			data = /incbin/("$W/dragon.dtb");
			type = "flat_dt";
			arch = "arm64";
			compression = "none";
		};
	};
	configurations {
		default = "conf-1";
		conf-1 {
			description = "Pixel C";
			kernel = "kernel-1";
			fdt = "fdt-1";
		};
	};
};
EOF
"$DTC" -q -I dts -O dtb -o "$W/dragon.fit" "$W/dragon.its"

# 3. Android boot image around the FIT
mkimg() {
  "$MKBOOTIMG" --kernel "$W/dragon.fit" --ramdisk "$RAMDISK" --cmdline "" \
    --base 0x10000000 --pagesize 2048 --header_version 1 --output "$OUT"
}
mkimg
# KERN-A/KERN-B and recovery are 32 MiB each. With the LZ4 ramdisk recovery is about
# 39 MB (2026-11-30): when the image doesn't fit, recompress the ramdisk with zstd
# instead (CONFIG_RD_ZSTD=y in the GKI kernel; about as small as xz). The boot image
# fits with LZ4 and keeps the format tested on the tablet.
if [ "$(stat -c %s "$OUT")" -gt 33554432 ] && [ -n "$ORIG_XZ" ] && command -v "$ZSTD" >/dev/null; then
  "$XZ" -d -c "$ORIG_XZ" | "$ZSTD" -19 -q -c > "$W/ramdisk.zst"
  RAMDISK=$W/ramdisk.zst
  mkimg
fi
echo "dragon image: $OUT ($(stat -c %s "$OUT") bytes, kernel $COMP $(magic "$KERNEL"), ramdisk $(magic "$RAMDISK"))"
# Bigger images still boot from RAM (fastboot boot), but can't be flashed.
if [ "$(stat -c %s "$OUT")" -gt 33554432 ]; then
  echo "WARNING: $OUT is larger than the Pixel C's 32 MiB boot/recovery partitions:" \
    "it boots with fastboot boot but can't be flashed" >&2
fi
