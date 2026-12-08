#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
"""Build the Pixel C's WPA3 Wi-Fi firmware from the stock file at build time.

The stock BCM4354 firmware (fw_bcmdhd.bin 7.35.107.1, extracted unchanged into the
vendor repository) gets the tegra-x1-lineage project's external-SAE patch. The patch
comes as sae-patch.json, which holds only the project's own bytes (made by
firmware/bcm4354-wpa3/build.py --export there): the compiled code, the hook
instructions, the new heap start and the "cap" bytes. Four bytes per entry hook (the
instruction the hook replays) are copied from the input here, so no Broadcom byte is
in the manifest.

Usage: apply_sae_patch.py <fw_bcmdhd.bin> <sae-patch.json> <out.bin>
Refuses any input other than the stock file, and any result other than the one the
manifest names: the patch's addresses fit only that build. Before writing, it checks
that the manifest carries no stock bytes: no run of 8 or more bytes from its code or
edits may also occur in the stock image (all-0x00/0xff runs aside), except the short
runs listed in SHARED with their reason.
"""
import hashlib
import json
import sys

RUN = 8
# Runs of RUN bytes in the manifest that also occur somewhere in the stock image, by
# coincidence: (address in the patched image, bytes) -> reason. Any other shared run,
# or a longer one, fails the build.
SHARED = {
    (0x21bf0f, 'fe06b0bde8f08700'): 'gcc function epilogue in our sae.c code',
    (0x21c014, 'b9f1000f22d0b8f1'): 'gcc compare-and-branch pair in our sae.c code',
    (0x21c31a, '5f73746174757300'): 'tail of our "auth_status" iovar name string',
    (0x1e663d, '2000000000000000'): 'space + zero padding after our "sae_ext" cap token',
}


def plain(g):
    return g.count(0) == len(g) or g.count(0xff) == len(g)


def check_own_bytes(stock, m):
    grams = set()
    for i in range(len(stock) - RUN + 1):
        grams.add(stock[i:i + RUN])
    blobs = [(m['patch_base'], bytes.fromhex(m['code']))]
    blobs += [(e['address'], bytes.fromhex(e['bytes'])) for e in m['edits']]
    bad = []
    for base, b in blobs:
        i = 0
        while i <= len(b) - RUN:
            g = b[i:i + RUN]
            if g in grams and not plain(g):
                j = i + RUN
                while j < len(b) and b[i:j + 1] in stock:
                    j += 1
                if j - i > RUN or (base + i, g.hex()) not in SHARED:
                    bad.append('0x%x %s' % (base + i, b[i:j].hex()))
                i = j
            else:
                i += 1
    if bad:
        sys.exit('manifest bytes also found in the stock image: ' + ', '.join(bad))


def main():
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    src, manifest, out = sys.argv[1:]
    stock = open(src, 'rb').read()
    m = json.load(open(manifest))
    got = hashlib.sha256(stock).hexdigest()
    if got != m['input_sha256']:
        sys.exit('%s: sha256 %s is not the Pixel C stock firmware %s' % (src, got, m['input_sha256']))
    check_own_bytes(stock, m)
    base = m['ram_base']
    fw = bytearray(stock)
    pad = m['patch_base'] - base - len(fw)
    if pad < 0:
        sys.exit('patch base inside the stock image')
    code = bytearray.fromhex(m['code'])
    for s in m['slots']:
        a = s['input_address'] - base
        code[s['code_offset']:s['code_offset'] + s['length']] = stock[a:a + s['length']]
    fw += bytes(pad) + code
    for e in m['edits']:
        b = bytes.fromhex(e['bytes'])
        a = e['address'] - base
        if a < 0 or a + len(b) > len(stock):
            sys.exit('edit at 0x%x outside the stock image' % e['address'])
        fw[a:a + len(b)] = b
    got = hashlib.sha256(fw).hexdigest()
    if got != m['output_sha256']:
        sys.exit('result sha256 %s, manifest expects %s' % (got, m['output_sha256']))
    with open(out, 'wb') as f:
        f.write(fw)


if __name__ == '__main__':
    main()
