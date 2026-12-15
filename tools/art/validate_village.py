"""Check Blender export and the closed beach boundary without Blender or a GPU."""
import json
import math
import struct
from pathlib import Path

src = Path(__file__).resolve().parents[2] / "art/village"
models = json.loads((src/"geometry.json").read_bytes())
blob = (src/"Verdant.glb").read_bytes()
magic, version, size, length, kind = struct.unpack_from("<4s4I",blob)
assert (magic,version,size,kind)==(b"glTF",2,len(blob),0x4E4F534A)
glb = json.loads(blob[20:20+length])
assert {m["name"] for m in glb["meshes"]}==set(models)
assert len(glb["images"])==2 and all("bufferView" in image for image in glb["images"])
for name,m in models.items():
    assert 0<len(m["triangles"])<20000, name
    assert all(0<=v<=1 for uv in m["uv"] for v in uv), name
    assert all(math.isfinite(v) for p in m["vertices"] for v in p), name
    for tri in m["triangles"]:
        assert len(tri)==6 and all(1<=i<=len(m["vertices"]) for i in tri[:3]), name
        assert all(1<=i<=len(m["uv"]) for i in tri[3:]), name
street={"Wisteria","Bamboo","Bridge","Ceramics","Citrus","Crown","Sedge","Shoji","Skiff","Wake"}
assert street<=models.keys()
assert sum(len(models[n]["triangles"]) for n in street)<10000
assert max(abs(x) for x,y,z in models["Shoji"]["vertices"])<=1.01
assert max(abs(z) for x,y,z in models["Bridge"]["vertices"])<6.65
strand=models["Strand"]["vertices"]
assert len(strand)==192*5*4
for k in range(0,len(strand),20):
    for row in range(5):
        edge=k+4*row
        nxt=(edge+20)%len(strand)
        assert strand[edge+1]==strand[nxt] and strand[edge+2]==strand[nxt+3], edge
print(f"Verified {len(models)} models, embedded atlases and 192 closed shoreline sections")
