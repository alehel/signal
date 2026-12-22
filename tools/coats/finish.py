"""Sews on the details and writes the coats to a .glb. Usage: finish.py <folder with the hung coats> <out.glb>"""
import bpy, sys, math, numpy as np
src, out = sys.argv[1:3]
bpy.ops.wm.read_factory_settings(use_empty=True)
B = lambda a: (a[0], -a[2], a[1])
mats = {}
def mat(n):
    if n not in mats: mats[n] = bpy.data.materials.new(n)
    return mats[n]
class Build:
    def __init__(s): s.v=[]; s.f=[]; s.m=[]
    def add(s, v, f, m):
        o=len(s.v); s.v+= [tuple(a) for a in v]; s.f+=[tuple(o+i for i in q) for q in f]; s.m+=[m]*len(f)
def tube(b, path, r, m, k=6):
    path=np.array(path); v=[]; f=[]
    for i,p in enumerate(path):
        t=path[min(i+1,len(path)-1)]-path[max(i-1,0)]; t/=np.linalg.norm(t)+1e-9
        a=np.cross(t,[0,0,1.] if abs(t[2])<.9 else [1.,0,0]); a/=np.linalg.norm(a); c=np.cross(t,a)
        v+=[p+r*(a*math.cos(q)+c*math.sin(q)) for q in np.linspace(0,2*math.pi,k,endpoint=False)]
    for i in range(len(path)-1): f+=[(i*k+j,i*k+(j+1)%k,(i+1)*k+(j+1)%k,(i+1)*k+j) for j in range(k)]
    f+=[tuple(range(k))[::-1],tuple(range((len(path)-1)*k,len(path)*k))]; b.add(v,f,m)
def smooth(p,n=8):
    p=np.array(p,float); q=[]
    for i in range(len(p)-1):
        a,b_,c,d=p[max(i-1,0)],p[i],p[i+1],p[min(i+2,len(p)-1)]
        for t in np.arange(n)/n: q.append(.5*(2*b_+(c-a)*t+(2*a-5*b_+4*c-d)*t*t+(3*b_-a-3*c+d)*t**3))
    return q+[p[-1]]
class Coat:
    def __init__(s,name):
        d=np.load(f'{src}/{name}.npz'); s.V=d['V'].copy(); s.UV=d['UV']; s.P=d['PART']; s.F=[[i for i in f if i>=0] for f in d['F']]
        n=len(s.V); nb=[set() for _ in range(n)]; cnt={}
        for f in s.F:
            for a,b in zip(f,f[1:]+f[:1]): nb[a].add(b); nb[b].add(a); cnt[frozenset((a,b))]=cnt.get(frozenset((a,b)),0)+1
        s.rim=[(a,b) for f in s.F for a,b in zip(f,f[1:]+f[:1]) if cnt[frozenset((a,b))]==1]
        rn={}
        for a,b in s.rim: rn.setdefault(a,[]).append(b); rn.setdefault(b,[]).append(a)
        # Irons out the teeth of the seams, and not the folds.
        for w in (.55,-.42,.55,-.42,.5,-.3):
            s.V=s.V+w*np.array([np.mean(s.V[rn.get(i) or list(nb[i])],0)-s.V[i] for i in range(n)])
        s.V[:,2]=np.where(s.V[:,2]<.03,.008+.022/(1+np.exp(-(s.V[:,2]-.012)/.012)),s.V[:,2])
        s.normals()
    def normals(s):
        N=np.zeros_like(s.V)
        for f in s.F:
            q=s.V[f]; nn=np.cross(q[1]-q[0],q[2]-q[0]) if len(f)==3 else np.cross(q[2]-q[0],q[3]-q[1]); N[f]+=nn
        s.N=N/(np.linalg.norm(N,axis=1)[:,None]+1e-12)
    def at(s,part,u,v):
        """The place on the cloth of a point on the pattern, and which way is out."""
        if not hasattr(s,'tri'): s.tri={}
        if part not in s.tri:
            uv={}; fs=[]
            for f in s.F:
                ps=[s.P[i] for i in f]
                # A seam's points were saved with the back.
                if len(f)==3 and (part in ps or (part==0 and max(ps)==0)): fs.append(f)
            s.tri[part]=(np.array(fs),s.UV[np.array(fs)])
        F,T=s.tri[part]; a,b,c=T[:,0],T[:,1],T[:,2]; q=np.array([u,v])
        d=(b[:,1]-c[:,1])*(a[:,0]-c[:,0])+(c[:,0]-b[:,0])*(a[:,1]-c[:,1]); d=np.where(abs(d)<1e-12,1e-12,d)
        w0=((b[:,1]-c[:,1])*(q[0]-c[:,0])+(c[:,0]-b[:,0])*(q[1]-c[:,1]))/d; w1=((c[:,1]-a[:,1])*(q[0]-c[:,0])+(a[:,0]-c[:,0])*(q[1]-c[:,1]))/d
        w=np.stack([w0,w1,1-w0-w1],1); k=np.argmax(w.min(1)); W=np.clip(w[k],0,1); W/=W.sum()
        nn=W@s.N[F[k]]; return W@s.V[F[k]], nn/np.linalg.norm(nn)
