# NEBULA OMEGA — test technique de sculpture procédurale, NON validé artistiquement
import bpy, math, random, os, json
from mathutils import Vector
random.seed(27011)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)
scene=bpy.context.scene
scene.render.engine='BLENDER_EEVEE_NEXT' if bpy.app.version >= (4,2,0) else 'BLENDER_EEVEE'
scene.render.resolution_x=960
scene.render.resolution_y=720
scene.render.resolution_percentage=100
rings=23
segments=96
vertices=[]
faces=[]
for j in range(rings):
    t=j/(rings-1)
    z=8.5-22.0*t
    radius=(1.0-0.68*t**1.4)*(18.0+1.2*math.sin(7*t))
    for i in range(segments):
        a=2*math.pi*i/segments
        variation=1+0.085*math.sin(7*a+2*t)+0.045*math.sin(19*a-8*t)+0.025*math.cos(43*a+13*t)
        r=radius*variation
        vertices.append((r*math.cos(a),0.72*r*math.sin(a),z+0.55*math.sin(9*a+5*t)))
for j in range(rings-1):
    for i in range(segments):
        n=j*segments+i
        nn=j*segments+(i+1)%segments
        faces.append((n,nn,nn+segments,n+segments))
faces.append(tuple(reversed(tuple(range(segments)))))
faces.append(tuple((rings-1)*segments+i for i in range(segments)))
mesh=bpy.data.meshes.new('NEBULA_FALAISES_MAILLAGE_TEST')
mesh.from_pydata(vertices,[],faces)
mesh.update()
obj=bpy.data.objects.new('NEBULA_FALAISES_WIP_NON_VALIDE',mesh)
bpy.context.collection.objects.link(obj)
for polygon in mesh.polygons:polygon.use_smooth=True
rock=bpy.data.materials.new('Roche_mauve_provisoire')
rock.diffuse_color=(0.35,0.27,0.40,1)
rock.use_nodes=True
bs=rock.node_tree.nodes.get('Principled BSDF')
bs.inputs['Base Color'].default_value=(0.35,0.27,0.40,1)
bs.inputs['Roughness'].default_value=0.82
obj.data.materials.append(rock)
world=bpy.data.worlds.new('NEBULA_Test_World')
scene.world=world
world.use_nodes=True
world.node_tree.nodes['Background'].inputs['Color'].default_value=(0.20,0.16,0.28,1)
def look_at(o,p):o.rotation_euler=(Vector(p)-o.location).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.camera_add(location=(38,-54,31))
camera=bpy.context.object
look_at(camera,(0,0,-2))
camera.data.type='ORTHO'
camera.data.ortho_scale=52
scene.camera=camera
bpy.ops.object.light_add(type='AREA',location=(8,-18,35))
lamp=bpy.context.object
lamp.data.energy=2400
lamp.data.shape='DISK'
lamp.data.size=24
out=os.path.abspath(os.environ.get('NEBULA_OUTPUT','output'))
os.makedirs(out,exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out,'NEBULA_Falaises_v001_WIP.blend'))
bpy.ops.export_scene.gltf(filepath=os.path.join(out,'NEBULA_Falaises_v001_WIP.glb'),export_format='GLB')
scene.render.filepath=os.path.join(out,'NEBULA_Falaises_v001_PREVIEW.png')
bpy.ops.render.render(write_still=True)
report={'blender':bpy.app.version_string,'status':'TEST_TECHNIQUE_NON_VALIDE_ARTISTIQUEMENT','vertices':len(mesh.vertices),'faces':len(mesh.polygons),'reference':'references/nebula-central-island-multiangles.png','limitations':['silhouette non comparee','volumes et details non conformes par certification','import Godot non teste']}
with open(os.path.join(out,'rapport.json'),'w') as f:json.dump(report,f,indent=2)
print('NEBULA_OMEGA_TEST_SUCCESS',report)
