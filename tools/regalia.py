"""From game run blender -b -P ../tools/regalia.py. Coordinates in rig space."""
import sys,os
sys.path.insert(0,os.path.dirname(__file__))
from carapace import *

def begin():
 start()
 # Burnished gold, smoked steel and oxblood
 for name,c in [('bronze',(.53,.258,.072)),('pewter',(.83,.56,.23)),('blood',(.16,.008,.012))]:
  b.data.materials[name].node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(*c,1)

def cast(rows,mat,n=36,flutes=0):
 v=[]
 for y,w,d,z in rows:
  for j in range(n):
   a=2*pi*j/n
   k=1+flutes*cos(12*a)
   v.append((w*sin(a)*k,y,z-d*cos(a)*k))
 rings(v,n,mat)

def loop(y,w,d,z,r,mat):
 tube([(w*sin(i*pi/24),y,z-d*cos(i*pi/24)) for i in range(49)],[r]*49,mat,7)

def helm(lord):
 begin()
 cast([(-.19,.117,.131,.025),(-.08,.167,.182,.023),(.04,.185,.202,.016),(.135,.15,.175,.022),(.19,.088,.113,.02),(.205,.01,.02,0)],0)
 cast([(.026,.2,.222,.007),(.053,.198,.221,.007),(.122,.177,.19,.019),(.185,.123,.146,.02),(.222,.053,.07,.03),(.23,.001,.001,.03)],2,48,.025)
 loop(.032,.198,.22,.007,.009,1)
 cast([(-.241,.049,.041,-.139),(-.19,.101,.078,-.13),(-.12,.146,.095,-.117),(-.052,.156,.13,-.082),(-.029,.14,.129,-.074)],2,24,.045)
 tube([(0,-.128,-.235),(0,-.064,-.258),(0,.048,-.227),(0,.188,-.112),(0,.224,.022)],[.006,.024,.025,.015,.01],1,8)
 for s in [-1,1]:
  tube([(s*.019,-.012,-.21),(s*.089,.002,-.192),(s*.149,.012,-.126)],[.006,.011,.002],6,8)
  tube([(s*.016,.008,-.225),(s*.114,.041,-.183),(s*.182,.038,-.105)],[.019,.025,.011],2)
  tube([(s*.042,-.22,-.156),(s*.126,-.127,-.159),(s*.16,-.047,-.118),(s*.182,.047,-.067)],[.009,.027,.042,.016],1,8)
  for j in range(4):
   x=.024+j*.023
   tube([(s*x,-.176+j*.011,-.217+j*.006),(s*x,-.092+j*.007,-.217+j*.006)],[.005,.009],0,7)
  oval((s*.17,-.02,.02),(.036,.092,.092),2)
  for j in range(5):
   tube([(s*.17,-.071+j*.035,.036),(s*.214,.007+j*.038,.12),(s*(.229+j*.018),.09+j*.052,.154)],[.022,.038,.001],1 if j%2 else 2,8)
 for i in range(15 if not lord else 7):
  a=i*.12-.59
  tube([(0,.18*cos(a),.17*sin(a)),(0,.28*cos(a),.29*sin(a)+.04),(0,(.53 if not lord else .32)*cos(a),.49*sin(a)+.19)],[.024,.038,.009],4 if not lord else 2,9)
 save('diadem' if lord else 'sallet')

