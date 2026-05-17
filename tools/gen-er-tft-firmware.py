#!/usr/bin/env python3
"""Build er-tft2.79-1.bin (MIPI DBI firmware) from MicroPython NV3007 init."""
import pathlib
import re
import sys

MAGIC = b"MIPI DBI\x00\x00\x00\x00\x00\x00\x00"
VERSION = 1

# Map _nv3007_init.py symbol names to command bytes
CMD = {
    "_CMD_SLPOUT": 0x11,
    "_CMD_NORON": 0x13,
    "_CMD_DISPON": 0x29,
    "_CMD_COLMOD": 0x3A,
    "_CMD_TEON": 0x35,
}


def parse_init_py(path: pathlib.Path) -> list[tuple[int, bytes]]:
    text = path.read_text(encoding="utf-8")
    seq: list[tuple[int, bytes]] = []
    for m in re.finditer(
        r"param_buf(?:\[:(\d+)\])?\s*=\s*(?:bytearray\(\[([^\]]+)\]\)|([0-9a-fx]+))",
        text,
    ):
        pass

    # Line-oriented parser for set_params calls
    param_buf: dict[int, int] = {}
    for line in text.splitlines():
        m = re.match(r"\s*param_buf\[(\d+)\]\s*=\s*(0x[0-9a-fA-F]+|\d+)", line)
        if m:
            param_buf[int(m.group(1))] = int(m.group(2), 0)
            continue
        m = re.match(r"\s*param_buf\[:(\d+)\]\s*=\s*bytearray\(\[([^\]]+)\]\)", line)
        if m:
            count = int(m.group(1))
            vals = [int(x.strip(), 0) for x in m.group(2).split(",")]
            for i, v in enumerate(vals[:count]):
                param_buf[i] = v
            continue
        m = re.match(r"\s*self\.set_params\(([^)]+)\)", line)
        if not m:
            continue
        args = m.group(1).split(",")
        cmd_tok = args[0].strip()
        if cmd_tok in CMD:
            cmd = CMD[cmd_tok]
        elif cmd_tok.startswith("0x") or cmd_tok.isdigit():
            cmd = int(cmd_tok, 0)
        else:
            continue
        if len(args) == 1:
            seq.append((cmd, b""))
            continue
        n = int(args[1].split(":")[-1].strip().rstrip("]"))
        seq.append((cmd, bytes(param_buf[i] for i in range(n))))
        param_buf.clear()

    # Sleep sequences from init()
    out: list[tuple[int, bytes]] = []
    i = 0
    while i < len(seq):
        cmd, params = seq[i]
        out.append((cmd, params))
        if cmd == 0x11 and i + 1 < len(seq):
            out.append((0x00, bytes([100])))  # SLPOUT -> 100 ms
        elif cmd == 0x13 and i + 1 < len(seq):
            out.append((0x00, bytes([50])))  # NORON -> 50 ms
        i += 1
    if out and out[-1][0] == 0x29:
        out.append((0x00, bytes([50])))  # DISPON -> 50 ms
    return out


def encode(seq: list[tuple[int, bytes]]) -> bytes:
    body = bytearray()
    for cmd, params in seq:
        body.append(cmd)
        body.append(len(params))
        body.extend(params)
    return MAGIC + bytes([VERSION]) + bytes(body)


def main() -> None:
    root = pathlib.Path(__file__).resolve().parents[1]
    init_py = (
        root.parent.parent
        / "2025-Communicator_Badge"
        / "firmware"
        / "lvgl_micropython"
        / "api_drivers"
        / "common_api_drivers"
        / "display"
        / "nv3007"
        / "_nv3007_init.py"
    )
    out = root / "linux" / "firmware" / "er-tft2.79-1.bin"
    if len(sys.argv) > 1:
        init_py = pathlib.Path(sys.argv[1])
    if len(sys.argv) > 2:
        out = pathlib.Path(sys.argv[2])

    seq = parse_init_py(init_py)
    data = encode(seq)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(data)
    print(f"wrote {out} ({len(data)} bytes, {len(seq)} commands)")


if __name__ == "__main__":
    main()
