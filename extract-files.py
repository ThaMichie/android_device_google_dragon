#!/usr/bin/env -S PYTHONPATH=../../../tools/extract-utils python3
#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Extracts the Pixel C's board files (proprietary-files.txt) from Google's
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

if __name__ == '__main__':
    utils = ExtractUtils.device(module)
    utils.run()
