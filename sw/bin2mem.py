#!/usr/bin/env python3
"""Convert a raw binary into a $readmemh file: one 32-bit hex word per line.

usage: bin2mem.py <in.bin> <out.mem> [offset_bytes]
  offset_bytes: where the binary starts inside the 1 KB memory
                (data memory's image starts at 0x10, see link.ld)
"""
import sys

src, dst = sys.argv[1], sys.argv[2]
offset = int(sys.argv[3], 0) if len(sys.argv) > 3 else 0

data = b"\x00" * offset + open(src, "rb").read()
data += b"\x00" * (-len(data) % 4)
words = [int.from_bytes(data[i:i + 4], "little") for i in range(0, len(data), 4)]
if len(words) > 256:
    sys.exit(f"{dst}: needs {len(words)} words, memory holds 256 (1 KB)")
words += [0] * (256 - len(words))
with open(dst, "w") as f:
    f.writelines(f"{w:08x}\n" for w in words)
print(f"{dst}: {len(data) // 4 - offset // 4} words used")
