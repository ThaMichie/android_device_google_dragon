#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

"""Release tools for the Pixel C: foster's (bootloader checks, resize), plus the FIT
boot image the Pixel C's bootloader (depthcharge) needs."""

import importlib.util
import os

_spec = importlib.util.spec_from_file_location(
    'foster_releasetools',
    os.path.join('device', 'nvidia', 'foster', 'releasetools', 'releasetools.py'))
_foster = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_foster)


def FullOTA_PostValidate(info):
  _foster.FullOTA_PostValidate(info)


def FullOTA_Assertions(info):
  _foster.FullOTA_Assertions(info)


def IncrementalOTA_Assertions(info):
  _foster.IncrementalOTA_Assertions(info)


def FullOTA_InstallEnd(info):
  AddDragonBootImage(info)


def IncrementalOTA_InstallEnd(info):
  AddDragonBootImage(info)


def AddDragonBootImage(info):
  """depthcharge needs a FIT kernel with the device tree: write
  install/boot-dragon.img over boot.img. In recovery, LNX points at the Pixel C's
  KERN-A (init.recovery.dragon.rc)."""
  info.script.AppendExtra('''ifelse(
  getprop("ro.hardware") == "dragon",
  (
    ui_print("Writing the Pixel C boot image");
    package_extract_file("install/boot-dragon.img", "/dev/block/by-name/LNX");
  )
);''')
