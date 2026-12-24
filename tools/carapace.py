"""Build Iron Front's articulated hull inserts. Run from game with blender -b -P ../tools/carapace.py."""
import bpy as b, os, math, random
from mathutils import Vector
from math import sin,cos,pi
random.seed(12)
def start():
 b.ops.wm.read_factory_settings(use_empty=True)
 global mats
 mats=[]
 for name,color,metal,rough in [('black',(0.035,0.038,0.043),.75,.42),('pewter',(.24,.27,.29),.77,.38),('bronze',(.32,.17,.057),.74,.43),('marrow',(.32,.221,.14),.17,.49),('blood',(.084,.009,.012),.19,.32),('chitin',(.067,.026,.031),.33,.31),('eye',(1,.11,.012),.18,.24),('iron',(.106,.124,.15),.74,.48)]:
  mat=b.data.materials.new(name); mat.use_nodes=True
  n=mat.node_tree.nodes.get('Principled BSDF')
  for key,val in [('Base Color',(*color,1)),('Metallic',metal),('Roughness',rough)]:n.inputs[key].default_value=val
  if name=='eye':
   n.inputs['Emission Color'].default_value=(1,.06,.01,1);n.inputs['Emission Strength'].default_value=1.7
  mats.append(mat)
def save(name):
 b.ops.object.select_all(action='SELECT')
 b.context.view_layer.objects.active=b.context.selected_objects[0];b.ops.object.join()
 obj=b.context.object
 if name in ['templar','siege','abbey','buttress']:
  bevel=obj.modifiers.new("Edge catches","BEVEL")
  bevel.width=.016 if name in ['templar','siege'] else .026
  bevel.use_clamp_overlap=False
  bevel.segments=3
  bevel.angle_limit=.68
  bevel.harden_normals=True
  obj.modifiers.new("Face weights","WEIGHTED_NORMAL")
 b.ops.export_scene.gltf(export_apply=True,filepath=os.path.abspath('assets/'+name+'.glb'),export_yup=True)
def mesh(v,f,mat,smooth=True):
 m=b.data.meshes.new('cast');m.from_pydata([(x,-z,y) for x,y,z in v],[],f);m.update()
 o=b.data.objects.new('cast',m);b.context.collection.objects.link(o)
 m.materials.append(mats[mat])
 for poly in m.polygons:poly.use_smooth=smooth
 return o