def patch(b,c,part,u0,u1,v0,v1,th,m,nu=8,nv=6):
    """Something flat sewn on, with its edges turned in."""
    us=[u0]+list(np.linspace(u0+.001,u1-.001,nu))+[u1]; vs=[v0]+list(np.linspace(v0-.001,v1+.001,nv))+[v1]; v=[]; f=[]
    for j,y in enumerate(vs):
        for i,x in enumerate(us):
            p,n=c.at(part,x,y); v.append(p+n*(-.002 if i in(0,len(us)-1) or j in(0,len(vs)-1) else th))
    w=len(us)
    for j in range(len(vs)-1):
        for i in range(w-1): f.append((j*w+i,(j+1)*w+i,(j+1)*w+i+1,j*w+i+1))
    b.add(v,f,m)
def button(b,c,part,u,v,r,m,lift=.002):
    p,n=c.at(part,u,v); a=np.cross(n,[0,1.,0]); a/=np.linalg.norm(a); t=np.cross(a,n); vv=[];f=[];k=16
    prof=[(1,0),(1,.0025),(.84,.0042),(.62,.0032),(.0,.003)]
    for q,z in prof: vv+=[p+n*(lift+z)+r*q*(a*math.cos(x)+t*math.sin(x)) for x in np.linspace(0,2*math.pi,k,endpoint=False)]
    for i in range(len(prof)-1): f+=[(i*k+j,(i+1)*k+j,(i+1)*k+(j+1)%k,i*k+(j+1)%k) for j in range(k)]
    # outward?
    q=[np.array(vv[i]) for i in f[2*k+0]]; 
    if np.dot(np.cross(q[1]-q[0],q[2]-q[0]),n)<0: f=[x[::-1] for x in f]
    b.add(vv,f,m)
def seam(b,c,part,pts,m,r=.0014,lift=.0003,n=26):
    pts=np.array(pts); t=np.linspace(0,len(pts)-1,n); q=[(np.interp(x,range(len(pts)),pts[:,0]),np.interp(x,range(len(pts)),pts[:,1])) for x in t]
    tube(b,[(lambda pn:pn[0]+pn[1]*lift)(c.at(part,*x)) for x in q],r,m,5)
def cloth(b,c,thick,quilt=0.,trim=None,L=0.):
    n=len(c.V); V=c.V; F=c.F; UV=c.UV
    if quilt:
        # Finer, so that there is enough of it to be padded.
        e={}; F2=[]; V=list(V); UV=list(UV); N=list(c.N); P=list(c.P)
        def half(a,b_):
            k=frozenset((a,b_))
            if k not in e:
                e[k]=len(V); m_=(V[a]+V[b_])/2+.125*(np.dot(V[a]-V[b_],N[a])*N[a]+np.dot(V[b_]-V[a],N[b_])*N[b_])
                V.append(m_); UV.append((UV[a]+UV[b_])/2); nn=N[a]+N[b_]; N.append(nn/np.linalg.norm(nn)); P.append(max(P[a],P[b_]))
            return e[k]
        for f in F:
            if len(f)==3:
                a,b_,d=f; x,y,z=half(a,b_),half(b_,d),half(d,a); F2+=[[a,x,z],[x,b_,y],[z,y,d],[x,y,z]]
            else:
                a,b_,d,g=f; x,y,z,w=half(a,b_),half(b_,d),half(d,g),half(g,a); o=len(V); V.append(np.mean([V[i] for i in f],0)); UV.append(np.mean([UV[i] for i in f],0)); nn=sum(N[i] for i in f); N.append(nn/np.linalg.norm(nn)); P.append(3)
                F2+=[[a,x,o,w],[x,b_,y,o],[o,y,d,z],[w,o,z,g]]
        V=np.array(V);UV=np.array(UV);N=np.array(N);F=F2
        S_=np.array([.232,-.045]); d_=np.array([math.cos(math.radians(63)),-math.sin(math.radians(63))]); U=np.array([.29,-.285])
        lift=np.zeros(len(V))
        for i,(u,v) in enumerate(UV):
            if P[i]==3: lift[i]=.004; continue
            a=np.array([abs(u),v]); al=np.dot(a-S_,d_); sl=(a[0]>.232+(-.045-a[1])*.25) and a[1]>-.75
            w=(al/quilt) if sl else (-v/quilt); lift[i]=.013*math.sqrt(abs(math.sin(w*math.pi)))*(min(1,max(0,(abs(u)-.012)/.03)) if P[i] in (1,2) else 1)
        outer=V+N*lift[:,None]
        def m(f):
            a=np.mean(UV[f],0)
            if all(P[i]==3 for i in f): return 'trim'
            x=np.array([abs(a[0]),a[1]]); al=np.dot(x-S_,d_); sl=(x[0]>.300) 
            if abs(a[0])<.0135 and max(P[i] for i in f) in (1,2) and min(P[i] for i in f)>0: return 'trim'
            return 'trim' if (sl and al>.62-.045) or (not sl and a[1]<-L+.035) else 'cloth'
        b.add(outer,F,'cloth'); b.m[-len(F):]=[m(f) for f in F]
        cnt={}
        for f in F:
            for x,y in zip(f,f[1:]+f[:1]): cnt[frozenset((x,y))]=cnt.get(frozenset((x,y)),0)+1
        rim=[(x,y) for f in F for x,y in zip(f,f[1:]+f[:1]) if cnt[frozenset((x,y))]==1]; inner=V-N*thick
        b.add(np.concatenate([outer,inner]),[(y,x,x+len(V),y+len(V)) for x,y in rim],'trim')
    else:
        b.add(V,F,'cloth')
        b.add(np.concatenate([V,V-c.N*thick]),[(y,x,x+n,y+n) for x,y in c.rim],'cloth')
    # The inside: lining, but a collar is the same cloth on both sides.
    inn=c.V-c.N*thick
    b.add(inn,[f[::-1] for f in c.F],'lining'); b.m[-len(c.F):]=['cloth' if all(c.P[i]==3 for i in f) or (3 in c.P[f]) else 'lining' for f in c.F]
