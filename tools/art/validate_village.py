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
from trail import route
trail=models["CapeTrail"]
assert len(trail["triangles"])<2700
# Each waypoint must meet the bevelled paving, allowing for the mortar joints.
paving=[(x,z) for x,y,z in trail["vertices"] if .09<=y<=.13]
nodes=route()
for x,z in nodes:
    assert min(math.hypot(a-x,b-z) for a,b in paving)<1.5, (x,z)
for tri in trail["triangles"]:
    points=[trail["vertices"][i-1] for i in tri[:3]]
    if max(p[1] for p in points)<=.13: continue
    for x,y,z in points:
        for (u,v),(a,b) in zip(nodes,nodes[1:]):
            dx,dz=a-u,b-v
            t=max(0,min(1,((x-u)*dx+(z-v)*dz)/(dx*dx+dz*dz)))
            assert math.hypot(x-u-t*dx,z-v-t*dz)>1.95, (x,z)
cape=models["TideSteps"]
assert len(cape["triangles"])<2200
# Top face centres of the two slabs on each server step.
for i in range(13):
    tops=[p for p in cape["vertices"] if abs(p[0]-(i+.5)*1.2)<.001 and abs(p[1]+(i+1)*.45-.025)<.001]
    assert len(tops)>=2 and min(p[2] for p in tops)<0<max(p[2] for p in tops)
street={"Wisteria","Bamboo","Bridge","Ceramics","Citrus","Crown","Sedge","Shoji","Skiff","Wake"}
assert street<=models.keys()
assert sum(len(models[n]["triangles"]) for n in street)<10000
assert max(abs(x) for x,y,z in models["Shoji"]["vertices"])<=1.01
assert max(abs(z) for x,y,z in models["Bridge"]["vertices"])<6.65
# No bank triangle may bridge a protected corridor, even when its vertices clear it.
for tri in models["Riverbank"]["triangles"]:
    xs=[models["Riverbank"]["vertices"][i-1][0] for i in tri[:3]]
    for center in (-22,0,22):
        assert max(xs)<=center-4.39 or min(xs)>=center+4.39
bank=models["Riverbank"]
assert len(bank["triangles"])<6000
for x,y,z in bank["vertices"]:
    assert min(abs(x-center) for center in (-22,0,22))>=4.39, (x,z)
    assert -.6<=y<=1.2 and abs(z)<6
assert len(models["WaterLily"]["triangles"])<=80
headland=models["Headland"]
assert 0<len(headland["triangles"])<1800
for tri in headland["triangles"]:
    face=[headland["vertices"][i-1] for i in tri[:3]]
    assert max(x for x,y,z in face)<102
    assert min(z for x,y,z in face)>4.2 or max(z for x,y,z in face)<-4.2
reef=models["Reef"]
assert len(reef["triangles"])<800
for x,y,z in reef["vertices"]:
    assert x>110 or y< -4.7
strand=models["Strand"]["vertices"]
assert len(strand)==192*5*4
# Check the actual dry/wet mesh edge separately from server collision.
for z in range(-18,19):
    edge=[]
    for i in range(0,len(strand),20):
        x1,_,z1=strand[i+3]
        x2,_,z2=strand[i+2]
        if x1>0 and z1<=z<z2:
            edge.append(x1+(x2-x1)*(z-z1)/(z2-z1))
    assert len(edge)==1 and edge[0]>104.5, (z,edge)
for k in range(0,len(strand),20):
    for row in range(5):
        edge=k+4*row
        nxt=(edge+20)%len(strand)
        assert strand[edge+1]==strand[nxt] and strand[edge+2]==strand[nxt+3], edge
print(f"Verified {len(models)} models, embedded atlases and 192 closed shoreline sections")
