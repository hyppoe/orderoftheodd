"""Original drawings at game resolution. Run from project root with Pillow."""
from PIL import Image,ImageDraw
from random import seed,choice,randint as R,uniform
from math import pi,sin,cos
import ast,json,pathlib
base='assets/roots/'
ink='#291d26'
cream='#ffdf96'
bark='#724235'
def new(w,h,b=None):
    global im,d,unit
    unit=2 if (w,h)==(640,360) else 1
    im=Image.new('RGBA',(w*unit,h*unit),b)
    d=ImageDraw.Draw(im)
def save(name):im.save(base+name+'.png')
def coords(p):return [(round(x*unit),round(y*unit)) for x,y in p] if unit==2 else p
def line(p,c,w=3):d.line(coords(p),c,w*unit,joint='curve')
def poly(p,c,w=3):
    d.polygon(coords(p),c)
    if w:line(p+[p[0]],ink,w)
def oval(x,y,w,h,c,z=0):
    if unit==1:d.ellipse((x-w,y-h,x+w,y+h),c,ink,z)
    else:
        p=[(x+w*a,y+h*b) for a,b in [(-1,.02),(-.86,-.59),(-.5,-.91),(.19,-1),(.74,-.81),(1,-.23),(.94,.44),(.57,.93),(-.16,1),(-.81,.68)]]
        poly(p,c,z)
def patch(x,y,w,h,c,z=0):
    p=[]
    for i in range(30):
        a=i*pi/15
        k=1+.045*sin(5*a)+.04*cos(3*a) if unit==2 else uniform(.88,1.14)
        p.append((x+cos(a)*w*k,y+sin(a)*h*k))
    poly(p,c,z)
