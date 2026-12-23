# Cuts a ChatGPT art sheet into single pictures with clean see-through edges. numpy only.
import sys,zlib,struct,os,numpy as np
def read(p):
    b=open(p,'rb').read(); i=8; d=b''
    while i<len(b):
        n,=struct.unpack('>I',b[i:i+4]); k=b[i+4:i+8]; c=b[i+8:i+8+n]; i+=12+n
        if k==b'IHDR': w,h,bd,ct,_,_,il=struct.unpack('>IIBBBBB',c)
        elif k==b'IDAT': d+=c
    assert bd==8 and il==0 and ct in(2,6); ch=3 if ct==2 else 4
    raw=np.frombuffer(zlib.decompress(d),np.uint8).reshape(h,1+w*ch); out=np.zeros((h,w*ch),np.uint8); prev=[0]*(w*ch)
    for y in range(h):
        f=raw[y,0]; l=raw[y,1:]
        if f==0: cur=l.copy()
        elif f==2: cur=(l+np.array(prev,np.uint8))
        elif f==1: cur=np.cumsum(l.reshape(w,ch).astype(np.uint64),0).astype(np.uint8).reshape(-1)
        else:
            a=l.tolist(); pr=[int(v) for v in prev]; c=[0]*(w*ch)
            for x in range(w*ch):
                L=c[x-ch] if x>=ch else 0; U=pr[x]
                if f==3: c[x]=(a[x]+((L+U)>>1))&255
                else:
                    C=pr[x-ch] if x>=ch else 0; q=L+U-C; pa,pb,pc=abs(q-L),abs(q-U),abs(q-C)
                    c[x]=(a[x]+(L if pa<=pb and pa<=pc else U if pb<=pc else C))&255
            cur=np.array(c,np.uint8)
        out[y]=cur; prev=cur
    return out.reshape(h,w,ch)[:,:,:3]
def write(p,a):
    h,w,c=a.shape; raw=b''.join(b'\0'+a[y].tobytes() for y in range(h))
    k=lambda t,d: struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d))
    open(p,'wb').write(b'\x89PNG\r\n\x1a\n'+k(b'IHDR',struct.pack('>IIBBBBB',w,h,8,6 if c==4 else 2,0,0,0))+k(b'IDAT',zlib.compress(raw,9))+k(b'IEND',b''))
def grow(m):
    r=m.copy(); r[1:]|=m[:-1]; r[:-1]|=m[1:]; r[:,1:]|=m[:,:-1]; r[:,:-1]|=m[:,1:]; return r
def cut(c,thr):
    c=c.astype(np.int32); bg=np.median(np.concatenate([c[:4].reshape(-1,3),c[-4:].reshape(-1,3)]),0)
    near=np.abs(c-bg).max(2)<thr; dark=c.max(2)<bg.max()+thr; can=near|(dark&(c.max(2)<bg.max()))
    m=np.zeros(can.shape,bool); m[0]=m[-1]=True; m[:,0]=m[:,-1]=True; m&=can
    while True:
        n=grow(m)&can
        if (n==m).all(): break
        m=n
    keep=~m
    # biggest blob only
    seen=np.zeros_like(keep); best=None; rest=keep.copy()
    while rest.any():
        y,x=np.argwhere(rest)[0]; b=np.zeros_like(keep); b[y,x]=True
        while True:
            n=grow(b)&keep
            if (n==b).all(): break
            b=n
        rest&=~b
        if best is None or b.sum()>best.sum(): best=b
        if best.sum()>keep.sum()*.6: break
    keep=best; inner=~grow(~keep)
    p=np.pad(inner.astype(float),1); al=sum(p[1+i:p.shape[0]-1+i,1+j:p.shape[1]-1+j] for i in(-1,0,1) for j in(-1,0,1))/9
    al=np.where(keep,np.maximum(al,inner*1.0*al),0)
    ys,xs=np.where(al>0); y0,y1,x0,x1=max(ys.min()-2,0),ys.max()+3,max(xs.min()-2,0),xs.max()+3
    o=np.dstack([c,(al*255).round()]).astype(np.uint8); return o[y0:y1,x0:x1]
S,O=sys.argv[1:3]; os.makedirs(O,exist_ok=True)
jobs=[('sheetA.png',[0,418,836,1254],[0,419,814,1254],['21-drawing-it-sleeps-here','22-drawing-it-wants-to-be-me','23-clue-reel-to-reel','24-clue-granola-wrapper','25-clue-fredbear-plush','26-clue-red-cap-dusty','27-paper-show-bill','28-photo-family','29-sign-fredbears-diner']),
('sheetB.png',[0,418,836,1254],[0,418,835,1254],['30-paper-payroll','31-news-five-children','32-news-no-such-room','33-news-sycamore-road','34-paper-memo','35-paper-understudy-crayon','36-paper-fright-cancelled','37-paper-seal-the-room','38-sign-out-of-order'])]
tiles=[]
for f,X,Y,N in jobs:
    im=read(S+'/'+f)
    for i,n in enumerate(N):
        r,k=divmod(i,3); c=im[Y[r]+3:Y[r+1]-3,X[k]+3:X[k+1]-3]
        o=cut(c,int(sys.argv[3])); write(O+'/'+n+'.png',o); print(n,o.shape[1],o.shape[0],round(o.shape[1]/o.shape[0],3))
        t=np.full((420,420,3),(255,0,255),float); h,w=o.shape[:2]; a=o[:,:,3:]/255; t[:h,:w]=t[:h,:w]*(1-a)+o[:,:,:3]*a; tiles.append(t.astype(np.uint8))
write(S+'/check.png',np.vstack([np.hstack(tiles[r*6:r*6+6]) for r in range(3)]))
