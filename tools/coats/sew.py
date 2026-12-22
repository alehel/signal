"""Cuts a coat from a flat pattern, sews it and lets it hang, with Blender's cloth simulation.

    python3.13 -m venv v && v/bin/pip install bpy==5.3.1 numpy
    for c in wool quilt pea; do v/bin/python tools/coats/sew.py $c /tmp/coats/$c 115; done
    v/bin/python tools/coats/finish.py /tmp/coats models/coats.glb

Usage: sew.py wool|quilt|pea <where to write> [frames]. It also writes a picture of the result.
On the pattern x is to the side and y up, in metres, with the neck at 0.
"""
import bpy, sys, math, numpy as np
from mathutils import Vector
from mathutils.geometry import delaunay_2d_cdt
name, out = sys.argv[1], sys.argv[2]
frames = int(sys.argv[3]) if len(sys.argv) > 3 else 110
K = {
 'wool': dict(L=.98, chest=.285, hem=.32, sl=.62, cuff=.135, col=(.030,.075), hang='hanger', bend=.06, mass=.45, step=.0175, lap=.045, seed=1,shear=10),
 'quilt':dict(L=.70, chest=.29, hem=.285, sl=.62, cuff=.12, col=(.055,.0), hang='loop', bend=.35, mass=.30, step=.0165, lap=.0, seed=2,tilt=.0,R=.14,shear=4),
 'pea':  dict(L=.82, chest=.28, hem=.30, sl=.61, cuff=.135, col=(.032,.095), hang='loop', bend=.06, mass=.45, step=.0165, lap=.05, seed=3,tilt=-.05),
}[name]
rng = np.random.default_rng(K['seed']); h = K['step']
# --- the pattern: right half, x to the side, y up, neck at 0
N=np.array([.085,0.]); S_=np.array([.232,-.045])
d=np.array([math.cos(math.radians(K.get('ang',63))),-math.sin(math.radians(K.get('ang',63)))]); p_=np.array([d[1],-d[0]])
C1=S_+d*K['sl']; C2=C1+p_*K['cuff']; U=np.array([K['chest'],-.285]); H=np.array([K['hem'],-K['L']])
def line(a,b):
    n=max(1,round(np.linalg.norm(np.subtract(b,a))/h)); return [np.add(a,np.subtract(b,a)*i/n) for i in range(n)]
def curve(a,m,b):
    q=[np.array(a)*(1-t)**2+2*t*(1-t)*np.array(m)+np.array(b)*t*t for t in np.linspace(0,1,12)]
    r=[]; 
    for i in range(11): r+= [q[i]]
    L=np.cumsum([0]+[np.linalg.norm(q[i+1]-q[i]) for i in range(11)]); n=max(2,round(L[-1]/h)); q=np.array(q)
    return [np.array([np.interp(s,L,q[:,0]),np.interp(s,L,q[:,1])]) for s in np.linspace(0,L[-1],n+1)[:-1]]
arm=line(N,S_)+line(S_,C1); cuffl=line(C1,C2); under=line(C2,U+np.array([.022,-.030]))+curve(U+np.array([.022,-.030]),U+np.array([.004,-.012]),U+np.array([.002,-.05]))+line(U+np.array([.002,-.05]),H)
def half(front, mid):  # outline of half a panel; mid: where the middle line is
    hemc=np.array([mid,-K['L']]); top=np.array([mid,-.095 if front else -.022])
    nk = curve(top,(.085,-.085),N) if front else curve(top,(.05,-.020),N)
    return line(hemc,top), nk, arm, cuffl, under, line(H,hemc)
def fill(poly):
    poly=np.array(poly); lo,hi=poly.min(0),poly.max(0); pts=[]
    def inside(q):
        x,y=q; c=False; j=len(poly)-1
        for i in range(len(poly)):
            if (poly[i][1]>y)!=(poly[j][1]>y) and x<(poly[j][0]-poly[i][0])*(y-poly[i][1])/(poly[j][1]-poly[i][1])+poly[i][0]: c=not c
            j=i
        return c
    r=0; y=lo[1]
    while y<hi[1]:
        x=lo[0]+(h/2 if r%2 else 0)
        while x<hi[0]:
            q=np.array([x,y])+rng.normal(0,h*.05,2)
            if inside(q) and np.min(np.linalg.norm(poly-q,axis=1))>h*.6: pts.append(q)
            x+=h
        y+=h*.866; r+=1
    n=len(poly); allp=[Vector(q) for q in list(poly)+pts]
    v,e,f,*_=delaunay_2d_cdt(allp,[(i,(i+1)%n) for i in range(n)],[],1,1e-6)
    assert len(v)==len(allp),(len(v),len(allp)); return np.array([tuple(q) for q in v]), [tuple(t) for t in f]
