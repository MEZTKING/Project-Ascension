"""Review the exported mesh alone. Run in Blender after opening Verdant.blend."""
import bpy
from mathutils import Vector
from pathlib import Path

scene=bpy.context.scene
for obj in scene.objects:
    obj.hide_render=obj.name!='TideSteps'
steps=bpy.data.objects['TideSteps']
steps.location=(0,0,0)
bpy.ops.object.camera_add(location=(22,-15,8))
camera=bpy.context.object
camera.rotation_euler=(Vector((7.8,0,-3))-camera.location).to_track_quat('-Z','Y').to_euler()
camera.data.type='ORTHO'
camera.data.ortho_scale=23
scene.camera=camera
scene.world=bpy.data.worlds.new("Preview")
scene.world.color=(.33,.42,.55)
bpy.ops.object.light_add(type='SUN',location=(0,0,10))
sun=bpy.context.object
sun.rotation_euler=(.35,.72,.3)
sun.data.energy=3.7
scene.render.engine='CYCLES'
scene.cycles.samples=6
scene.render.resolution_x=960
scene.render.resolution_y=720
scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
scene.render.filepath=str(Path(__file__).resolve().parents[2]/'docs/testing/screens/TideSteps.png')
bpy.ops.render.render(write_still=True)
