import unittest, importlib.util, pathlib, json, copy
root=pathlib.Path(__file__).resolve().parents[1]
spec=importlib.util.spec_from_file_location("world_generator",root/"tools/generate-world.py")
m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
class WorldTests(unittest.TestCase):
    def setUp(self): self.data=json.loads((root/"worlds/manifests/naturals-valley.json").read_text())
    def test_deterministic(self):
        a=m.generate(self.data);self.assertEqual(a,m.generate(self.data));self.assertEqual(a.count("isl.add_path("),4)
        for s in self.data["stages"]: self.assertIn(s["id"]+"_landmark",a)
    def test_duplicate(self):
        self.data["stages"][1]["id"]=self.data["stages"][0]["id"]
        with self.assertRaises(ValueError): m.generate(self.data)
    def test_bounds(self):
        self.data["stages"][0]["x"]=500
        with self.assertRaises(ValueError): m.generate(self.data)
    def test_overlap(self):
        self.data["stages"][1]["x"]=self.data["stages"][0]["x"];self.data["stages"][1]["z"]=self.data["stages"][0]["z"]
        with self.assertRaises(ValueError): m.generate(self.data)
if __name__=="__main__": unittest.main()
