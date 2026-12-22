# Makes the tileable roughness/normal maps used by the Story "Looks" material pass.
# Run with Blender's own Python (it has numpy):  python make_pbr.py <output folder>
import numpy as np, os, sys, zlib, struct
out=sys.argv[1]; N=1024
fx=np.fft.fftfreq(N)[:,None]*N; fy=np.fft.rfftfreq(N)[None,:]*N; R=np.sqrt(fx**2+fy**2)
def noise(seed,lo,hi,p=1.6):
    r=np.random.default_rng(seed); s=np.fft.rfft2(r.standard_normal((N,N)))
    w=np.where((R>=lo)&(R<=hi),1/np.maximum(R,1)**p,0)
    a=np.fft.irfft2(s*w,s=(N,N)); return (a-a.mean())/a.std()
def nrm(h,k):
    dx=(np.roll(h,-1,1)-np.roll(h,1,1))*k; dy=(np.roll(h,-1,0)-np.roll(h,1,0))*k
    n=np.dstack([-dx,dy,np.ones_like(h)]); n/=np.linalg.norm(n,axis=2,keepdims=True); return n*.5+.5
def scratches(seed,cnt,ln):
    r=np.random.default_rng(seed); a=np.zeros((N,N))
    for _ in range(cnt):
        x,y,t=r.random()*N,r.random()*N,r.random()*6.28; L=int(ln*(.4+r.random())); s=r.random()
        i=np.arange(L); t2=t+i*.0015*(r.random()-.5)
        X=(x+np.cumsum(np.cos(t2))).astype(int)%N; Y=(y+np.cumsum(np.sin(t2))).astype(int)%N
        a[Y,X]=np.maximum(a[Y,X],s*np.sin(np.pi*i/L))
    return a
def save(name,a):
    if a.ndim==2: a=np.dstack([a]*3)
    b=(np.clip(a,0,1)*255+.5).astype(np.uint8)
    raw=b''.join(b'\0'+b[y].tobytes() for y in range(N))
    ch=lambda t,d: struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d))
    open(os.path.join(out,name+'.png'),'wb').write(b'\x89PNG\r\n\x1a\n'+ch(b'IHDR',struct.pack('>IIBBBBB',N,N,8,2,0,0,0))+ch(b'IDAT',zlib.compress(raw,9))+ch(b'IEND',b''))
sm=lambda x:1/(1+np.exp(-x))
grime=sm((noise(1,2,40)-.3)*2.2); fine=noise(2,40,400,1); sc=scratches(3,500,160)
save("floor_rough",.20+.38*grime+.035*fine+.16*sc)
save("floor_normal",nrm(noise(4,2,14,1.2)*1.1+fine*.08-sc*.45,.32))
b=noise(5,30,300,1.1); lump=noise(6,3,20,1.4); damp=sm((noise(7,1,12)-.5)*3)
save("plaster_rough",.86-.38*damp+.05*b)
save("plaster_normal",nrm(b*.6+lump*2.5,.13))
s9=scratches(9,900,120)
save("worn_rough",.42+.22*sm(noise(8,2,30)*2)+.3*s9)
save("worn_normal",nrm(noise(10,60,350,.8)*.25-s9*.9,.5))
r=np.random.default_rng(11); s=np.fft.rfft2(r.standard_normal((N,N)))
w=np.exp(-(np.abs(fx)/150)**2)*np.exp(-((fy-230)/110)**2)
fur=np.fft.irfft2(s*w,s=(N,N)); fur/=fur.std()
save("fur_normal",nrm(fur*.55+noise(12,8,60,1.2)*1.3,.34)); save("fur_rough",.82+.1*np.clip(fur*.3,-1,1))
# tablecloth: soft folds and a fine weave
yy,xx=np.mgrid[0:N,0:N]; weave=np.sin(xx*2*np.pi*128/N)*np.sin(yy*2*np.pi*128/N)
save("cloth_normal",nrm(noise(20,2,18,1.5)*4+weave*.35,.28)); save("cloth_rough",.88+.05*weave)
# suspended ceiling: 2x2 panels, pinholes, sagging, water stains
g=N//2; u=np.minimum(xx%g,g-1-xx%g); v=np.minimum(yy%g,g-1-yy%g); e=np.minimum(u,v)
rail=(e<9).astype(float); lip=np.clip((e-9)/10,0,1)
r=np.random.default_rng(21); holes=np.zeros((N,N))
for _ in range(5200):
    x,y,k=r.integers(N),r.integers(N),r.integers(1,4); holes[np.ix_(np.arange(y,y+k)%N,np.arange(x,x+k)%N)]=1
stain=noise(22,1,9,1.5); ring=np.exp(-((stain-1.25)/.13)**2); inside=sm((stain-1.25)*6)
base=np.dstack([np.full((N,N),c) for c in (.60,.585,.55)])*(1+.05*noise(23,2,60)[...,None])
br=np.array([.36,.25,.13]); m=np.clip(.26*inside+.30*ring,0,1)[...,None]; col=base*(1-m)+br*m*1.1
col*=(1-.55*holes*(1-rail))[...,None]; col*=(.55+.45*lip)[...,None]
col=np.where(rail[...,None]>0,np.array([.42,.42,.41])*(1+.08*noise(24,3,80)[...,None]),col)
save("ceiling_color",col); save("ceiling_rough",.92-.45*rail+0*col[...,0])
sag=np.sin(np.pi*(xx%g)/g)*np.sin(np.pi*(yy%g)/g)
save("ceiling_normal",nrm(-holes*1.6*(1-rail)+rail*3-sag*10+noise(25,40,300,1)*.25,.35))
print(os.listdir(out))
