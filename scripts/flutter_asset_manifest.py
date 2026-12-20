"""Bounded StandardMessageCodec support for Flutter AssetManifest.bin.

Only the manifest's null/bool/int/double/string/list/map types are supported.
Unknown types, malformed sizes, duplicate keys and trailing bytes fail closed.
The wire format is checked against Flutter's own codec in a host test.
"""
from __future__ import annotations

import struct


def encode(value: object) -> bytes:
    out = bytearray()

    def size(n: int) -> None:
        if n < 254:
            out.append(n)
        elif n <= 65535:
            out.extend(b"\xfe" + struct.pack("<H", n))
        else:
            out.extend(b"\xff" + struct.pack("<I", n))

    def write(v: object) -> None:
        if v is None:
            out.append(0)
        elif type(v) is bool:
            out.append(1 if v else 2)
        elif type(v) is int:
            if -(2**31) <= v < 2**31:
                out.extend(b"\x03" + struct.pack("<i", v))
            else:
                out.extend(b"\x04" + struct.pack("<q", v))
        elif type(v) is float:
            out.append(6)
            out.extend(b"\0" * (-len(out) % 8))
            out.extend(struct.pack("<d", v))
        elif isinstance(v, str):
            data = v.encode("utf-8")
            out.append(7)
            size(len(data))
            out.extend(data)
        elif isinstance(v, list):
            out.append(12)
            size(len(v))
            for item in v:
                write(item)
        elif isinstance(v, dict):
            out.append(13)
            size(len(v))
            for key, item in v.items():
                write(key)
                write(item)
        else:
            raise ValueError(f"unsupported manifest value: {type(v).__name__}")

    write(value)
    return bytes(out)


def decode(data: bytes) -> object:
    pos = 0

    def take(n: int) -> bytes:
        nonlocal pos
        if n < 0 or pos + n > len(data):
            raise ValueError("truncated asset manifest")
        chunk = data[pos:pos + n]
        pos += n
        return chunk

    def size() -> int:
        first = take(1)[0]
        if first < 254:
            return first
        return struct.unpack("<H" if first == 254 else "<I",
                             take(2 if first == 254 else 4))[0]

    def read(depth: int = 0) -> object:
        if depth > 32:
            raise ValueError("asset manifest nesting too deep")
        tag = take(1)[0]
        if tag in (0, 1, 2):
            return (None, True, False)[tag]
        if tag in (3, 4):
            return struct.unpack("<i" if tag == 3 else "<q", take(4 if tag == 3 else 8))[0]
        if tag == 6:
            take(-pos % 8)
            return struct.unpack("<d", take(8))[0]
        if tag == 7:
            return take(size()).decode("utf-8")
        if tag in (12, 13):
            count = size()
            if count > len(data):
                raise ValueError("impossible manifest collection size")
            if tag == 12:
                return [read(depth + 1) for _ in range(count)]
            result = {}
            for _ in range(count):
                key = read(depth + 1)
                if not isinstance(key, str) or key in result:
                    raise ValueError("invalid or duplicate manifest key")
                result[key] = read(depth + 1)
            return result
        raise ValueError(f"unsupported asset manifest tag {tag}")

    result = read()
    if pos != len(data):
        raise ValueError("trailing asset manifest bytes")
    return result
