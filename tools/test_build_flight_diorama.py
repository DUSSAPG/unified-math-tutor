"""Geometry and safety regressions independent of visual judgement."""
import hashlib
import json
import math
import struct
import unittest
from collections import Counter
from build_flight_diorama import build, geometry, ASSET, MANIFEST, ROOT, river, height


def decode():
    raw=ASSET.read_bytes();magic,version,total=struct.unpack_from('<III',raw)
    assert (magic,version,total)==(0x46546c67,2,len(raw))
    size,kind=struct.unpack_from('<II',raw,12);assert kind==0x4e4f534a
    doc=json.loads(raw[20:20+size]);offset=20+size;length,kind=struct.unpack_from('<II',raw,offset);assert kind==0x004e4942
    return doc,raw[offset+8:offset+8+length]


def attribute(index):
    doc,data=decode();a=doc['accessors'][index];v=doc['bufferViews'][a['bufferView']]
    widths={'VEC3':3,'VEC4':4,'SCALAR':1};fmt='H' if a['componentType']==5123 else 'f'
    return struct.unpack_from('<'+fmt*(a['count']*widths[a['type']]),data,v['byteOffset'])


class DioramaTest(unittest.TestCase):
    def test_byte_reproducible_and_pinned(self):
        a,m=build();self.assertEqual((a,m),build());self.assertEqual(a,ASSET.read_bytes());self.assertEqual(m,MANIFEST.read_bytes())
        self.assertEqual(hashlib.sha256(a).hexdigest(),json.loads(m)['glb_sha256'])

    def test_bounded_mesh_budget_and_no_textures(self):
        d,p=decode();m=json.loads(MANIFEST.read_bytes())
        self.assertEqual(len(d['meshes']),1);self.assertEqual(len(d['materials']),1);self.assertFalse(d.get('textures'))
        self.assertLessEqual(m['triangles'],2700);self.assertLess(m['buffer_payload_bytes'],400000)
        self.assertEqual(m['vertices'],3*m['triangles']);self.assertEqual(len(p),d['buffers'][0]['byteLength'])

    def test_triangle_normals_winding_and_finite_attributes(self):
        p=attribute(0);norm=attribute(1);colors=attribute(2)
        self.assertTrue(all(math.isfinite(x) for x in p+norm+colors));self.assertTrue(all(0<=c<=1 for c in colors))
        for i in range(0,len(p),9):
            a,b,c=[p[i+j:i+j+3] for j in [0,3,6]];u=[b[k]-a[k] for k in range(3)];v=[c[k]-a[k] for k in range(3)]
            n=[u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0]]
            length=math.sqrt(sum(x*x for x in n));self.assertGreater(length,1e-6)
            self.assertTrue(all(abs(n[k]/length-norm[i+k])<1e-5 for k in range(3)))
            if i<960*9:self.assertGreater(n[1],0)

    def test_every_land_triangle_clear_of_all_possible_routes(self):
        p=attribute(0)
        # Sample interiors, not only vertices: a triangle can cross the disk
        # even when all three vertices lie outside it.
        for i in range(0,960*9,9):
            vertices=[p[i+j:i+j+3] for j in [0,3,6]]
            for j in range(11):
                for k in range(11-j):
                    weights=[j/10,k/10,1-(j+k)/10];x,y,z=[sum(weights[t]*vertices[t][axis] for t in range(3)) for axis in range(3)]
                    if math.hypot(x,z)<=13.01:self.assertLessEqual(y,.15)
        # Conservative triangle containment proof: high triangles have their
        # entire X/Z AABB strictly outside the route disk.
        for i in range(0,960*9,9):
            v=[p[i+j:i+j+3] for j in [0,3,6]]
            if max(q[1] for q in v)<=.15:continue
            dx=max(min(q[0] for q in v),0,-max(q[0] for q in v));dz=max(min(q[2] for q in v),0,-max(q[2] for q in v))
            self.assertGreater(math.hypot(dx,dz),13)

    def test_decorations_clear_entire_route_disk_and_start(self):
        m=json.loads(MANIFEST.read_bytes());self.assertTrue(m['decorations'])
        for d in m['decorations']:self.assertGreater(math.hypot(d['x'],d['z'])-d['radius'],13.1)
        self.assertEqual(height(0,0),.1)
        self.assertEqual({x['kind'] for x in m['decorations']},{'tree','rocks','vegetation'})

    def test_surface_has_shared_edges_and_only_expected_boundary(self):
        b,_=geometry();p=b.positions;edges=Counter()
        for i in range(0,960*9,9):
            vertices=[tuple(p[i+j:i+j+3]) for j in [0,3,6]]
            for j in range(3):edges[tuple(sorted((vertices[j],vertices[(j+1)%3])))] += 1
        self.assertTrue(all(n in [1,2] for n in edges.values()))
        self.assertEqual(sum(n==1 for n in edges.values()),136)
        for (a,b),count in edges.items():
            if count!=1:continue
            self.assertTrue(abs(a[0])==13.5 and abs(b[0])==13.5 or abs(a[2])==13.5 and a[2]==b[2] or
                all(min(abs(v[0]-r) for r in river(v[2]))<1e-10 for v in [a,b]))

    def test_aircraft_and_math_remain_pinned(self):
        self.assertEqual(hashlib.sha256((ROOT/'assets/flight_path_3d/trainer.glb').read_bytes()).hexdigest(),'11968b7e4bb9ea32025c854119b828bca1bd2e3e6638211080f5aa39f7b21ee0')

if __name__=='__main__':unittest.main()