def torso():
 begin()
 cast([(.03,.29,.2,0),(.23,.27,.2,0),(.44,.355,.235,0),(.69,.47,.30,0),(.85,.466,.251,0),(.96,.182,.147,0)],0)
 for i in range(5):
  y=.026+i*.083;w=.31+max(0,i-1)*.024
  cast([(y,w-.025,.216,0),(y+.028,w,.249,0),(y+.095,w+.015,.253,0)],7,48,.025)
  loop(y+.027,w,.246,0,.009,2)
 cast([(.39,.335,.235,0),(.49,.408,.298,-.012),(.68,.508,.339,-.011),(.78,.508,.32,0),(.895,.435,.248,0),(.946,.26,.21,0)],2,48,.012)
 for s in [-1,1]:
  for i in range(8):
   y=.44+i*.039
   tube([(s*.015,y,-.343),(s*.16,y+.063,-.351),(s*.327,y+.125,-.266),(s*.473,y+.195,-.144)],[.012,.032,.025,.001],1 if i in (0,7) else 7,8)
  for j in range(6):
   oval((s*(.13+j*.053),.862-j*.014,-.253+.012*j),(.013,.014,.016),1,8,5)
 for i in range(3):
  loop(.927+i*.035,.325-i*.019,.254-i*.013,0,.026,2 if i!=1 else 0)
 oval((0,.674,-.361),(.108,.132,.047),2)
 oval((0,.685,-.401),(.061,.081,.025),4)
 tube([(0,.26,-.276),(0,.56,-.368),(0,.6,-.374)],[.005,.046,.02],1,6)
 save('cuirass')

def mantle():
 begin()
 # Fluted cloth with a weighted, scalloped hem and embroidered border.
 for lo,hi,m in [(0,1,4),(.02,.044,2),(.066,.073,1)]:
  v=[];fs=[]
  for i in range(17):
   t=lo+(hi-lo)*i/16
   for j in range(49):
    x=(j-24)/24
    v.append((x*(.63-.229*t),-1.88+1.94*t+(.19*x*x+.042*cos(17*x))*(1-t),.39-.302*t+.078*cos(23*x)-.17*x*x-(.012 if m!=4 else 0)))
    a=i*49+j
    if i*j:fs.append((a-50,a-49,a,a-1))
  obj=mesh(v,fs,m)
  obj.modifiers.new('lining','SOLIDIFY').thickness=.009
 save('damask')

def shoulder():
 begin()
 for i in range(3):
  y=-.246+i*.105;w=.246+i*.034
  cast([(y,w,.296,0),(y+.046,w+.013,.309,0),(y+.15,w-.033,.269,0)],7 if i<2 else 2,32)
  loop(y,w,.294,0,.014,1)
 cast([(-.03,.317,.312,0),(.044,.337,.324,0),(.177,.258,.266,0),(.227,.16,.188,0),(.251,.005,.007,0)],2,48,.05)
 for j in range(14):
  a=j*pi/7
  oval((.337*sin(a),.025,.322*cos(a)),(.019,.021,.019),1,8,5)
 for s in [-1,1]:
  for i in range(4):
   tube([(s*.041,-.016+i*.026,-.33),(s*.117,.004+i*.028,-.322),(s*.22,.073+i*.028,-.243)],[.012,.023,.002],0,8)
 oval((0,.023,-.336),(.056,.073,.026),4)
 save('aegis')