def rings(v,n,mat,smooth=True):
 fs=[]
 for i in range(len(v)//n-1):
  for j in range(n):
   a=i*n+j;c=i*n+(j+1)%n
   fs.append((a,c,c+n,a+n))
 fs.extend([tuple(reversed(range(n))),tuple(range(len(v)-n,len(v)))])
 return mesh(v,fs,mat,smooth)
def tube(points,rads,mat,n=16,smooth=True):
 path=list(map(Vector,points));v=[];u=Vector((1,0,0))
 for i,p in enumerate(path):
  w=(path[min(len(path)-1,i+1)]-path[max(i-1,0)]).normalized()
  if abs(w.dot(u))>.97:u=Vector((0,1,0))
  u=(u-w*w.dot(u)).normalized();t=w.cross(u)
  for j in range(n):
   a=2*pi*j/n
   v.append(p+(u*cos(a)+t*sin(a))*rads[i])
 rings(v,n,mat,smooth)
def oval(p,r,mat,n=22,h=13):
 v=[]
 for i in range(h+1):
  a=pi*(i/h-.5)*.999
  for j in range(n):
   theta=2*pi*j/n
   v.append((p[0]+r[0]*cos(a)*cos(theta),p[1]+r[1]*sin(a),p[2]-r[2]*cos(a)*sin(theta)))
 rings(v,n,mat)
def plate(x,z,rows,mat,n=24):
 v=[]
 for y,w,d,off in rows:
  for j in range(n):
   a=2*pi*(j+.5)/n
   v.append((x+w*math.copysign(abs(cos(a))**.66,cos(a)),y,z+off-d*math.copysign(abs(sin(a))**.66,sin(a))))
 rings(v,n,mat,False)
def rivet(x,y,z):
 tube([(x,y,z),(x,y,z-.034)],[.023,.018],2,6,False)
def machine(heavy):
 start()
 w=.88 if heavy else .55
 plate(0,0,[(-.29,w*.71,.44,0),(-.21,w,.62,0),(.38,w,.64,0),(.54,w*.82,.55,.08)],0)
 for s in (-1,1):
  for i in range(4):
   x=s*(.32+i*.108)
   tube([(x,.25,.24),(x,.61,.48),(x,.74+(i%2)*.16,.46)],[.064,.065,.061],7)
   y=.74+(i%2)*.16
   tube([(x,y-.045,.46),(x,y,.46),(x,y+.005,.46)],[.076,.076,.045],2)
   tube([(x,y+.006,.46),(x,y+.009,.46)],[.044,.044],0)
  if heavy:
   for i in range(6):
    tube([(s*.71,.32,.43-i*.17),(s*1.03,.35,.43-i*.17),(s*1.16,.13,.43-i*.17)],[.063,.055,.043],2 if i in [0,5] else 0,8)
  else:
   for i in range(4):
    tube([(s*.41,.48,.02),(s*(.74+i*.074),.78-i*.084,.27),(s*(.94+i*.088),1.12-i*.15,.54)],[.081,.058,.004],7 if i%2 else 2,7)
  for k in range(3):
   x=s*w*.82
   z=.43-k*.36
   plate(x,z,[(.04,.26,.27,0),(.11,.33,.28,0),(.39,.34,.26,0),(.59+.04*k,.22,.21,.07),(.62+.04*k,.19,.16,.06)],7 if k!=1 else 1)
   plate(x,z,[(.38,.35,.266,0),(.42,.35,.265,.01)],2)
   for j in (-1,1):rivet(x+j*.14,.48,z-.218)
  for k in range(4):
   z=-.46-k*.073
   y=.42-k*.13
   tube([(s*.18,y-.1,z-.19),(s*w*.63,y,z-.081),(s*w*.96,y+.11,z+.04)],[.067,.084,.079],7 if k%2 else 1,6,False)
   tube([(s*.18,y-.052,z-.22),(s*w*.63,y+.05,z-.126),(s*w*.96,y+.15,z+.008)],[.014,.018,.017],2,6)
  for i in range(3):
   x=s*(.37+i*.06)
   tube([(x,.13,-.55),(x,-.15,-.65),(s*.29,-.32,-.77),(s*.19,-.18,-.88)],[.034]*4,0 if i!=1 else 2)
  for i in range(6):
   x=s*(.26+i*.056)
   rivet(x,.55,-.52)
  tube([(s*.1,.39,-.59),(s*.28,.49,-.51),(s*.36,.82,-.29),(s*.34,1.07,-.21)],[.097,.083,.045,.003],2,7,False)
 plate(0,-.72,[(-.21,.14,.17,0),(.05,.25,.27,0),(.32,.285,.24,.018),(.52,.236,.22,.06),(.62,.12,.12,.12)],7)
 for s in (-1,1):
  tube([(s*.03,.24,-.988),(s*.127,.266,-.978),(s*.235,.312,-.915)],[.023,.038,.014],6)
  tube([(0,.285,-1),(s*.22,.365,-.974),(s*.305,.461,-.71)],[.038,.052,.026],2,6,False)
  tube([(s*.21,.2,-.93),(s*.2,-.014,-.97),(s*.12,-.17,-.96)],[.049,.065,.041],1,6,False)
 for i in range(-3,4):
  x=i*.034
  tube([(x,-.155,-.993),(x,.109,-1.016)],[.008,.013],2,6)
 for i in range(5):
  plate(0,.038+i*.106,[(.49,.27,.07,0),(.69,.23,.059,0),(.72,.196,.043,0)],1)
 save('siege' if heavy else 'templar')
def monster(bloom):
 start()
 oval((0,.19,0),(.63,.59,.86),5,24,12)
 for i in range(8):
  z=.74-i*.195
  oval((0,.49+.16*sin(pi*i/8),z),(.45+.13*sin(pi*i/8),.16,.29),5 if i%2 else 4)
  tube([(0,.58,z),(0,.89,z+.18),(0,1.03,z+.32)],[.116,.061,.002],3)
 for s in (-1,1):
  for i in range(7):
   z=.54-i*.173
   x=.52+.09*sin(i*pi/7)
   tube([(s*.14,.57,z),(s*x,.52,z-.1),(s*(x+.081),.19,z-.16),(s*.37,-.21,z-.29)],[.11,.096,.077,.012],3 if i%3==0 else 5)
  for i in range(4 if bloom else 2):
   x=s*(.29+i*.108)
   tube([(x,.25,.02),(x*1.3,.71,.21),(x*1.73,1.04,.64),(x*1.68,1.22+.2*i,1.03)],[.183,.16,.083,.001],5 if i%2 else 3,13)
  for i in range(3):
   oval((s*(.195+i*.092),.31+.085*i,-.843+i*.109),(.047,.065,.065),6,10,6)
  tube([(s*.38,.25,-.59),(s*.43,.09,-.86),(s*.37,-.18,-1.02),(s*.18,-.27,-1.16),(s*.11,-.19,-1.24)],[.148,.124,.079,.041,.001],3)
  for i in range(7):
   x=s*(.035+i*.041)
   for h in [-1,1]:
    tube([(x,.02+h*.161,-1.024+i*.012),(x*.94,.02+h*.089,-1.097+i*.012),(x*.88,.02+h*random.uniform(.002,.067),-1.11+i*.012)],[.031,.021,.001],3,7)
  if bloom:
   for j in range(10):
    a=j*.29
    x=s*sin(a);z=cos(a)
    tube([(x*.37,.12,z*.34),(x*.72,.46,z*.67),(x*.94,.81,z*.89),(x*1.08,1.25+.24*cos(a*4),z*1.02)],[.142,.149,.10,.005],5 if j%2 else 4,12)
    oval((x*.715,.55,z*.78),(.094,.135,.094),4,10,6)
   for j in range(6):
    z=j*.21-.4
    tube([(s*.44,.05,z),(s*.66,-.36,z+.15),(s*.49,-.81,z+.21),(s*.28,-1.16,z+.31),(s*.39,-1.31,z+.48)],[.092,.074,.05,.036,.003],4 if j%2 else 5)
 oval((0,.035,-.78),(.36,.265,.32),4)
 oval((0,.391,-.59),(.311,.346,.45),5)
 for i in range(9):
  tube([(-.27,.3+i*.035,-.76+.033*i),(0,.45+i*.037,-.995+.04*i),(.27,.3+i*.035,-.76+.033*i)],[.025,.043,.025],5)
 for s in [-1,1]:
  for k in range(6):
   x=s*(.25+.07*k)
   tube([(x,.047,-.43),(x,.015,-.61),(x*1.21,-.19,-.8),(x*1.47,-.15,-.89)],[.058,.044,.03,.002],5 if k%2 else 4)
 if not bloom:
  for i in range(5):
   oval((0,.18,.73+i*.107),(.46-i*.061,.38-i*.039,.29),5 if i%2 else 4)
 save('oracle' if bloom else 'devourer')
if __name__=="__main__":
 for heavy in [False,True]:machine(heavy);monster(heavy)

# Ruined chapel sections. Independent pieces fly apart when the cover breaks.
def block(x,y,z,w,h,d,tilt=0):
 v=[]
 for sy in [-1,1]:
  for sx,sz in [(-1,-1),(-1,1),(1,1),(1,-1)]:
   v.append((x+sx*w*.5,y+sy*h*.5+sx*tilt,z+sz*d*.5))
 rings(v,4,7,False)
if __name__=="__main__":
 start()
 for side in [-1,1]:
  for j in range(7 if side<0 else 5):
   block(side*.97,j*.285+.14,0,.59,.278,.54)
   block(side*.97,j*.285+.14,-.29,.21,.278,.22)
  for y in [.16,.51,1.27]:
   block(side*.97,y,0,.73,.105,.78)
  for k in range(8 if side<0 else 5):
   a0=k*pi/16;a1=(k+1)*pi/16
   v=[]
   for z in [-.24,.24]:
    for a,r in [(a0,.63),(a0,1.01),(a1,1.01),(a1,.63)]:
     v.append((side*r*cos(a),1.31+sin(a)*r*1.32,z))
   obj=rings(v,4,7,False)
   if side>0:obj.data.flip_normals()
  for off in [-.19,.19]:
   tube([(side*.97+off,.1,-.29),(side*.97+off,1.52,-.29)],[.065,.065],7,14)
 for k in range(4):
  block(-.99,2.06+.13*k,0,.57-.1*k,.12,.63-.11*k)
 save('abbey')
 start()
 for j in range(5):
  for k in range(3 if j<2 else 2 if j<4 else 1):
   block(.49*k-.51+.09*(j%2),.155+j*.295,0,.485,.29,.45,random.uniform(-.035,.035))
 for k in range(2):
  block(-.5,.26+k*.76,0,.57,.094,.66)
 for k in range(34):
  p=(random.uniform(-.88,.83),random.uniform(-.07,.04),random.uniform(-.56,.54))
  oval(p,(random.uniform(.07,.34),random.uniform(.11,.24),random.uniform(.07,.22)),7,7,4)
 save('buttress')
