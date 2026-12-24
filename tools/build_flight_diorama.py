"""Deterministic original low-poly diorama, no textures or third-party assets.

Layout coordinates: +X east, -Z north, +Y up. Decorative elevation never
feeds the navigation model. Rebuild with --write, verify pinned bytes --check.
"""
import argparse
import hashlib
import json
import math
from pathlib import Path
import struct

ROOT = Path(__file__).resolve().parents[1]
ASSET = ROOT / 'assets/flight_path_3d/diorama.glb'
MANIFEST = ROOT / 'assets/flight_path_3d/diorama_geometry.json'
RADIUS = 12.0  # max speed 300 km/h * 2 h * .02 scene units/km
EXTENT = 13.5
ROWS = 24
COLS = 10


def river(z):
    centre = 4.2 + 1.6 * math.sin(z * .28)
    return centre - 1.15, centre + 1.15


def height(x, z):
    # Keep route disk clear, including conservative aircraft wing/gear margin.
    # Peripheral smooth hills become faceted only when sampled into triangles.
    r = math.hypot(x, z)
    edge = max(0., min(1., (r - 15.5) / 2.0))
    rolling = .52 + .23 * math.sin(x * .48 + z * .21) + .19 * math.cos(z * .62)
    y = -.30 + .38 * math.sin(x * .25 + z * .15) * math.cos(z * .30) + edge * 2.3 * rolling
    left, right = river(z)
    bank = min(abs(x - left), abs(x - right))
    y = -.48 + (y + .48) * min(1., bank / 1.3)
    # Start pad underside uses the retained legacy calibration top .10.
    if r < 3.0:
        t = max(0., min(1., (r - .8) / 2.2))
        y = .10 + (y - .10) * t*t*(3-2*t)
    return y


class Builder:
    def __init__(self):
        self.positions, self.normals, self.colors = [], [], []
        self.sections = {}
        self.current = ''

    def triangle(self, a, b, c, color):
        u = [b[i] - a[i] for i in range(3)]
        v = [c[i] - a[i] for i in range(3)]
        normal = [u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0]]
        length = math.sqrt(sum(x*x for x in normal))
        if length < 1e-10:
            raise ValueError('Degenerate triangle')
        for point in [a, b, c]:
            self.positions.extend(point)
            self.normals.extend(n / length for n in normal)
            self.colors.extend([*color, 1.])
        self.sections[self.current] = self.sections.get(self.current, 0) + 1

    def quad(self, a, b, c, d, color):
        self.triangle(a, b, c, color)
        self.triangle(a, c, d, color)

    def cone(self, x, y, z, radius, top, color, sides=5):
        for i in range(sides):
            t, u = i*math.tau/sides, (i+1)*math.tau/sides
            a = (x+radius*math.cos(t), y, z+radius*math.sin(t))
            b = (x+radius*math.cos(u), y, z+radius*math.sin(u))
            shade = .86 + .14 * i/(sides-1)
            self.triangle(a, (x,top,z), b, tuple(c*shade for c in color))

    def rock(self, x, z, radius, h):
        y = height(x,z)
        self.cone(x,y,z,radius,y+h,(.48,.53,.47),6)


