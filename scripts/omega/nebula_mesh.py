"""NEBULA phase 0: Blender-free watertight cliff mesh (technical prototype)."""
import json, math, hashlib
from pathlib import Path
import numpy as np
import trimesh
out=Path('omega-output');out.mkdir(exist_ok=True)
N,L=128,38;v=[];f=[]
for j in range(L):
 t=j/(L-1);z=6-25*t;base=18*(1-t)**0.58+0.25
 for i in range(N):
  a=2*math.pi*i/N
  r=base*(1+0.11*math.sin(7*a+5*t)+0.06*math.cos(17*a-11*t)+0.03*math.sin(39*a+16*t))
  v.append([r*math.cos(a),0.76*r*math.sin(a),z+0.36*math.sin(9*a+12*t)])
for j in range(L-1):
 for i in range(N):
  a=j*N+i;b=j*N+(i+1)%N;c=(j+1)*N+(i+1)%N;d=(j+1)*N+i
  f.extend([[a,b,c],[a,c,d]])
v.extend([[0,0,6],[0,0,-19]])
for i in range(N):
 f.append([L*N,(i+1)%N,i]);f.append([L*N+1,(L-1)*N+i,(L-1)*N+(i+1)%N])
mesh=trimesh.Trimesh(vertices=np.array(v),faces=np.array(f),process=True)
mesh.fix_normals()
mesh.visual.vertex_colors=np.tile(np.array([112,91,124,255],dtype=np.uint8),(len(mesh.vertices),1))
(out/'NEBULA_Falaises_PHASE0_WIP.glb').write_bytes(trimesh.Scene(mesh).export(file_type='glb'))
report={'status':'TECHNICAL_PROTOTYPE_NOT_ARTISTICALLY_VALIDATED','vertices':len(mesh.vertices),'triangles':len(mesh.faces),'watertight':bool(mesh.is_watertight),'godot_import_tested':False,'mobile_app_controlled':False,'reference':'references/nebula-central-island-multiangles.png','blender_used':False}
assert report['watertight'] and report['triangles']>9000
(out/'rapport.json').write_text(json.dumps(report,indent=2),encoding='utf8')
(out/'SHA256SUMS.txt').write_text(''.join(f'{hashlib.sha256(p.read_bytes()).hexdigest()}  {p.name}\n' for p in sorted(out.glob('*')) if p.name!='SHA256SUMS.txt'))
print(json.dumps(report,indent=2))
