"""Validate a trusted Pi build receipt without executing ARM code locally."""
import hashlib
import json


def verify_arm(data, receipt):
    if hashlib.sha256(data).hexdigest() != receipt['sha256']:
        raise SystemExit('ARM64 download checksum mismatch')
    # ELF64, little-endian, EM_AARCH64.
    if data[:6] != b'\x7fELF\x02\x01' or data[18:20] != b'\xb7\x00':
        raise SystemExit('Expected an ARM64 ELF executable')
    info = receipt['info']
    # Match the exact preload source emitted by embed.py, not just the filename.
    embedded = 'return ' + json.dumps(json.dumps(info, sort_keys=True))
    if (info['product'] != 'lca' or info['target'] != 'linux-arm64' or not info['updates']
            or embedded.encode() not in data):
        raise SystemExit('ARM64 build metadata mismatch')
    return info
