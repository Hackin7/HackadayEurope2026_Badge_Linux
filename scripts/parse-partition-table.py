#!/usr/bin/env python3
"""Print ESP-IDF partition table entries from a binary partition-table.bin."""
import struct
import sys

def main(path: str) -> None:
    data = open(path, "rb").read()
    off = 0
    while off + 32 <= len(data):
        ent = data[off : off + 32]
        magic = struct.unpack("<H", ent[0:2])[0]
        if magic != 0x50AA:
            off += 32
            continue
        typ, sub, o, sz = struct.unpack("<BBII", ent[2:12])
        label = ent[12:28].split(b"\x00")[0].decode("ascii", errors="replace")
        if typ == 0 and sub == 0:
            break
        print(f"{label}\t0x{o:x}\t0x{sz:x}")
        off += 32

if __name__ == "__main__":
    main(sys.argv[1])