def save(name,b,keep=1.):
    me=bpy.data.meshes.new(name); me.from_pydata([B(a) for a in b.v],[],b.f)
    names=sorted(set(b.m)); [me.materials.append(mat(n)) for n in names]
    for p,m in zip(me.polygons,b.m): p.material_index=names.index(m); p.use_smooth=True
    me.validate(); ob=bpy.data.objects.new(name,me); bpy.context.scene.collection.objects.link(ob)
    if keep<1: d=ob.modifiers.new('fewer','DECIMATE'); d.ratio=keep
    print(name,int(sum(len(f)-2 for f in b.f)*keep),'triangles',names)
arm=lambda s,c: [(s*.228,-.044),(s*.226,-.12),(s*.236,-.20),(s*(c-.004),-.283)]
# --- the wool coat
c=Coat('wool'); b=Build(); cloth(b,c,.004)
for y in (-.17,-.30,-.43,-.56,-.69): button(b,c,2,.0,y,.0125,'button')
for part,s in ((1,1),(2,-1)):
    patch(b,c,part,*sorted((s*.105,s*.245)),-.545,-.605,.005,'cloth',10,5); seam(b,c,part,arm(s,.285),'thread')
    seam(b,c,part,[(s*.085-.0,-.10),(s*.115,-.25),(s*.13,-.54)],'thread')
seam(b,c,2,[(-.022,-.13),(-.022,-.93)],'thread',.0011,n=60)
xs=np.linspace(-.172,.172,41)
Y=lambda x:-.034-.306*(math.sqrt(x*x+.0016)-.085); Z=lambda x:.085+.62*(1-math.cos(x/.62))
k=12; v=[];f=[]
for i,x in enumerate(xs):
    e=abs(x)/.172; ry=.009; rz=.007+.006*e*e; q=.35 if i in(0,40) else 1
    v+=[(x,Y(x)-.004*e+ry*q*math.sin(a),Z(x)+rz*q*math.cos(a)) for a in np.linspace(0,2*math.pi,k,endpoint=False)]
for i in range(40): f+=[(i*k+j,(i+1)*k+j,(i+1)*k+(j+1)%k,i*k+(j+1)%k)[::-1] for j in range(k)]
f+=[tuple(range(k)),tuple(range(40*k,41*k))[::-1]]; b.add(v,f,'wood')
tube(b,smooth([(0,-.020,.085),(0,.012,.083),(.004,.022,.076),(.020,.036,.066),(.017,.054,.062),(0,.061,.061),(-.017,.054,.061),(-.020,.040,.062)],6),.0021,'steel',8)
save('wool',b,.7)
# --- the quilted jacket
c=Coat('quilt'); b=Build(); cloth(b,c,.005,.085,True,.70)
nb=np.argmin(np.linalg.norm(c.UV-[0,-.022],axis=1)); q=c.V[nb]
loop=lambda q:smooth([q+[-.018,-.006,-.006],q+[-.012,.006,-.022],[0,1.7275-ORG,.060],q+[.012,.006,-.022],q+[.018,-.006,-.006]],6)
ORG=1.725; tube(b,loop(q),.0022,'lining',6); print('neck',q)
save('quilt',b,.45)
# --- the pea coat
c=Coat('pea'); b=Build(); cloth(b,c,.004)
for y in (-.27,-.40,-.53):
    for u in (.002,-.125): button(b,c,2,u,y,.0135,'button')
for part,s in ((1,1),(2,-1)):
    seam(b,c,part,arm(s,.28),'thread'); patch(b,c,part,*sorted((s*.185,s*.207)),-.46,-.61,.004,'cloth',3,12)
seam(b,c,0,arm(1,.28),'thread'); seam(b,c,0,arm(-1,.28),'thread')
nb=np.argmin(np.linalg.norm(c.UV-[0,-.022],axis=1)); q=c.V[nb]; tube(b,loop(q),.0022,'lining',6); print('neck',q)
save('pea',b,.7)
bpy.ops.export_scene.gltf(filepath=out,export_format='GLB',export_yup=True,export_texcoords=False,export_animations=False,export_apply=True,export_materials='EXPORT')
