"""Blender composition check of East Cape. Run after opening Verdant.blend."""
import bpy
from mathutils import Vector
from pathlib import Path

scene=bpy.context.scene
for obj in list(scene.objects):
    obj.hide_render=True

def mount(name,x,y,z,scale=1,yaw=0):
    obj=bpy.data.objects[name].copy()
    scene.collection.objects.link(obj)
    obj.location=(x,-z,y)
    obj.scale=(scale,scale,scale) if isinstance(scale,(int,float)) else scale
    obj.rotation_euler.z=yaw
    obj.hide_render=False

mount('Headland',0,0,0)
mount('Reef',0,0,0)
mount('TideSteps',83,1,0)
mount('Strand',0,0,0)
mount('Sea',0,-7.42,0)
mount('Wake',0,0,0)
mount('Meadow',0,1,0)
mount('Cherry',94,.9,13,1.08)
mount('Cherry',91,.9,-17,.94)
mount('Pine',81,.9,-12,.87)
mount('Karst',170,-14,-56,(28,32,46))
mount('Cherry',173.08,33.47,-56,.86)
mount('Karst',201,-14,104,(44,41,61))
mount('Cherry',205.84,48.95,104,1.2)
# Stand-ins for the existing rectangular server supports in the review only.
for s in (-1,0,1):
    bpy.ops.mesh.primitive_cube_add(location=(85 if s else 73,-15*s,-2.52))
    obj=bpy.context.object
    obj.scale=(15,10,3.42) if s else (10,5,3.42)
    mat=bpy.data.materials.new('Turf support')
    mat.use_nodes=True
    mat.node_tree.nodes.get('Principled BSDF').inputs['Base Color'].default_value=(.24,.44,.11,1)
    obj.data.materials.append(mat)

bpy.ops.object.camera_add(location=(128,-28,11))
cam=bpy.context.object
cam.rotation_euler=(Vector((105,2,1))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.lens=32
scene.camera=cam
scene.world=bpy.data.worlds.new("Review")
scene.world.use_nodes=True
scene.world.node_tree.nodes.get('Background').inputs['Color'].default_value=(.39,.68,1,1)
bpy.ops.object.light_add(type='SUN')
sun=bpy.context.object
sun.rotation_euler=(.35,.72,.3)
sun.data.energy=3
scene.render.engine='CYCLES'
scene.cycles.samples=6
scene.render.resolution_x=960
scene.render.resolution_y=540
scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
scene.render.filepath=str(Path(__file__).resolve().parents[2]/'docs/testing/screens/EastCape.png')
bpy.ops.render.render(write_still=True)
