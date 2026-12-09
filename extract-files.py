#!/usr/bin/env -S PYTHONPATH=../../../tools/extract-utils python3
#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Extracts the Pixel C's board files (proprietary-files*.txt) from Google's
# ryu-opm8.190605.005 factory image, an unpacked copy of it, or a running device,
# into vendor/google/dragon.

from extract_utils.main import (
    ExtractUtils,
    ExtractUtilsModule,
)

module = ExtractUtilsModule(
    'dragon',
    'google',
)

# The RT5677 DSP image only with DRAGON_FW_RT5677=yes (suspend deadlock, KU-26)
module.add_proprietary_file('proprietary-files-rt5677.txt').add_copy_files_guard(
    'DRAGON_FW_RT5677', 'yes'
)


if __name__ == '__main__':
    utils = ExtractUtils.device(module)
    utils.run()
