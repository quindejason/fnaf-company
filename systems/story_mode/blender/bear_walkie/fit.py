"""blender -b --python fit.py -- <this folder> <picture.png>   how much of the notebook picture's outline the shape covers (antenna not counted); overlay saved to the temp folder"""
import bpy, sys, numpy as np, math, os
sys.path.insert(0, sys.argv[sys.argv.index("--")+1]); W=os.path.dirname(os.path.abspath(__file__))
import walkie_sdf as S
im=bpy.data.images.load(os.path.abspath(sys.argv[-1])); im.scale(256,285)
px=np.empty(256*285*4,np.float32); im.pixels.foreach_get(px); ref=px.reshape(285,256,4)[...,:3]
lum=ref.max(-1); mask=lum>.17
mask[:, 236:]=False
# clean: fill the dark bits inside by flood from the border
bg=np.zeros_like(mask); bg[0]=bg[-1]=True; bg[:,0]=bg[:,-1]=True; bg&=~mask
for _ in range(700):
    n=bg.copy(); n[1:]|=bg[:-1]; n[:-1]|=bg[1:]; n[:,1:]|=bg[:,:-1]; n[:,:-1]|=bg[:,1:]; n&=~mask
    if (n==bg).all(): break
    bg=n
ref_m=~bg
import itertools
def sil(yaw,pit,roll,cx,cz,size=14.25):
    y,p,r=map(math.radians,(yaw,pit,roll))
    R=np.array([math.cos(y),math.sin(y),0]); d=np.array([math.sin(y)*math.cos(p),-math.cos(y)*math.cos(p),math.sin(p)]); U=np.cross(d,R)*1.0
    if U[2]<0: U=-U
    R2=R*math.cos(r)+U*math.sin(r); U2=-R*math.sin(r)+U*math.cos(r)
    u=(np.arange(256)+.5)/256-.5; v=(np.arange(285)+.5)/285-.5
    u=u*size*256/285; v=v*size
    P=(R*cx+np.array([0,0,cz]))[None,None]+u[None,:,None]*R2+v[:,None,None]*U2+d*6
    P=P.reshape(-1,3).astype(np.float32); m=np.full(len(P),9.,np.float32); t=np.zeros(len(P),np.float32); act=np.arange(len(P))
    for _ in range(40):
        q=P[act]-d.astype(np.float32)*t[act,None]
        dd=S.scene(*q.T); m[act]=np.minimum(m[act],dd); t[act]+=np.maximum(dd*.8,.03); act=act[(dd>0.01)&(t[act]<12)]
        if len(act)==0: break
    return (m<=0.03).reshape(285,256)
body=np.ones((285,256),bool)
# leave the antenna and knob out: everything above the head line in picture space
yy,xx=np.mgrid[0:285,0:256]; top=285-yy
best=None
for yaw,roll in itertools.product((14,18,22),(8,10)):
    s=sil(yaw,2,roll,.23,5.83)
    A=ref_m.copy(); 
    ignore=(top<72)&(xx>112)&(xx<168)
    A=A&~ignore; B_=s&~ignore
    # best shift
    r=[]
    for dx in range(-6,7,2):
        for dy in range(-6,7,2):
            Bs=np.roll(np.roll(B_,dx,1),dy,0); r.append(((A&Bs).sum()/(A|Bs).sum(),dx,dy))
    r=max(r); print(yaw,roll,"IoU %.4f shift %s"%(r[0],r[1:]))
    if best is None or r[0]>best[0]: best=(r[0],yaw,roll,A,np.roll(np.roll(B_,r[1],1),r[2],0))
_,yaw,roll,A,Bb=best
o=np.zeros((285,256,4),np.float32); o[...,3]=1; o[...,:3]=ref*.6; o[A&~Bb]=(1,0,0,1); o[Bb&~A]=(.1,.4,1,1)
o=np.repeat(np.repeat(o,3,0),3,1)
i=bpy.data.images.new("o",768,855); i.pixels.foreach_set(o.ravel()); i.filepath_raw=os.path.join(bpy.app.tempdir,"..","walkie_fit.png"); i.file_format="PNG"; i.save()
