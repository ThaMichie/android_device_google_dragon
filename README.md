#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Google Pixel C (dragon)

LineageOS device tree for the Google Pixel C (codename **dragon**, board smaug), on
LineageOS 24.0 (Android 17) with the mainline-based Linux 6.18 kernel.

| | |
|---|---|
| SoC | NVIDIA Tegra X1 (T210): 4x Cortex-A57, Maxwell GPU (nouveau, Mesa) |
| RAM | 3 GB LPDDR4 |
| Storage | 32 / 64 GB eMMC |
| Display | 10.2" 2560x1800 LTPS (JDI LPM102A188A), touch over I2C-HID |
| Wi-Fi / Bluetooth | Broadcom BCM4354 (brcmfmac, btbcm) |
| Audio | Realtek ALC5677 |
| Cameras | Sony IMX219 (rear), IMX208 (front), through libcamera |
| Bootloader | depthcharge (Google_Smaug.7900): FIT boot images |

The Pixel C is the tablet model of NVIDIA's Tegra X1 platform: this tree inherits
[`device/nvidia/foster_tab`](https://github.com/LineageOS/android_device_nvidia_foster_tab)
and through it `device/nvidia/foster` and `t210-common`, and adds what is the Pixel C's
own: partitions, the FIT boot image, board firmware, audio, keyboard, SELinux,
thermal and media configuration.

Proprietary files: `./extract-files.py` with Google's ryu-opm8.190605.005 factory image
(see `proprietary-files.txt`).

Developed in the [tegra-x1-lineage](https://github.com/ThaMichie/tegra-x1-lineage)
project, which documents the port, the kernel and the tests behind it. The local
manifest is in [local_manifests](https://github.com/ThaMichie/local_manifests).
