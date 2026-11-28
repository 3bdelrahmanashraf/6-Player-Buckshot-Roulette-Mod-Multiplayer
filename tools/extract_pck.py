#!/usr/bin/env python3
"""
Extract PCK from Buckshot Roulette executable
"""

import struct
import os
import sys

def extract_pck(exe_path, output_dir):
    """Extract the embedded PCK from Godot executable"""
    print(f"Reading executable: {exe_path}")

    with open(exe_path, 'rb') as f:
        data = f.read()

    print(f"Exe size: {len(data)} bytes ({len(data) / (1024*1024):.1f} MB)")

    # Find all GDPC occurrences
    positions = []
    pos = 0
    while True:
        pos = data.find(b'GDPC', pos)
        if pos == -1:
            break
        positions.append(pos)
        pos += 1

    print(f"Found {len(positions)} GDPC occurrences:")
    for p in positions:
        if p + 16 <= len(data):
            version = struct.unpack('<I', data[p+4:p+8])[0]
            file_count = struct.unpack('<I', data[p+8:p+12])[0]
            print(f"  Offset {p} (0x{p:X}): version={version}, file_count={file_count}")

    # Find valid Godot 4 PCK (version=2, reasonable file count)
    pck_start = None
    for p in positions:
        if p + 16 <= len(data):
            version = struct.unpack('<I', data[p+4:p+8])[0]
            file_count = struct.unpack('<I', data[p+8:p+12])[0]
            if version == 2 and file_count > 0 and file_count < 100000:
                pck_start = p
                print(f"\nSelected PCK at offset {pck_start} (0x{pck_start:X})")
                break

    if pck_start is None:
        print("ERROR: No valid Godot 4 PCK found!")
        return False

    # Extract PCK
    pck_data = data[pck_start:]
    os.makedirs(output_dir, exist_ok=True)
    pck_path = os.path.join(output_dir, 'game.pck')

    with open(pck_path, 'wb') as f:
        f.write(pck_data)

    print(f"PCK extracted to: {pck_path} ({len(pck_data)} bytes)")
    return True

def main():
    exe_path = r"D:\Buckshot Roulette\Buckshot Roulette.exe"
    output_dir = r"D:\5-6 Buckshot Roulette Mod\repo\extracted-pck"

    if not os.path.exists(exe_path):
        print(f"ERROR: Executable not found at {exe_path}")
        return 1

    success = extract_pck(exe_path, output_dir)
    return 0 if success else 1

if __name__ == '__main__':
    sys.exit(main())