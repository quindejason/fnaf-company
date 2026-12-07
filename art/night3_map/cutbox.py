# Drop triangles of one mesh whose world-space centroid lies in a box; write a glb holding only that mesh.
# usage: cutbox.py in.glb meshname out.glb posX posY posZ sizeX sizeY sizeZ x0 x1 y0 y1 z0 z1
import json,struct,sys
import numpy as np
from glbinfo import load,acc
f,name,out=sys.argv[1:4]
pos=np.array(list(map(float,sys.argv[4:7]))); size=np.array(list(map(float,sys.argv[7:10])))
x0,x1,y0,y1,z0,z1=map(float,sys.argv[10:16])
g,b=load(f)
mi=[i for i,m in enumerate(g['meshes']) if m['name']==name][0]
pr=g['meshes'][mi]['primitives'][0]
P=acc(g,b,pr['attributes']['POSITION']); I=acc(g,b,pr['indices']).reshape(-1,3)
c=(P.min(0)+P.max(0))/2; ms=P.max(0)-P.min(0)
W=pos+(P-c)*(size/ms)
C=W[I].mean(1)
keep=~((C[:,0]>x0)&(C[:,0]<x1)&(C[:,1]>y0)&(C[:,1]<y1)&(C[:,2]>z0)&(C[:,2]<z1))
print('tris',len(I),'dropped',int((~keep).sum()))
NI=I[keep].astype(np.uint32).ravel()
# keep one vertex at each bbox extreme so the mesh bounds (and so Size scaling) stay identical
used=np.unique(NI)
ext=set(np.argmin(P,0).tolist()+np.argmax(P,0).tolist())
missing=[e for e in ext if e not in set(used.tolist())]
if missing:
    print('re-adding degenerate tris for bbox verts',missing)
    NI=np.concatenate([NI,np.array([[e,e,e] for e in missing],dtype=np.uint32).ravel()])
data=NI.tobytes(); pad=(4-len(b)%4)%4
nb=b+b'\0'*pad; off=len(nb); nb+=data
g['bufferViews'].append({'buffer':0,'byteOffset':off,'byteLength':len(data),'target':34963})
g['accessors'].append({'bufferView':len(g['bufferViews'])-1,'componentType':5125,'count':len(NI),'type':'SCALAR','max':[int(NI.max())],'min':[int(NI.min())]})
pr['indices']=len(g['accessors'])-1
g['buffers'][0]['byteLength']=len(nb)
# only this mesh's node in the scene
node=[i for i,n in enumerate(g['nodes']) if n.get('mesh')==mi][0]
g['scenes'][g.get('scene',0)]['nodes']=[node]
js=json.dumps(g,separators=(',',':')).encode(); js+=b' '*((4-len(js)%4)%4)
nb+=b'\0'*((4-len(nb)%4)%4)
body=struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(nb),0x004E4942)+nb
open(out,'wb').write(struct.pack('<III',0x46546C67,2,12+len(body))+body)