def geometry():
    b = Builder()
    palette = [(.26,.42,.06),(.34,.48,.08),(.39,.53,.10),(.43,.57,.13),(.30,.45,.09)]
    rows = []
    b.current = 'land'
    for i in range(ROWS + 1):
        z = -EXTENT + 2*EXTENT*i/ROWS
        left,right = river(z)
        row=[]
        for lo,hi in [(-EXTENT,left),(right,EXTENT)]:
            points=[]
            for j in range(COLS+1):
                x=lo+(hi-lo)*j/COLS
                zz=z
                if 0<j<COLS and 0<i<ROWS:
                    x+=.24*math.sin(i*1.7+j*2.1)
                    zz+=.17*math.sin(i*2.3+j*1.2)
                points.append((x,height(x,zz),zz))
            row.append(points)
        rows.append(row)
    for i in range(ROWS):
        for side in range(2):
            for j in range(COLS):
                # Same surface vertices across cells; per-face normals/colour.
                a,d = rows[i][side][j:j+2]
                q,c = rows[i+1][side][j:j+2]
                color=palette[(i*17+j*7+side*3)%len(palette)]
                shade=tuple(v*.94 for v in color)
                if (i+j)%2:
                    b.triangle(a,q,d,color);b.triangle(q,c,d,shade)
                else:
                    b.triangle(a,q,c,color);b.triangle(a,c,d,shade)
    b.current = 'water'
    blues=[(.10,.51,.68),(.12,.56,.72),(.13,.58,.75)]
    for i in range(ROWS):
        z0,z1=rows[i][0][0][2],rows[i+1][0][0][2]
        l0,r0=river(z0); l1,r1=river(z1)
        # Add a centre seam to break rectangular colour striping into facets.
        m0,m1=(l0+r0)/2,(l1+r1)/2
        for lo0,hi0,lo1,hi1 in [(l0,m0,l1,m1),(m0,r0,m1,r1)]:
            b.quad((lo0,-.58,z0),(lo1,-.58,z1),(hi1,-.58,z1),(hi0,-.58,z0),blues[i%3])
    b.current='banks'
    for i in range(ROWS):
        for side,j in [(0,COLS),(1,0)]:
            a=rows[i][side][j];d=rows[i+1][side][j]
            b.quad(a,(a[0],-.58,a[2]),(d[0],-.58,d[2]),d,(.65,.58,.30))
    b.current='boundary'
    boundary=[]
    for side,j in [(0,0),(1,COLS)]:
        boundary.extend((rows[i][side][j],rows[i+1][side][j]) for i in range(ROWS))
    for i in [0,ROWS]:
        for side in range(2):
            boundary.extend((rows[i][side][j],rows[i][side][j+1]) for j in range(COLS))
        z=rows[i][0][0][2];l,r=river(z)
        boundary.append(((l,-.58,z),(r,-.58,z)))
    for a,d in boundary:
        b.quad(a,(a[0],-1.1,a[2]),(d[0],-1.1,d[2]),d,(.37,.22,.10))
    decorations=[]
    # All taller decoration footprints stay strictly outside the entire route
    # disk, not just the currently selected heading. Never move a target.
    for i,(x,z) in enumerate([(-11,-9),(-8,-12),(-12,-5),(-10,10),(-6,12),(2,13),(9,10),(12,7),(12,-8),(-12,9),(9,-12),(12,11)]):
        radius=.46
        if math.hypot(x,z)-radius <= RADIUS+1.1: continue
        l,r=river(z)
        if l-.7 < x < r+.7: continue
        y=height(x,z)
        b.current='trees'
        # Tiny trunk, then three overlapping five-sided foliage cones.
        b.cone(x,y,z,.11,y+.6,(.30,.18,.07),5)
        for base,rad,top in [(y+.25,.46,y+1.05),(y+.65,.37,y+1.4),(y+1.0,.27,y+1.75)]:
            b.cone(x,base,z,rad,top,(.07,.32+.025*(i%3),.08))
        decorations.append({'kind':'tree','x':x,'z':z,'radius':radius,'top':y+1.75})
    for x,z in [(-12,-10),(-11,8),(-6,-12),(10,10),(12,-5),(11,-11),(-12,4)]:
        if math.hypot(x,z)-.6<=RADIUS+1.1:continue
        b.current='rocks'; b.rock(x,z,.36,.30);b.rock(x+.32,z+.15,.22,.19)
        decorations.append({'kind':'rocks','x':x,'z':z,'radius':.6,'top':height(x,z)+.3})
    for x,z in [(-11,-8),(-8,-11),(10,-10),(11,9),(-12,7),(7,12),(12,-7)]:
        if math.hypot(x,z)-.3<=RADIUS+1.1:continue
        b.current='vegetation'
        for dx,dz,h in [(-.15,0,.24),(.12,.12,.35),(0,-.16,.28)]:
            b.cone(x+dx,height(x+dx,z+dz),z+dz,.14,height(x+dx,z+dz)+h,(.38,.51,.06),4)
        decorations.append({'kind':'vegetation','x':x,'z':z,'radius':.3,'top':height(x,z)+.35})
    return b,decorations


def build():
    b,decorations=geometry(); n=len(b.positions)//3
    doc={'asset':{'version':'2.0','generator':'Math Intelligence original deterministic diorama v1'},'scene':0,'scenes':[{'nodes':[0]}],'nodes':[{'name':'decorative-diorama','mesh':0}],
        'meshes':[{'primitives':[{'attributes':{'POSITION':0,'NORMAL':1,'COLOR_0':2},'indices':3,'material':0}]}],
        'materials':[{'name':'matte-vertex-colour','doubleSided':True,'pbrMetallicRoughness':{'baseColorFactor':[1,1,1,1],'metallicFactor':0,'roughnessFactor':.95}}], 'bufferViews':[], 'accessors':[]}
    payload=bytearray()
    for values,size,kind in [(b.positions,3,'VEC3'),(b.normals,3,'VEC3'),(b.colors,4,'VEC4'),(list(range(n)),1,'SCALAR')]:
        offset=len(payload);isindex=kind=='SCALAR';raw=struct.pack('<'+('H' if isindex else 'f')*len(values),*values)
        payload.extend(raw);payload.extend(b'\0'*((-len(payload))%4))
        idx=len(doc['bufferViews']);doc['bufferViews'].append({'buffer':0,'byteOffset':offset,'byteLength':len(raw),'target':34963 if isindex else 34962})
        accessor={'bufferView':idx,'componentType':5123 if isindex else 5126,'count':n,'type':kind}
        if idx==0:
            accessor['min']=[min(values[k::3]) for k in range(3)];accessor['max']=[max(values[k::3]) for k in range(3)]
        doc['accessors'].append(accessor)
    doc['buffers']=[{'byteLength':len(payload)}]
    raw=json.dumps(doc,sort_keys=True,separators=(',',':')).encode();raw+=b' '*((-len(raw))%4)
    body=struct.pack('<II',len(raw),0x4e4f534a)+raw+struct.pack('<II',len(payload),0x004e4942)+payload
    glb=struct.pack('<III',0x46546c67,2,12+len(body))+body
    manifest={'schemaVersion':1,'generator':'tools/build_flight_diorama.py','original':True,'triangles':n//3,'vertices':n,'meshes':1,'primitives':1,'materials':1,'textures':0,'sections':b.sections,'glb_bytes':len(glb),'buffer_payload_bytes':len(payload),'glb_sha256':hashlib.sha256(glb).hexdigest(),'extent':EXTENT,'route_clearance_radius':RADIUS,'route_ground_ceiling':.15,'decorations':decorations}
    return glb,(json.dumps(manifest,sort_keys=True,indent=2)+'\n').encode()


def main():
    parser=argparse.ArgumentParser();parser.add_argument('--write',action='store_true');parser.add_argument('--check',action='store_true');args=parser.parse_args();glb,meta=build()
    if args.write:ASSET.write_bytes(glb);MANIFEST.write_bytes(meta)
    if args.check and (ASSET.read_bytes()!=glb or MANIFEST.read_bytes()!=meta):raise SystemExit('Diorama differs from deterministic recipe')
    print(meta.decode())

if __name__=='__main__':main()