V=[];UV=[];F=[];PART=[];weld={};key=lambda q,s:(round(q[0]*s,5),round(q[1],5))
seam_pts=np.array(arm+[C1]+[C2]+under+[H])
def dist(q): return np.min(np.linalg.norm(seam_pts-q,axis=1))
def add_panel(poly, side, front, zoff, seams, tag):
    v,f=fill(poly); idx=[]
    for i,q in enumerate(v):
        k=key(q,side)
        if i<len(poly) and any(np.allclose(q,s) for s in seams) and k in weld: idx.append(weld[k]); continue
        z=min(dist(q),.09)/.09; z=.055*math.sqrt(z)*(1 if front else -1)+zoff*min(1,dist(q)/.05)
        V.append((q[0]*side,q[1],z)); UV.append((q[0]*side,q[1])); PART.append(tag); idx.append(len(V)-1)
        if i<len(poly) and any(np.allclose(q,s) for s in seams): weld[k]=idx[-1]
    for t in f:
        t=[idx[a] for a in t]; a,b,c=[np.array(V[x]) for x in t]; nz=np.cross(b-a,c-a)[2]
        F.append(tuple(t if (nz>0)==front else t[::-1]))
    return idx
cu=np.array([C1,C2]); seams=[q for q in arm]+[C1,C2]+under+[H]
segs=half(False,0.); 
# whole back: right half and its mirror
R=segs[1]+segs[2]+segs[3]+segs[4]+[H]; hem=line(H,np.array([-H[0],H[1]]))[1:]
left=[np.array([-q[0],q[1]]) for q in R[1:]][::-1]
back=[R[0]]+R[1:]+hem+left
v,f=fill(back); idx=[]
for i,q in enumerate(v):
    s=1 if q[0]>=0 else -1; a=np.array([abs(q[0]),q[1]]); dd=dist(a)
    z=-.055*math.sqrt(min(dd,.09)/.09); V.append((q[0],q[1],z)); UV.append((q[0],q[1])); PART.append(0); idx.append(len(V)-1)
    if i<len(back) and any(np.allclose(a,t) for t in seams): weld[key(a,s)]=idx[-1]
for t in f:
    a,b,c=[np.array(V[x]) for x in t]; F.append(tuple(t if np.cross(b-a,c-a)[2]<0 else t[::-1]))
fr={}
for side,z in ((1,0.0),(-1,.012 if K['lap'] else 0.0)):
    sg=half(True,-K['lap']/2 if K['lap'] else .004)
    poly=sg[0]+sg[1]+sg[2]+sg[3]+sg[4]+sg[5]
    ix=add_panel(poly,side,True,z,seams,1 if side>0 else 2); fr[side]=(ix,sg)
# --- the collar, round the neck
bn=[idx[i] for i in range(len(segs[1]))]                 # back neck, middle to right
bl=[idx[(-i)%len(back)] for i in range(len(segs[1]))]    # middle to left
def fn(side): ix,sg=fr[side]; a=len(sg[0]); return [ix[a+i] for i in range(len(sg[1]))]
nr,nl=weld[key(N,1)],weld[key(N,-1)]
skip=max(0,round(.03/h)) if K['lap'] else 0
chain=fn(1)[skip:]+[nr]+bn[::-1]+bl[1:]+[nl]+fn(-1)[::-1][:len(fn(-1))-skip]
st,fa=K['col']; rows=[]; ns=max(1,round(st/h)); nf=round(fa/h)
off=[(0.002*k,st*k/ns) for k in range(1,ns+1)]+[(.010+.012*k/max(nf,1),st-fa*(k)/max(nf,1)) for k in range(1,nf+1)]
prev=chain; total=len(chain)
for (o,u) in off:
    row=[]
    for j,ci in enumerate(chain):
        P=np.array(V[ci]); t=np.array([P[0]*1.0,0,P[2]*1.6]); t/=np.linalg.norm(t)+1e-9
        # follow the slope of the shoulders on the way down
        Q=P+t*(o+max(0,st-u)*.55*(1 if u<st and o>.009 else 0))+np.array([0,u,0]); V.append(tuple(Q)); UV.append((j*h+2.,u if o<.009 else 2*st-u)); PART.append(3); row.append(len(V)-1)
    for j in range(total-1): F.append((prev[j],row[j],row[j+1],prev[j+1]))
    prev=row