def root(x,y,a,n,w):
    points=[(x,y)]
    for i in range(n):
        a+=uniform(-.55,.55)
        x+=cos(a)*19;y+=sin(a)*19
        points.append((x,y))
    for off,c,dy in [(6,ink,0),(0,'#482a2a',0),(-4,bark,-2),(-10,'#a4613b',-4)]:
        for i,(x,y) in enumerate(points[:-1]):
            t=int(w*(1-i/n))+off
            if t<1:break
            j,k=points[i+1]
            line([(x,y+dy),(j,k+dy)],c,t)
            oval(x,y+dy,t//2,t//2,c)
def cap(x,y,w,c):
    line([(x,y),(x-3,y-w)],ink,10)
    line([(x,y),(x-3,y-w)],'#d59e64',5)
    x-=3;y-=w
    oval(x,y,w,6,'#ffcd75',3)
    poly([(x-w,y),(x-w+2,y-7),(x-4,y-w),(x+4,y-w+2),(x+w,y-1),(x+3,y-3)],c)
    oval(x-3,y-w//2-1,3,2,cream)
def pot(x,y,s):
    line([(x,y),(x-9,y-34),(x+4,y-53)],ink,6)
    for j in [-1,1]:oval(x-9+j*8,y-34,9,5,'#879258',2)
    poly([(x-s,y-21),(x+s,y-21),(x+s*.7,y),(x-s*.63,y)],'#b15b3b')
    poly([(x-s-3,y-26),(x+s+3,y-28),(x+s+3,y-19),(x-s-2,y-18)],'#de8853')
    line([(x+4,y-18),(x-3,y-11),(x+2,y-8),(x-1,y)],ink,2)
seed(433)
for i,id in enumerate(['hall','nest','lamp','spores','chimes','mill','gate','tin','lost']):
    new(640,360,ink)
    soil=['#795040','#89503a','#756144','#636044','#70504a','#704339','#664339','#89553d','#525141'][i]
    patch(320,206,389,185,'#4a3031')
    patch(317,202,322,146,soil)
    for j in range(25):
        x,y=R(30,609),R(65,323)
        patch(x,y,R(2,24),R(1,6),choice([soil,'#613f36','#503336',soil]),0)
        if j%4==0:line([(x,y),(x+4,y-2)],'#b17b51',2)
    for x in range(0,660,33):
        y=R(44,75)
        poly([(x-9,-2),(x+25,-3),(x+27,y*.52),(x+34,y-9),(x+16,y),(x+3,y-2),(x-1,y*.62)],choice(['#48292a','#593632','#633632']))
        line([(x+9,13),(x+16,y-12)],'#854b36')
        oval(x+17,y-10,3,4,ink)
    for x in range(0,690,64):
        for y,a in [(0,1.5),(364,-1.5)]:root(x,y,a,R(2,5),R(22,40))
    for x,a in [(0,0),(641,pi)]:
        for y in range(10,390,46):root(x,y,a,R(2,4),R(23,45))
    for j in range(24):
        x=R(0,640);y=choice([R(34,77),R(319,367)])
        patch(x,y,18,9,choice(['#384036','#494431','#606039']),2)
        line([(x-4,y+1),(x-8,y-8),(x,y-3),(x+5,y-11)],'#88804a',2)
    for j in range(7):
        x,y=R(64,577),R(93,310)
        patch(x,y,7,4,'#806558',2)
        line([(x-2,y-3),(x+1,y)],ink,1)
    for x in [74,162,480,558]:
        root(x,-10,1.5,6,19)
    for x in [91,490,203+(i%3)*54]:
        y=R(86,110)
        for j in range(4 if i==3 else 2):
            cap(x+j*18,y+R(-5,7),R(10,19),['#df6236','#869c57','#db863c'][i%3])
    for x in [89,527]:
        pot(x,309,16)
        poly([(x+14,303),(x+24,296),(x+32,305)],'#b05a3b')
    patch(141,254,58,17,'#433337',2)
    patch(141,255,51,13,'#486564')
    line([(108,256),(119,258),(127,257)],'#99b49a',2)
    if i in (0,5,6):
        for x in ([145,488] if i==6 else [413]):
            line([(x,100),(x+61,0)],ink,17)
            line([(x,100),(x+61,0)],'#c07b47',9)
            poly([(x-21,61),(x+33,90),(x+6,116),(x-29,121)],'#858076',4)
            line([(x-23,110),(x+2,107),(x+22,90)],'#bbac89',4)
    if i==6:
        for x in range(183,460,42):pot(x,137,18)
        for y in range(150,241,16):line([(266,y),(320,y-3),(387,y)],'#a57651',2)
        oval(320,38,67,67,ink)
        for x in range(267,383,20):
            line([(x,0),(x-4,58),(x+6,92)],'#a55536',12)
        for j in [-1,1]:root(320+j*76,-5,1.57+j*.74,7,29)
    if i==1:
        for x,y in [(148,149),(462,266),(490,140)]:
            for j in range(5):oval(x+R(-35,35),y+R(-8,8),12,10,'#c98c50',3)
            patch(x,y,27,9,ink)
    if i in [2,7,8]:
        for x in [163,428]:
            oval(x,99,41,26,'#ab784d',4)
            oval(x,96,29,19,'#733f39',3)
            for j in range(3):line([(x-12+j*10,80),(x-15+j*10,109)],'#d3a160',4)
    if i==4:
        for x,r in [(135,9),(320,17),(505,13)]:
            line([(x,0),(x,71)],ink,7)
            oval(x,71,r,r,'#f4b552',3)
            oval(x-3,67,3,3,cream)
        # engraved key, small to large
        for j in range(3):oval(279+j*37,137,6+j*3,6+j*3,cream,3)
        line([(266,157),(371,157),(364,151)],ink,4)
    if i==5:
        for x in [200,457]:
            oval(x,65,43,43,'#965534',5)
            for j in range(8):
                a=j*pi/4
                line([(x,65),(x+39*cos(a),65+39*sin(a))],ink,5)
            oval(x,65,12,12,'#ba8050',4)
    if id=='spores':
        for x,y,w in [(118,107,39),(154,109,22),(516,101,28),(477,325,24),(426,340,31)]:
            cap(x,y,w,'#b54e39')
            for j in range(3):oval(x-12+j*9,y-w-8,3,3,cream)
    if id=='lost':
        for x,y in [(116,141),(175,166),(494,243),(519,165),(442,268)]:
            oval(x,y,23,9,'#423139')
            poly([(x-17,y),(x-25,y-42),(x+19,y-47),(x+18,y)],'#476964')
            line([(x-15,y-11),(x-17,y-31)],'#79a38c',4)
            poly([(x-28,y-41),(x-30,y-50),(x+23,y-53),(x+21,y-46)],'#be7942')
            oval(x+5,y-20,7,6,'#96a35a',2)
    if id=='tin':
        for x,y in [(147,139),(189,154),(508,278),(476,286),(465,130)]:
            oval(x,y,22,13,'#974832',3);oval(x,y-5,21,12,'#e3a556',3)
            for j in [-10,0,10]:oval(x+j,y-5+R(-3,3),3,2,'#743c2c')
    if id=='lamp':
        for x,y in [(192,134),(496,274)]:
            oval(x+20,y-24,16,12,'#edc58d',4)
            oval(x+20,y-24,8,6,soil,2)
            poly([(x-29,y-38),(x+26,y-37),(x+13,y),(x-15,y-1)],'#dfbd79',4)
            oval(x,y-38,28,9,'#74372c',4)
            line([(x-22,y-22),(x+17,y-21)],'#8c4c38',5)
    if id=='hall':
        for x,y in [(141,167),(209,146),(432,248),(503,207)]:
            poly([(x-17,y-5),(x,y-12),(x+31,y-6),(x+25,y+9),(x-20,y+6)],'#877063')
            line([(x,y-11),(x+5,y-3),(x-4,y+6)],ink,2)
    save(id)
# Free-standing objects, with their own y sort.
for name in ['lampstand','jar','box','open','bell0','bell1','bell2','rake']:
    new(104,112)
    oval(52,102,44,9,'#28142088')
    if name=='lampstand':
        oval(52,96,25,9,'#ac5b37',4)
        line([(52,95),(61,65),(47,42)],ink,14)
        line([(52,95),(61,65),(47,42)],'#d6954c',7)
        oval(48,23,7,12,'#dc8c43',4)
        poly([(21,25),(68,18),(91,64),(11,69)],'#ea9d46',5)
        line([(27,31),(65,25)],cream,4)
        oval(50,67,40,10,cream,4)
        for x in [39,57]:oval(x,48,4,7,ink)
    elif name=='jar':
        poly([(21,30),(83,28),(92,52),(88,97),(22,100),(13,61)],'#568282',5)
        oval(52,76,31,18,'#a3b265',3)
        for x in [42,60]:oval(x,74,4,6,ink)
        line([(27,47),(24,61)],'#c0dac3',5)
        poly([(16,16),(84,14),(86,33),(17,35)],'#d38a46',4)
    elif name.startswith('bell'):
        r=[17,34,25][int(name[-1])]
        line([(52,99),(51,46)],ink,12)
        oval(52,99,22,6,bark,3)
        oval(52,71,r,r,'#da8542',4)
        oval(52,67,r-5,r-6,'#ffca62',2)
        oval(52,67,r//3,r//3,bark,3)
        line([(52,70),(52,70+r-3)],ink,4)
    elif name=='rake':
        line([(52,0),(53,89)],ink,16)
        line([(52,0),(53,89)],'#c98245',8)
        for x in range(15,97,15):
            line([(x,80),(x-3,105)],ink,10)
            line([(x,80),(x-3,101)],'#989b84',4)
        poly([(8,72),(94,68),(96,85),(9,90)],'#b1a289',4)
    else:
        poly([(11,52),(89,47),(93,94),(20,102)],'#b4482d',5)
        oval(53,51,40,12,ink)
        if name=='open':oval(53,53,33,7,cream)
        y=17 if name=='open' else 53
        poly([(7,y-10),(93,y-16),(98,y+3),(8,y+9)],'#e99043',5)
        line([(15,y-5),(85,y-10)],cream,4)
        oval(51,76,11,11,'#f6bf53',3)
        line([(51,71),(51,81)],ink,4)
    save(name)
new(108,88)
oval(52,61,44,51,ink)
for j in [-1,1]:
    x=52+j*43
    line([(x,84),(x-j*4,35),(52,10)],ink,22)
    line([(x,84),(x-j*4,35),(52,10)],bark,14)
    line([(x+j*3,75),(x-j*2,34),(52,8)],'#bd7039',4)
    oval(x-j*8,32,6,8,cream,3)
line([(41,64),(52,54),(63,64)],cream,4)
save('arch')
# Read the same strokes used to paint the outdoor ground.
src=pathlib.Path('art_source/region.py').read_text(encoding='utf-8-sig')
data={n.targets[0].id:ast.literal_eval(n.value) for n in ast.parse(src).body if isinstance(n,ast.Assign) and isinstance(n.targets[0],ast.Name) and n.targets[0].id in ('routes','secret')}
pathlib.Path('resources/region/roads.gd').write_text('extends RefCounted\n'+''.join('const '+k.upper()+' = '+json.dumps(v)+'\n' for k,v in data.items()))
# Field sketch. One ink pixel covers six world pixels.
new(684,520,'#c4ae70')
for j in range(940):
    x,y=R(0,684),R(0,520)
    patch(x,y,R(1,18),R(1,8),choice(['#cfba7a','#b5a465','#c9af6b']))
def m(x,y):return int((x+900)/6),int((y+2400)/6)
trees=ast.literal_eval(pathlib.Path('resources/region/terrain.gd').read_text(encoding='utf-8-sig').split('TREES =')[-1].strip())
for x,y,*_ in trees[::3]:
    x,y=m(x,y)
    line([(x,y),(x,y-6)],'#715133',2)
    poly([(x-6,y-3),(x-5,y-9),(x,y-15),(x+6,y-6),(x+5,y-3)],choice(['#939451','#7a804e']),1)
    line([(x-3,y-8),(x,y-12)],'#c4bd75',1)
for x in range(158,337,15):
    for y in [414,496]:
        poly([(x-6,y),(x,y-12),(x+6,y)],'#888348',1)
for path in data['routes']+[[(612+sin(y*.013)*68,y) for y in range(0,601,24)],[(x,362+sin(x*.013)*34+sin(x*.027)*12) for x in range(130,1000,24)]]:
    for c,w in [('#966e44',12),('#edd28a',9)]:
        line([m(*pt) for pt in path],c,w)
x,y=m(1520,-565)
patch(x,y,41,27,'#659897',2);patch(x,y,13,12,'#baa961',1)
for j in range(10):
    k=R(-31,27);l=choice([-14,15])+R(-3,3)
    line([(x+k,y+l),(x+k+5,y+l)],'#acd0ae',1)
save('chart')
new(160,120)
for j in range(760):
    x,y=R(0,160),R(0,120)
    line([(x,y),(x+R(1,4),y)],choice(['#55372024','#ffefa626']),1)
save('grain')
for name in ['nobody','puddle','house','inn','library','shop','workshop','kettle','land','cave','cut','fight','clear','reward','rest','puzzle','seal','secret','entrance']:
    new(24,24)
    if name in ('nobody','puddle'):
        if name=='nobody':
            poly([(3,3),(20,2),(22,21),(16,18),(13,21),(9,19),(3,21)],'#e39a50',3)
            line([(5,5),(16,4)],cream,2)
            line([(19,6),(16,12),(19,17)],'#af6239',2)
        else:
            poly([(2,17),(6,11),(6,7),(11,3),(16,6),(19,14),(22,17),(21,20),(6,20)],'#60cecb',3)
            oval(9,7,2,1,'#dcf9d9')
        for x in [9,15]:oval(x,13,1,2,ink)
    elif name in ('house','inn','library','shop','workshop','kettle'):
        poly([(5,11),(19,9),(20,21),(5,21)],cream,3)
        line([(12,16),(12,21)],ink,4)
        poly([(1,12),(11,2),(15,3),(22,12)],dict(library='#86546b',workshop='#8d7c66',inn='#5a8076').get(name,'#c95432'),3)
        if name=='inn':oval(12,8,3,3,cream)
        if name=='shop':
            for x in range(4,22,6):line([(x,10),(x,14)],cream,3)
        if name=='workshop':line([(18,7),(18,1)],ink,5)
        if name=='library':line([(3,15),(21,14)],ink,2)
        if name=='kettle':line([(7,17),(0,9)],ink,4)
    elif name in ('entrance','cave'):
        poly([(2,21),(3,11),(9,3),(16,4),(21,11),(22,21)],bark,3)
        oval(12,15,5,6,ink)
        line([(9,16),(12,12),(15,16)],cream,2)
    elif name=='land':
        line([(6,22),(7,3)],ink,3)
        poly([(7,3),(22,6),(7,13)],'#dc663a',2)
    elif name in ['reward','seal']:
        poly([(3,9),(21,8),(21,20),(3,21)],'#efa842',3)
        line([(4,14),(20,13)],ink,2)
        if name=='seal':line([(8,9),(9,3),(16,3),(17,9)],ink,3)
    elif name=='rest':
        oval(18,13,5,4,cream,2)
        poly([(3,10),(17,10),(15,20),(6,20)],cream,2)
        line([(8,8),(11,4),(10,1)],ink,2)
    elif name=='fight':
        oval(12,12,10,8,'#d66740',3)
        for x in [8,16]:oval(x,12,2,2,ink)
    elif name=='puzzle':
        poly([(2,16),(7,5),(15,4),(22,16)],cream,3)
        oval(12,19,3,3,ink)
    elif name=='secret':oval(12,12,8,9,'#a6a650',3)
    else:
        p=[(4,13),(10,19),(20,5)] if name=='clear' else [(3,18),(9,9),(15,14),(21,4)]
        line(p,ink,7);line(p,'#a3dc83',3)
    save('pin_'+name)
# Opening behind the old brambles, with forked roots that lift away.
new(316,242)
oval(158,159,107,73,'#211621',5)
for k in [-1,1]:
    for j in reversed(range(6)):
        x=158+k*(64+j*13)
        pts=[(x,12+R(0,32)),(x-k*27,75),(x+k*18,132),(x-k*4,175),(x+k*R(4,20),227)]
        line(pts,ink,23);line(pts,choice(['#503332','#674233','#493137']),14)
        line([(u-4,v) for u,v in pts],'#945538',3)
for x in (128,154,186):oval(x,106+abs(x-155)//3,5,9,'#e97549')
for j in range(4):
    y=189+j*12
    poly([(121-j*6,y),(195+j*5,y-4),(200+j*6,y+8),(115-j*5,y+12)],'#583938')
save('mouth')
new(316,242)
for j in range(8):
    pts=[(R(61,108),R(120,210)),(R(118,187),R(134,219)),(R(207,266),R(121,222))]
    line(pts,ink,14);line(pts,'#774333',7)
save('brambles')
