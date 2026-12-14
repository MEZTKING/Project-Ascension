"""Run with Blender -b --factory-startup --python-exit-code 1 -P <absolute path>."""
from pathlib import Path
from math import sin, cos, tau
import bpy, json, random
from mathutils import Vector

out = Path(__file__).resolve().parents[2] / "art/village"
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version = 0
material = bpy.data.materials.new("Verdant • gouache")
material.use_nodes = True
nodes = material.node_tree.nodes
tex = nodes.new("ShaderNodeTexImage")
tex.image = bpy.data.images.load(str(out/"Atlas.png"))
tex.image.pack()
tex.location = (-400, 300)
shader = nodes.get("Principled BSDF")
shader.inputs["Roughness"].default_value = .89
material.node_tree.links.new(tex.outputs["Color"], shader.inputs["Base Color"])
assets = {}
verts, faces, uvs = [], [], []

def strip(rings, tile):
    """Join cross sections, splitting UVs at the back seam."""
    n = len(rings[0])
    start = len(verts)
    for row in rings:
        verts.extend(row)
    for j in range(len(rings)-1):
        for i in range(n):
            a = start+j*n+i
            b = start+j*n+(i+1)%n
            faces.append((a,b,b+n,a+n))
            for u,v in [(i,j),(i+1,j),(i+1,j+1),(i,j+1)]:
                u = u/n
                v = v/(len(rings)-1)
                uvs.append(((tile%2)*.5+.015+.47*u,(1-tile//2)*.5+.015+.47*v))

def branch(points):
    rings = []
    for k, (x,y,z,r) in enumerate(points):
        tangent = Vector(points[min(k+1,len(points)-1)][:3])-Vector(points[max(k-1,0)][:3])
        rot = tangent.to_track_quat('Z','Y')
        rings.append([Vector((x,y,z))+rot@Vector((r*cos(tau*i/8),r*sin(tau*i/8),0)) for i in range(8)])
    strip(rings,2)

def crown(x,y,z,r,tile):
    rings = []
    for level,(width,h) in enumerate(((.02,-.4),(.77,-.27),(1,0),(.78,.32),(.36,.5),(.015,.54))):
        row = []
        for i in range(12):
            a = i*tau/12
            w = r*width*rng.uniform(.85,1.14)
            row.append((x+w*cos(a)+h*.6,y+w*.85*sin(a),z+r*(h+.07*sin(3*a+level))))
        rings.append(row)
    strip(rings,tile)

def finish(name, offset):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    assert not mesh.validate()
    uv = mesh.uv_layers.new(name="Paint")
    for item,coord in zip(uv.data,uvs,strict=True):
        item.uv = coord
    mesh.materials.append(material)
    obj = bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    obj.location.x = offset
    for p in mesh.polygons:
        p.use_smooth = True
    mesh.calc_loop_triangles()
    assets[name] = dict(
        vertices=[[round(v.co.x,3),round(v.co.z,3),round(-v.co.y,3)] for v in mesh.vertices],
        uv=[[round(t.uv.x,4),round(1-t.uv.y,4)] for t in uv.data],
        triangles=[[mesh.loops[i].vertex_index+1 for i in f.loops]+[i+1 for i in f.loops] for f in mesh.loop_triangles])
    print(name,len(mesh.loop_triangles),"triangles")
    verts.clear()
    faces.clear()
    uvs.clear()

for tile,name in enumerate(("Pine","Cherry")):
    rng=random.Random(44+tile)
    branch([(0,0,-.3,1.5),(.25,0,1.6,.89),(.9,.2,5,.71),(-.4,.1,8,.56),(-1,.4,11,.36),(.3,0,14,.12)])
    for i in range(5):
        a = i*tau/5
        branch([(0,0,1.3,.52),(1.2*cos(a),1.2*sin(a),.54,.38),(2.8*cos(a),2.8*sin(a),-.1,.08)])
    for i in range(7):
        a=i*2.39+tile
        reach=6.4-i*.64
        x,y=reach*cos(a),reach*sin(a)
        h=8+i*.96
        branch([(.75-i*.28,.15,h-3,.42),(.57*x,.57*y,h-1.6,.29),(x,y,h,.09)])
        crown(x,y,h,3.8-i*.11,tile)
        crown(x*.83-y*.28,y*.83+x*.28,h+.78,2.38,tile)
    crown(.3,0,14.7,3.65,tile)
    finish(name,tile*22)

# Roof skin in local slope space, courses running across the pitch.
for section in range(3):
    start=len(verts)
    for j in range(7):
        for i in range(25):
            verts.append((4.15-j*8.3/6,-7+(section+i/24)*14/3,.38+.105*cos(i*tau/6)+.08*(j%2)))
    for j in range(6):
        for i in range(24):
            k=start+j*25+i
            faces.append((k,k+1,k+26,k+25))
            for u,v in [(i,j),(i+1,j),(i+1,j+1),(i,j+1)]:
                uvs.append((.515+.47*u/24,.015+.47*v/6))
finish("Tile",44)
import sys
sys.path.insert(0,str(Path(__file__).parent))
from coast import make_coast
material=material.copy()
material.name="Tidework"
paint=bpy.data.images.load(str(out/"Tidework.png"))
paint.pack()
next(n for n in material.node_tree.nodes if n.type=="TEX_IMAGE").image=paint
make_coast(verts,faces,uvs,finish)
bpy.ops.wm.save_as_mainfile(filepath=str(out/"Verdant.blend"))
bpy.ops.export_scene.gltf(filepath=str(out/"Verdant.glb"),export_format='GLB')
(out/"geometry.json").write_text(json.dumps(assets,separators=(',',':')))