V=np.array(V); print(name,len(V),'verts',len(F),'faces')
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene
# Blender is z up: x, -z, y
B=lambda a:(a[0],-a[2],a[1])
hook=np.array([0,0,.075 if K['hang']=='loop' else .085])
P0=V.copy(); 
def wrap(a,R):
    a=a.copy(); th=a[:,0]/R; rr=R-a[:,2]; a[:,0]=rr*np.sin(th); a[:,2]=R-rr*np.cos(th); return a
W=wrap(V,.62 if K['hang']=='hanger' else K.get('R',.15)); P0=W.copy()
if K['hang']=='loop':
    a=K.get('tilt',.12); x,y=P0[:,0].copy(),P0[:,1].copy(); P0[:,0]=x*math.cos(a)-y*math.sin(a); P0[:,1]=x*math.sin(a)+y*math.cos(a)
P0[:,2]+=hook[2]+(.0 if K['hang']=='hanger' else .010)
me=bpy.data.meshes.new('coat')
sewn=[]
if K['hang']=='hanger':
    for y in (-.20,-.33,-.46,-.59):
        a=[min((i for i in range(len(V)) if PART[i]==t),key=lambda i:(UV[i][0])**2+(UV[i][1]-y)**2) for t in (1,2)]; sewn.append(tuple(a))
me.from_pydata([B(a) for a in P0],sewn,F); me.validate(); ob=bpy.data.objects.new('coat',me); sc.collection.objects.link(ob)
def collide(o,th=.004,fr_=20):
    m=o.modifiers.new('c','COLLISION'); o.collision.thickness_outer=th; o.collision.cloth_friction=fr_; o.collision.damping=.5
w=bpy.data.meshes.new('wall'); w.from_pydata([(-1,0,-1.6),(1,0,-1.6),(1,0,.5),(-1,0,.5),(-1,.2,-1.6),(1,.2,-1.6),(1,.2,.5),(-1,.2,.5)],[],[(0,1,2,3),(4,7,6,5),(0,4,5,1),(3,2,6,7),(0,3,7,4),(1,5,6,2)]); wo=bpy.data.objects.new('wall',w); sc.collection.objects.link(wo); collide(wo,.004,1)
if K['hang']=='hanger':
    hv=[];hf=[];n=33;m=10
    for i in range(n):
        s=2*i/(n-1)-1; x=.205*s; y=-.024-.306*(math.sqrt(x*x+.0016)-.085); r=.007; dep=(.006+.005*abs(s)**2)*(1 if i not in(0,n-1) else .5); zz=.62*(1-math.cos(x/.62))
        for k in range(m):
            a=2*math.pi*k/m; hv.append(B((x,y+r*math.sin(a)*(1 if i not in (0,n-1) else .5),hook[2]+zz+dep*math.cos(a))))
    for i in range(n-1):
        for k in range(m): hf.append((i*m+k,(i+1)*m+k,(i+1)*m+(k+1)%m,i*m+(k+1)%m))
    hf+= [tuple(range(m)),tuple(range((n-1)*m,n*m))[::-1]]
    hm=bpy.data.meshes.new('hanger'); hm.from_pydata(hv,[],hf); ho=bpy.data.objects.new('hanger',hm); sc.collection.objects.link(ho)
    import bmesh; bm=bmesh.new(); bm.from_mesh(hm); bmesh.ops.recalc_face_normals(bm,faces=bm.faces); bm.to_mesh(hm); collide(ho,.002,5)
