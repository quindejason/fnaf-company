import json,struct,sys
import numpy as np
def load(f):
    b=open(f,'rb').read(); jl=struct.unpack('<I',b[12:16])[0]
    g=json.loads(b[20:20+jl]); off=20+jl; bl=struct.unpack('<I',b[off:off+4])[0]; bin_=b[off+8:off+8+bl]
    return g,bin_
CT={5126:('f',4),5125:('I',4),5123:('H',2),5121:('B',1)}
NC={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}
def acc(g,bin_,i):
    a=g['accessors'][i]; bv=g['bufferViews'][a['bufferView']]
    t,sz=CT[a['componentType']]; n=NC[a['type']]
    st=bv.get('byteStride',sz*n); o=bv.get('byteOffset',0)+a.get('byteOffset',0)
    dt=np.dtype(t)
    arr=np.ndarray((a['count'],n),dtype=dt,buffer=bin_,offset=o,strides=(st,sz))
    return np.array(arr)
if __name__=='__main__':
    g,b=load(sys.argv[1])
    for mi,me in enumerate(g['meshes']):
        for pi,pr in enumerate(me['primitives']):
            P=acc(g,b,pr['attributes']['POSITION'])
            node=[n for n in g['nodes'] if n.get('mesh')==mi]
            print(mi,me.get('name'),pi,'mat',g['materials'][pr['material']]['name'] if 'material' in pr else None,'verts',len(P),'attrs',list(pr['attributes']),'bbmin',P.min(0).round(3),'bbmax',P.max(0).round(3),'node',[ (n.get('name'),n.get('translation'),n.get('rotation'),n.get('scale')) for n in node])
