import hashlib
import json
from pathlib import Path
import struct
import unittest
from refine_flight_trainer_materials import PROFILE, refine, unpack
ROOT = Path(__file__).resolve().parents[1]

def sample():
    document = {'asset':{'version':'2.0'}, 'buffers':[{'byteLength':16}],
        'nodes':[{'name':'test','translation':[1,2,3]}],
        'materials':[{'name':name, 'pbrMetallicRoughness':{
          'baseColorFactor':[.1,.2,.3,1], 'metallicFactor':.1, 'roughnessFactor':.2}}
          for name in PROFILE]}
    data=json.dumps(document).encode();data+=b' '*((-len(data))%4)
    body=struct.pack('<II',len(data),0x4e4f534a)+data+struct.pack('<II',16,0x004e4942)+bytes(range(16))
    return struct.pack('<III',0x46546c67,2,12+len(body))+body

class MaterialRefinementTest(unittest.TestCase):
    def test_recipe_is_byte_deterministic_and_idempotent(self):
        revised=refine(sample())
        self.assertEqual(revised,refine(sample()))
        self.assertEqual(revised,refine(revised))

    def test_only_materials_change(self):
        before,old_chunks=unpack(sample());after,new_chunks=unpack(refine(sample()))
        self.assertEqual(old_chunks,new_chunks)
        self.assertEqual({k:v for k,v in before.items() if k!='materials'},
                         {k:v for k,v in after.items() if k!='materials'})
        self.assertEqual(len(before['materials']),len(after['materials']))
        for material in after['materials']:
            self.assertTrue(all(0<=x<=1 for x in material['pbrMetallicRoughness']['baseColorFactor']))
            self.assertEqual(material['pbrMetallicRoughness']['baseColorFactor'][3],1)

    def test_bad_or_truncated_input_refuses(self):
        for raw in [b'',sample()[:-1],b'bad'+sample()[3:]]:
            with self.subTest(length=len(raw)),self.assertRaises(ValueError):unpack(raw)

    def test_unexpected_material_identities_refuse(self):
        original=sample();changed=original.replace(b'ivory-paint',b'other-paint')
        with self.assertRaises(ValueError):refine(changed)

    def test_real_model_geometry_and_all_counts_match_accepted_baseline(self):
        baseline=json.loads((ROOT/'test/flight_path_3d/fixtures/mi_3d02_baseline.json').read_text())
        document,chunks=unpack((ROOT/'assets/flight_path_3d/trainer.glb').read_bytes())
        self.assertEqual(hashlib.sha256(chunks[0][1]).hexdigest(),baseline['binary_sha256'])
        metadata={k:v for k,v in document.items() if k!='materials'}
        self.assertEqual(hashlib.sha256(json.dumps(metadata,sort_keys=True,separators=(',',':')).encode()).hexdigest(),baseline['geometry_metadata_sha256'])
        for name in ['nodes','meshes','materials']:self.assertEqual(len(document[name]),baseline[name])
        triangles=sum(document['accessors'][p['indices']]['count']//3 for m in document['meshes'] for p in m['primitives'])
        self.assertEqual(triangles,baseline['triangles'])
        self.assertFalse(document.get('textures',[]))

    def test_real_model_is_at_the_reviewed_profile(self):
        raw=(ROOT/'assets/flight_path_3d/trainer.glb').read_bytes()
        self.assertEqual(raw,refine(raw))

if __name__=='__main__':unittest.main()