ob.shape_key_add(name='Basis'); rk=ob.shape_key_add(name='rest')
for i,a in enumerate(V): rk.data[i].co=B(a+[0,0,.085])
g=ob.vertex_groups.new(name='pin')
if K['hang']=='loop':
    mid=bn[0]; pins=[i for i in chain if np.linalg.norm(V[i]-V[mid])<h*1.1]; g.add(pins,1.0,'REPLACE')
if K['hang']=='hanger':
    g.add([weld[key(q,sd)] for q in arm for sd in (1,-1) if .084<q[0]<.212],1.0,'REPLACE')
for i,q in enumerate(P0):
    if any(x.group==0 for x in me.vertices[i].groups): rk.data[i].co=B(q)  # what is held stays here
c=ob.modifiers.new('cloth','CLOTH'); s=c.settings; s.quality=8; s.mass=.12*K['mass']/.45*(h/.0165)**2; s.rest_shape_key=rk
s.tension_stiffness=s.compression_stiffness=60; s.shear_stiffness=K.get('shear',3); s.bending_model='ANGULAR'; s.bending_stiffness=K['bend']
s.tension_damping=s.compression_damping=8; s.shear_damping=6; s.bending_damping=.5; s.air_damping=3
s.vertex_group_mass='pin'
if sewn: s.use_sewing_springs=True; s.sewing_force_max=8
cs=c.collision_settings; cs.use_collision=True; cs.distance_min=.004; cs.collision_quality=6; cs.use_self_collision=True; cs.self_distance_min=.0045; cs.self_friction=3
c.point_cache.frame_start=1; c.point_cache.frame_end=frames; sc.frame_end=frames
import time; t0=time.time()
for fnum in range(1,frames+1):
    sc.frame_set(fnum)
    if fnum%30==0: print(fnum,round(time.time()-t0,1),'s',flush=True)
ev=ob.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh()
R_=np.array([(v.co.x,v.co.z,-v.co.y) for v in ev.vertices])
print('box',R_.min(0).round(3),R_.max(0).round(3))
np.savez(out,V=R_,UV=np.array(UV),F=np.array([list(f)+[-1]*(4-len(f)) for f in F]),PART=np.array(PART))
# a quick picture
me2=bpy.data.meshes.new('r'); me2.from_pydata([B(a) for a in R_],[],F); [setattr(p,'use_smooth',True) for p in me2.polygons]; ob.hide_render=True
r=bpy.data.objects.new('r',me2); sc.collection.objects.link(r); mt=bpy.data.materials.new('m'); mt.use_nodes=True; mt.node_tree.nodes['Principled BSDF'].inputs[0].default_value={'wool':(.10,.15,.06,1),'quilt':(.32,.06,.03,1),'pea':(.05,.09,.2,1)}[name]; mt.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value=.9; me2.materials.append(mt)
sm=r.modifiers.new('s','SUBSURF'); sm.render_levels=1
cam=bpy.data.cameras.new('c'); co=bpy.data.objects.new('c',cam); sc.collection.objects.link(co); co.location=(.35,-1.75,-.25); co.rotation_euler=(Vector((0,-.05,-.45))-co.location).to_track_quat('-Z','Y').to_euler(); cam.lens=42; sc.camera=co
li=bpy.data.lights.new('l','AREA'); li.energy=30; li.size=.5; lo=bpy.data.objects.new('l',li); sc.collection.objects.link(lo); lo.location=(-1.1,-1.3,.6); lo.rotation_euler=(Vector((0,0,-.4))-lo.location).to_track_quat('-Z','Y').to_euler()
wd=bpy.data.worlds.new('w'); sc.world=wd; wd.use_nodes=True; wd.node_tree.nodes['Background'].inputs[0].default_value=(.35,.38,.4,1); wd.node_tree.nodes['Background'].inputs[1].default_value=.6
sc.render.engine='CYCLES'; sc.cycles.samples=24; sc.cycles.use_denoising=False; sc.render.resolution_x=520; sc.render.resolution_y=700; sc.render.filepath=out+'.png'; bpy.ops.render.render(write_still=True); print('done',round(time.time()-t0,1))
