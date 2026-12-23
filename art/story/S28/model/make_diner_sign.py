# Blender headless: turns 29-sign-fredbears-diner.png into a real sign: a picture face plus a thick metal body with a bevelled edge.
# blender -b --factory-startup --python make_diner_sign.py -- <folder of the png> <out folder>
import bpy,sys,numpy as np
src,out=sys.argv[sys.argv.index('--')+1:][:2]
im=bpy.data.images.load(src+'/29-sign-fredbears-diner.png'); w,h=im.size
px=np.array(im.pixels[:]).reshape(h,w,4); al=px[:,:,3]>.95
cols=[x for x in range(w) if al[:,x].sum()>h*.3]; x0,x1=cols[0]+2,cols[-1]-2
N=44; xs=np.linspace(x0,x1,N)
top=[];bot=[]
for x in xs:
    ys=np.where(al[:,int(x)])[0]; bot.append(ys.min()+2); top.append(ys.max()-2)
def smooth(v): v=np.array(v,float); s=v.copy(); s[1:-1]=(v[:-2]+2*v[1:-1]+v[2:])/4; return s
top,bot=smooth(top),smooth(bot)
pts=[(x,y) for x,y in zip(xs,bot)]+[(x,y) for x,y in zip(xs[::-1],top[::-1])]
# opaque copy of the picture: see-through pixels take the rust colour, so no edge ever shines
rust=np.array([.27,.15,.09]); a=px[:,:,3:]; o=np.ones((h,w,4)); o[:,:,:3]=px[:,:,:3]*a+rust*(1-a)
t=bpy.data.images.new('tex',w,h); t.pixels=o.ravel().tolist(); t.filepath_raw=out+'/diner-sign-face.png'; t.file_format='PNG'; t.save()
sc=2.0/h; P=[((x-w/2)*sc,y*sc) for x,y in pts]; D=.05
def ob(name,verts,faces,uv=None):
    m=bpy.data.meshes.new(name); m.from_pydata(verts,[],faces); 
    if uv:
        l=m.uv_layers.new(); 
        for lp in m.loops: l.data[lp.index].uv=uv[lp.vertex_index]
    m.update(); b=bpy.data.objects.new(name,m); bpy.context.collection.objects.link(b); return b
n=len(P); bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete()
quads=[(i,i+1,n-2-i,n-1-i) for i in range(n//2-1)]
ob('SignFace',[(x,-D-.004,z) for x,z in P],quads,[(x/w,y/h) for x,y in pts])   # faces -Y
c=(0,1.0)
sh=lambda k:[(c[0]+(x-c[0])*k,c[1]+(z-c[1])*k) for x,z in P]
rings=[(1.0,-D),(1.006,-D*.6),(1.006,D*.6),(.97,D)]
v=[];f=[]
for k,y in rings: v+=[(x,y,z) for x,z in sh(k)]
for r in range(3):
    for i in range(n): j=(i+1)%n; f.append((r*n+i,r*n+j,(r+1)*n+j,(r+1)*n+i))
f+=[tuple(3*n+q for q in reversed(qd)) for qd in quads]
b=ob('SignBody',v,f)
for o_ in list(bpy.context.collection.objects):
    bpy.context.view_layer.objects.active=o_; bpy.ops.object.select_all(action='DESELECT'); o_.select_set(True)
    if o_.name=='SignBody': bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode='OBJECT')
    print(o_.name,o_.dimensions[:],len(o_.data.polygons),[round(q,2) for q in o_.data.polygons[-1].normal])
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.fbx(filepath=out+'/diner-sign.fbx',use_selection=True,axis_forward='-Z',axis_up='Y')
bpy.ops.wm.save_as_mainfile(filepath=out+'/diner-sign.blend')
