import bpy, math, random, os
from mathutils import Vector
random.seed(19)
ROOT=os.path.dirname(os.path.dirname(__file__)); OUT=os.path.join(ROOT,'assets')
def clear():
 bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
def mat(n,c):
 m=bpy.data.materials.new(n);m.diffuse_color=(*c,1);m.use_nodes=True;p=m.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=(*c,1);p.inputs['Roughness'].default_value=.85;return m
clear()
grass=mat('Sage meadow',(.49,.65,.30)); sand=mat('Warm sand',(.80,.72,.47));earth=mat('Island sandstone',(.48,.39,.26));path=mat('Honey paths',(.79,.67,.43));wood=mat('Warm cedar',(.40,.25,.13));bark=mat('Bark',(.28,.19,.11));green=mat('Leaf green',(.27,.46,.19));lightgreen=mat('Leaf light',(.46,.65,.25));cream=mat('Warm cream',(.89,.80,.59));white=mat('Cream white',(.96,.92,.78));orange=mat('Carrot orange',(.91,.43,.16));pink=mat('Wildflower coral',(.85,.43,.43));yellow=mat('Sunflower gold',(.97,.72,.19));roofmat=mat('Sage roof',(.29,.44,.33));water=mat('Pond teal',(.26,.58,.56));skin=mat('Warm skin',(.85,.57,.36));hair=mat('Chestnut hair',(.19,.10,.06));vest=mat('Ochre vest',(.65,.47,.20));shorts=mat('Charcoal shorts',(.21,.24,.22));black=mat('Glasses',(.12,.10,.08));eye=mat('Eyes',(.09,.07,.04))
def mesh(n,p,s,m,kind='cube',segments=12):
 if kind=='cube':bpy.ops.mesh.primitive_cube_add(size=1,location=p)
 elif kind=='sphere':bpy.ops.mesh.primitive_uv_sphere_add(segments=segments,ring_count=8,radius=1,location=p)
 elif kind=='ico':bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1,radius=1,location=p)
 elif kind=='cyl':bpy.ops.mesh.primitive_cylinder_add(vertices=segments,radius=1,depth=1,location=p)
 o=bpy.context.object;o.name=n;o.scale=s;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);o.data.materials.append(m);return o
def line(n,a,b,r,m):
 d=Vector(b)-Vector(a);o=mesh(n,(Vector(a)+Vector(b))/2,(r,r,d.length),m,'cyl',8);o.rotation_euler=d.to_track_quat('Z','Y').to_euler();return o
def leaf(p,angle=0,size=.3):
 o=mesh('Leaf',p,(size,size*.45,size*.18),green,'sphere');o.rotation_euler=(0,.4,angle);return o
def tree(x,y,size=1):
 mesh('TreeTrunk',(x,y,1.25*size),(.22*size,.22*size,2.5*size),bark,'cyl')
 for dx,dy,z in [(-.6,0,2.6),(.65,.1,2.7),(0,.1,3.4)]:mesh('TreeCanopy',(x+dx*size,y+dy*size,z*size),(1.25*size,1.1*size,1.15*size),random.choice([green,lightgreen]),'ico')
def plant(x,y,kind):
 if kind=='root':
  mesh('CutawaySoil',(x,y,.17),(.85,.65,.32),earth)
  for k in range(5):
   a=k*1.3;line('VisibleRoot',(x,y,.5),(x+math.cos(a)*.6,y+math.sin(a)*.5,.3),.035,cream)
  line('PlantStem',(x,y,.3),(x,y,1.3),.045,green)
  for z in [.75,1.05]:leaf((x+.2,y,z));leaf((x-.2,y,z),3)
 elif kind=='stem':
  for a in [-.22,.22]:
   line('BambooStem',(x+a,y,.2),(x+a,y,1.9),.07,lightgreen)
   for z in [.55,1,1.5]:mesh('BambooNode',(x+a,y,z),(.082,.082,.055),cream,'cyl');leaf((x+a+.2,y,z),.3)
 else:
  line('LeafStem',(x,y,.1),(x,y,.9),.04,green)
  for k in range(5):
   a=k*1.25;leaf((x+math.cos(a)*.25,y+math.sin(a)*.25,.6+k*.08),a,.4)
def save_export(name):
 bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ROOT,'source_art',name+'.blend'))
 bpy.ops.export_scene.gltf(filepath=os.path.join(OUT,name+'.glb'),export_format='GLB',export_apply=True,export_cameras=False,export_lights=False)

# Walkable island: wide clear paths, perimeter woodland, pond to one side.
mesh('SandShore',(0,0,-.55),(22,22,.9),sand,'cyl',64)
mesh('RockIsland',(0,0,-1.6),(21.8,21.8,1.8),earth,'cyl',32)
mesh('Meadow',(0,0,-.08),(20.5,20.5,.2),grass,'cyl',64)
mesh('CentralPlaza',(0,0,.035),(4.4,4.4,.04),path,'cyl',48)
for k in range(6):
 a=k*math.pi/3;obj=mesh('WalkingPath',(math.sin(a)*7,math.cos(a)*7,.035),(2.2,14,.04),path);obj.rotation_euler.z=-a
for k in range(30):
 a=k*math.tau/30;r=random.uniform(17,19.5);tree(math.cos(a)*r,math.sin(a)*r,random.uniform(.8,1.25))
for k in range(90):
 x,y=random.uniform(-18,18),random.uniform(-18,18)
 if x*x+y*y>320 or x*x+y*y<55:continue
 mesh('MeadowFlowers',(x,y,.22),(.12,.12,.18),random.choice([pink,white,yellow]),'ico')
