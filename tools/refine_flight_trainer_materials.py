"""Original CC0 trainer material-only refinement; no geometry/textures added.

Run from the repository: python tools/refine_flight_trainer_materials.py --write
The recipe is idempotent; --check refuses a model with different materials.
"""
import argparse
import json
from pathlib import Path
import struct

PROFILE = {
    'ivory-paint': ([.92, .92, .88, 1], .02, .55),
    'aviation-blue': ([.035, .11, .18, 1], .04, .55),
    'glazing': ([.025, .065, .09, 1], .08, .28),
    'satin-aluminium': ([.55, .61, .65, 1], .35, .6),
    'tyres-propeller': ([.015, .02, .025, 1], 0, .78),
}

def unpack(raw):
    if len(raw) < 20 or struct.unpack_from('<III', raw) != (0x46546c67, 2, len(raw)):
        raise ValueError('Invalid GLB header')
    chunks = []
    offset = 12
    while offset < len(raw):
        if offset + 8 > len(raw):
            raise ValueError('Truncated chunk header')
        size, kind = struct.unpack_from('<II', raw, offset)
        offset += 8
        if size % 4 or offset + size > len(raw):
            raise ValueError('Truncated or unaligned chunk')
        chunks.append((kind, raw[offset:offset + size]))
        offset += size
    if not chunks or chunks[0][0] != 0x4e4f534a:
        raise ValueError('JSON must be the first chunk')
    return json.loads(chunks[0][1]), chunks[1:]

def refine(raw):
    document, binary_chunks = unpack(raw)
    found = set()
    for material in document['materials']:
        recipe = PROFILE.get(material.get('name'))
        if recipe is None:
            continue
        found.add(material['name'])
        colour, metallic, roughness = recipe
        pbr = material['pbrMetallicRoughness']
        pbr['baseColorFactor'] = colour
        pbr['metallicFactor'] = metallic
        pbr['roughnessFactor'] = roughness
    if found != set(PROFILE):
        raise ValueError('Expected original trainer material identities')
    encoded = json.dumps(document, separators=(',', ':'), allow_nan=False).encode()
    encoded += b' ' * ((-len(encoded)) % 4)
    payload = b''.join(struct.pack('<II', len(data), kind) + data
                       for kind, data in [(0x4e4f534a, encoded), *binary_chunks])
    return struct.pack('<III', 0x46546c67, 2, 12 + len(payload)) + payload

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument('--write', action='store_true')
    group.add_argument('--check', action='store_true')
    args = parser.parse_args()
    path = Path(__file__).resolve().parents[1] / 'assets/flight_path_3d/trainer.glb'
    original = path.read_bytes()
    revised = refine(original)
    if args.check:
        return 0 if original == revised else 1
    path.write_bytes(revised)
    return 0

if __name__ == '__main__':
    raise SystemExit(main())