def gun(kind):
 begin()
 if kind<3:
  for i in range(5):
   z=.21-i*.11
   tube([(0,0,z),(0,0,z-.09)],[.249-i*.014,.234-i*.014],7 if i%2 else 0,12,False)
  if kind==0:
   for j in range(4):
    a=j*pi/2;x=.103*sin(a);y=.103*cos(a)
    tube([(x,y,-.27),(x,y,-1.14)],[.063,.048],7,12)
    for z in [-.49,-.92,-1.13]:
     tube([(x,y,z),(x,y,z-.061)],[.071,.07],2 if z==-.92 else 0,12)
    oval((x,y,-1.193),(.035,.035,.006),6,10,5)
  elif kind==1:
   for s in [-1,1]:
    tube([(s*.133,0,-.19),(s*.112,0,-1.66),(s*.087,.047,-1.94)],[.12,.077,.022],7,6,False)
    for j in range(9):
     z=-.3-j*.139
     tube([(s*.123,0,z),(s*.123,0,z-.049)],[.139-j*.004,.139-j*.004],2 if j%3==0 else 0,8,False)
   tube([(0,0,-.2),(0,0,-1.75)],[.034,.019],6)
  else:
   for s in [-1,1]:
    tube([(0,0,-.12),(0,s*.26,-.51),(0,s*.32,-1.08),(0,s*.082,-1.62)],[.167,.136,.092,.001],7,7,False)
    for j in range(7):
     tube([(0,s*.278,-.44-j*.099),(0,s*.155,-.56-j*.099)],[.055,.001],2,6)
 else:
  for i in range(5):
   oval((0,.032*i,-i*.133),(.245-i*.016,.23-i*.011,.278),5 if i%2 else 4,16,9)
  for s in [-1,1]:
   for j in range(3):
    x=s*(.14+j*.034);y=(j-1)*.144
    length=[1.13,1.92,1.61][kind-3]
    tube([(x,y,.04),(x*1.37,y,-.38),(x*1.2,y+.144,-length*.68),(x*.44,y+.08,-length+j*.14)],[.09,.106,.065,.001],3 if j!=1 else 5,10)
    for i in range(4):
     oval((s*.243,y+.08,-.13*i),(.05,.045,.08),4 if i%2 else 3,8,5)
  if kind!=5:
   oval((0,.132,-.74),(.162,.165,.331),4)
   for j in range(3):
    loop(.12+j*.046,.158,.313,-.761,.016,5)
 save(['volley','driver','pincer','spores','cyst','fangs'][kind])
if "--weapons" not in sys.argv:
 helm(True);helm(False);torso();mantle();shoulder()
 for k in range(6):gun(k)

def court_weapon(kind):
 begin()
 if kind==2:
  tube([(0,-.18,0),(0,.18,0)],[.04,.04],0)
  for s in [-1,1]:
   tube([(0,0,-.138),(s*.124,.02,-.144),(s*.228,.045,-.237),(s*.26,.14,-.332)],[.044,.04,.033,.001],2,8)
  oval((0,.02,-.158),(.077,.075,.064),4)
  # A grooved swept edge with a dark fuller and burnished cutting bevels.
  for side in [-1,1]:
   for lane in range(3):
    v=[];fs=[]
    for i in range(21):
     t=i/20
     w=(.094+.025*sin(5*t))*(1-t**6)
     for j in range(2):
      k=lane+j
      v.append((side*w*[0,.36,.66,1][k],.034+.56*t+.31*t**4+side*[.018,.012,.024,0][k]*(1-t),-.19-1.45*t))
     if i:fs.append((2*i-2,2*i-1,2*i+1,2*i))
    obj=mesh(v,fs,[7,2,1][lane])
    obj.modifiers.new('blade','SOLIDIFY').thickness=.012
 else:
  for i in range(6):
   z=.053-i*.129
   tube([(0,.127,z),(0,.127,z-.114)],[.169-i*.013,.161-i*.013],7 if i%2 else 2,8,False)
  tube([(0,.13,-.6),(0,.13,-1.08)],[.095,.069],0,12)
  for i in range(4):
   z=-.713-i*.093
   tube([(0,.13,z),(0,.13,z-.05)],[.093,.088],2,12)
  oval((0,.13,-1.084),(.048,.048,.008),6)
  for s in [-1,1]:
   tube([(s*.123,.226,-.05),(s*.101,.202,-.62),(s*.067,.16,-.955)],[.048,.042,.004],1,7)
   if kind==1:
    for x in [-.024,.024]:
     tube([(x,.13,-.723),(x,.13+s*.325,-.91),(x,.13+s*.55,-.763),(x,.13+s*.803,-.492)],[.057,.076,.04,.003],2 if x<0 else 1,8)
    tube([(0,.13+s*.786,-.516),(0,.13,-.202)],[.009,.009],6,6)
 save(['nailcaster','judgment','goreblade'][kind])
for k in range(3):court_weapon(k)