for k in range(15):
 a=k*math.tau/15;mesh('PondStone',(-9+math.cos(a)*2.8,6+math.sin(a)*2,.20),(.5,.4,.3),cream,'ico')
mesh('SmallPond',(-9,6,.06),(2.7,1.9,.06),water,'cyl',40)
for k in range(5):mesh('LilyPad',(-10+k*.45,6+math.sin(k)*.8,.11),(.30,.25,.03),green,'cyl',16)
positions=[(-10,-7),(-1,-12),(10,-7),(-12,0),(0,-6),(12,0),(-7,11),(0,12),(8,10)]
for i,(x,y) in enumerate(positions):
 mesh('StationPad'+str(i),(x,y,.04),(1.65,1.65,.05),sand,'cyl',24)
 mesh('PlantBed'+str(i),(x,y,.13),(1.3,1.1,.2),wood)
 mesh('Soil'+str(i),(x,y,.25),(1.18,.98,.08),earth)
 plant(x,y,['root','leaf','stem'][i%3])
 line('SignPost',(x+1,y,.1),(x+1,y,1),.06,wood)
 mesh('Sign',(x+1,y,1.1),(.55,.08,.35),cream)
# Base workshop in central plaza.
for x in [-1.5,1.5]:line('WorkshopPillar',(x,2,0),(x,2,2.1),.12,wood)
mesh('WorkshopTable',(0,2,.95),(3.4,1.25,.16),wood)
for x in [-1.2,1.2]:mesh('TableLeg',(x,2,.48),(.15,.15,.95),wood)
for sign in [-1,1]:
 o=mesh('CanvasCanopy',(sign*.88,2,2.35),(1.95,2,.1),cream);o.rotation_euler.y=sign*.35
save_export('island')

# Original articulated child explorer; geometry and pivots are authored in Blender.
clear()
def pivot(name,pos):
 o=bpy.data.objects.new(name,None);bpy.context.collection.objects.link(o);o.location=pos;return o
def child(obj,parent):
 world=obj.matrix_world.copy();obj.parent=parent;obj.matrix_world=world
mesh('Torso',(0,0,1.05),(.52,.30,.57),vest,'sphere')
mesh('ShirtCollar',(0,-.01,1.29),(.32,.24,.08),white,'sphere')
mesh('Neck',(0,0,1.4),(.12,.12,.18),skin,'cyl')
mesh('Head',(0,-.015,1.72),(.36,.31,.38),skin,'sphere',20)
mesh('HairCap',(0,.045,1.94),(.37,.31,.22),hair,'sphere',16)
for x,z in [(-.24,1.91),(-.10,2.02),(.06,2.04),(.24,1.96)]:mesh('HairTuft',(x,-.15,z),(.17,.19,.13),hair,'ico')
for x in [-.35,.35]:mesh('Ear',(x,0,1.71),(.09,.08,.12),skin,'sphere')
for x in [-.14,.14]:
 mesh('Eye',(x,-.306,1.74),(.036,.025,.055),eye,'sphere')
 bpy.ops.mesh.primitive_torus_add(major_radius=.126,minor_radius=.013,major_segments=20,minor_segments=6,location=(x,-.322,1.76),rotation=(math.pi/2,0,0));bpy.context.object.name='RoundGlasses';bpy.context.object.data.materials.append(black)
line('GlassesBridge',(-.025,-.327,1.76),(.025,-.327,1.76),.012,black)
mesh('Nose',(0,-.335,1.65),(.045,.05,.045),skin,'sphere')
line('Smile',(-.06,-.308,1.55),(.06,-.308,1.55),.012,hair)
mesh('Backpack',(0,.25,1.08),(.42,.22,.48),wood,'sphere')
for side,x in [('L',-.35),('R',.35)]:
 p=pivot('Arm'+side,(x,0,1.24));child(mesh('Sleeve'+side,(x,0,1.14),(.17,.18,.28),white,'sphere'),p);child(mesh('Hand'+side,(x,0,.89),(.105,.11,.20),skin,'sphere'),p)
for side,x in [('L',-.15),('R',.15)]:
 p=pivot('Leg'+side,(x,0,.80));child(mesh('Shorts'+side,(x,0,.64),(.23,.27,.34),shorts),p);child(mesh('Calf'+side,(x,0,.36),(.10,.11,.28),skin,'cyl'),p);child(mesh('Sock'+side,(x,0,.20),(.11,.12,.14),white,'cyl'),p);child(mesh('Boot'+side,(x,-.08,.09),(.15,.24,.12),wood,'sphere'),p)
save_export('explorer')
clear()
for x in [-1,0,1]:mesh('FencePost',(x,0,.6),(.14,.16,1.2),wood)
for z in [.4,.9]:mesh('FenceRail',(0,0,z),(2.2,.12,.12),cream)
save_export('fence')
clear();mesh('RaisedBed',(0,0,.2),(2,1.4,.4),wood);mesh('BedSoil',(0,0,.42),(1.8,1.2,.08),earth)
for x in [-.55,0,.55]:plant(x,0,'leaf')
save_export('garden')
clear();mesh('Cabin',(0,0,1.1),(2.5,2,2.2),cream)
for sign in [-1,1]:
 o=mesh('CabinRoof',(sign*.72,0,2.45),(1.8,2.5,.13),roofmat);o.rotation_euler.y=sign*.55
mesh('CabinDoor',(0,-1.02,.65),(.65,.06,1.3),wood)
for x in [-.78,.78]:mesh('CabinWindow',(x,-1.04,1.25),(.4,.05,.5),water)
save_export('cabin')
print('Blender GLB assets complete')

