"""Headless art review using exported geometry. No changes saved to the blend."""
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
    obj.scale=(scale,scale,scale)
    obj.rotation_euler.z=yaw
    obj.hide_render=False

mount('CapeTrail',0,1,0)
mount('Meadow',0,1,0)
mount('Cherry',32,1,30,.94)
mount('Pine',49,1,9,1.2)
mount('Bamboo',36,1,14)
for x,z in [(41,13),(49,23),(59,21),(63,2),(73,9),(79,-7)]:
    mount('Sedge',x,1,z)
    mount('Sedge',x+1.5,1,z+.5,1,.62)
bpy.ops.object.camera_add(location=(40,-29,12))
cam=bpy.context.object
cam.rotation_euler=(Vector((49,-17,1.5))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.lens=34
scene.camera=cam
scene.world=bpy.data.worlds.new("Review")
scene.world.color=(.5,.65,.82)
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
scene.render.filepath=str(Path(__file__).resolve().parents[2]/'docs/testing/screens/CapeTrail.png')
bpy.ops.render.render(write_still=True)
