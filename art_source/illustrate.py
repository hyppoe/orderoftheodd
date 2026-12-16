"""Original ink drawings for 005A. Coordinates in world units, artwork at print scale."""
import sys

if '--007a' in sys.argv:
    from runpy import run_path
    run_path('art_source/007a.py', run_name='__main__')
    raise SystemExit

if '--006b' in sys.argv:
    from runpy import run_path
    run_path('art_source/006b.py', run_name='__main__')
    raise SystemExit

if '--006a' in sys.argv:
    from runpy import run_path
    run_path('art_source/006a.py', run_name='__main__')
    raise SystemExit

if '--005b' in sys.argv:
    from into_the_odd import main
    main()
    raise SystemExit

from PIL import Image, ImageDraw
from math import sin,cos,pi,hypot
from pathlib import Path
import ast,sys
dest=Path('assets/illustrated')
ink='#412f29'; dark='#30202a'; cream='#ffe6a8'; bark='#825134'
def new(w,h,b=None,s=3):
    global im,d,S
    S=s;im=Image.new('RGBA',(w*S,h*S),b);d=ImageDraw.Draw(im)
def save(name):im.save(dest/(name+'.png'))
def curve(p,k=.28):
    if k==0:return p
    for _ in range(2):
        p=[(x*(1-t)+a*t,y*(1-t)+b*t) for (x,y),(a,b) in zip(p,p[1:]+p[:1]) for t in (k,1-k)]
    return p
# Action frames reshape a drawing about its feet without redesigning it:
# (lean, squash x, squash y, lift, shift) plus where the two hands go.
pose_shift=None
hands=((0,0),(0,0))
def moved(p):
    if pose_shift is None:return p
    lean,sx,sy,lift,dx=pose_shift
    return [(32+(x-32)*sx+(56-y)*sy*lean+dx,56-(56-y)*sy-lift) for x,y in p]
def line(p,c=ink,w=2):
    p=moved(p)
    q=[(round(x*S),round(y*S)) for x,y in p]
    d.line(q,c,max(1,round(w*S)),joint='curve')
    r=max(0,(round(w*S)-1)//2)
    for x,y in [q[0],q[-1]]:d.ellipse((x-r,y-r,x+r,y+r),c)
def shape(p,c,w=2,k=.22,o=ink):
    q=curve(p,k)
    d.polygon([(round(x*S),round(y*S)) for x,y in moved(q)],c)
    if w:
        line(q+[q[0]],o,w)
        line(q[:max(2,len(q)//4)],o,w*1.22)
def blob(x,y,a,b,c,w=0,o=ink):
    shape([(x+a*u,y+b*v) for u,v in [(-1,.17),(-.86,-.64),(-.39,-1.02),(.46,-1.06),(.95,-.58),(1.04,.31),(.71,.95),(-.1,1.02),(-.83,.79)]],c,w,.24,o)
def blade(x,y,s=1,c='#847741'):
    shape([(x+s*u,y+s*v) for u,v in [(-3,0),(-9,-7),(-6,-8),(-2,-4),(-2,-11),(2,-10),(2,-4),(8,-8),(9,-5),(4,0)]],c,1.5,.14,'#55432e')
def cap(x,y,r):
    shape([(x-4,y),(x-2,y-r*1.3),(x+4,y-r),(x+3,y+1)],'#f4d89b',1.65)
    shape([(x-r,y-r*.8),(x-r*.81,y-1.3*r),(x-.16*r,y-r*1.94),(x+.5*r,y-r*1.8),(x+r,y-r),(x+r*.78,y-r*.6),(x-.3*r,y-r*.53)],'#bd643c',2)
    blob(x-.31*r,y-1.29*r,r*.24,r*.18,cream)
    blob(x+.35*r,y-r,r*.14,r*.13,cream)
def tree(i):
    deep,mid,lit=[('#535133','#737239','#a59a50'),('#6a502f','#987139','#c09551'),('#86432e','#b7653e','#db9159'),('#384739','#536447','#79815a')][i]
    shape([(52,178),(72,154),(71,124),(51,99),(74,94),(85,117),(96,93),(114,100),(92,133),(95,161),(107,176),(87,173),(81,180),(72,174)],'#75492f',2.7,.12)
    line([(84,129),(86,158),(91,168)],'#aa7040',4)
    line([(77,147),(76,164),(72,169)],'#533126',2)
    x=75+[-3,9,2,-6][i]
    lobes=[(-36,91,33,29),(29,100,35,29),(0,96,38,37),(39,65,32,31),(-32,61,39,32),(0,46,49,37)]
    for j,(u,v,a,b) in enumerate(lobes):
        u=x+u;v+=sin(i*3+j*4)*9+6
        blob(u,v,a,b,deep if j<3 else mid,2.5)
        if j<3:blob(u+3,v-5,a*.81,b*.77,mid)
    for u,v,a,b in [(-40,65,12,8),(25,46,19,11),(38,58,6,5),(-7,32,12,6),(9,93,9,6)]:
        blob(x+u,v+6,a,b,lit)
    for xx,yy in [(x-24,49),(x+38,79),(x-12,114)]:
        line([(xx-5,yy),(xx,yy+4),(xx+7,yy-1)],deep,2)
    blade(97,177,.9)
for i in range(4):
    new(160,184);tree(i);save('oak'+str(i))
    new(80,48)
    if i==0:
        cap(28,40,15);cap(51,42,10);blade(38,44,.7)
    elif i==1:
        for x,y in [(27,25),(41,16)]:
            line([(x-3,40),(x+1,31),(x,y)],'#56502d',2)
            shape([(x+u,y+v) for u,v in [(-10,-3),(-5,-6),(-3,-11),(4,-9),(6,-3),(9,0),(3,6),(-6,4)]],'#ae7a76',1.8)
            line([(x-1,y+2),(x-2,y-5)],'#785060')
        blade(47,41,.85)
    elif i==2:
        shape([(6,21),(14,13),(60,7),(68,32),(17,41),(9,36)],bark,2.2)
        line([(18,21),(36,19),(44,16)],'#542f24',2.1)
        blob(60,21,14,15,'#cf965a',2.2)
        line([(54,28),(51,20),(56,13),(64,15),(67,22),(62,26),(58,21)],bark,2)
        blade(33,16,.75)
    else:blade(40,40,.82)
    save('patch'+str(i))
def road(p,r,c):
    for i,(x,y) in enumerate(p):
        a=sin(i*1.7)*1.4+cos(i*.57)*3+sin(i*.19)*4
        blob(x,y,r+a,r*.81+a,c)
new(1120,720,'#948044',2)
for x,y,a,b,c in [(160,249,208,130,'#806e3c'),(399,529,169,111,'#806e3c'),(722,261,226,96,'#a59153'),(900,450,130,183,'#86723d'),(504,357,160,75,'#b39b64')]:blob(x,y,a,b,c)
for path in [[(i,362+sin(i*.013)*34+sin(i*.027)*12) for i in range(0,1124,7)],[(612+sin(i*.013)*68,i) for i in range(0,726,7)]]:
    road(path,54,'#b69d65')
for x,y in [(315,274),(490,197),(690,302),(797,475),(620,508),(564,408),(815,325),(904,206),(403,525),(488,340),(371,427),(211,381),(103,209)]:
    blade(x,y,.8)
for x,y in [(467,380),(584,245),(726,453),(363,320),(995,389),(168,329),(513,453)]:
    blob(x,y,7,3,'#947657');blob(x+10,y-3,3,2,'#947657')
save('earth')
for id in ['book','sign','clock','rock','door']:
    new(80,80)
    if id=='book':
        shape([(21,69),(27,40),(55,42),(61,69),(43,73)],'#985a38',2.4)
        for k in [-1,1]:
            shape([(40,39),(40+16*k,32),(40+25*k,34),(40+36*k,54),(40+19*k,50),(40,56)],'#edd4a0',2.1,.1)
            for j in range(3):line([(40+6*k,41+j*4),(40+13*k,38+j*4),(40+20*k,38+j*4)],'#a67752',1.25)
        line([(41,54),(40,62),(43,67)],'#ac4135',2.7)
    if id=='sign':
        shape([(35,72),(29,10),(41,8),(45,70)],bark,2,.09)
        shape([(7,19),(48,16),(48,9),(74,26),(51,46),(50,40),(9,45)],'#ba7b44',2.4,.06)
        line([(29,31),(55,27),(48,23)],ink,3);line([(55,27),(49,34)],ink,3)
        blob(16,27,2,2,ink)
    if id=='clock':
        for k in [-1,1]:
            line([(40+k*10,58),(40+k*17,72)],ink,5);blob(40+k*19,26,11,10,'#b45738',2)
        blob(40,45,26,25,'#a94d33',2.6);blob(40,44,20,19,'#edce87',2)
        line([(28,38),(40,45),(45,30)],ink,2.3)
        line([(49,34),(44,43),(52,48),(47,58)],'#8d583b',1.6)
    if id=='rock':
        shape([(5,64),(13,36),(23,26),(53,23),(67,34),(74,65),(49,71),(12,70)],'#737c73',2.3,.17,'#424a44')
        shape([(14,40),(23,27),(52,24),(63,34),(39,41)],'#959c84',0)
        line([(23,48),(33,52)],ink);line([(54,47),(46,52)],ink)
    if id=='door':
        shape([(12,72),(9,32),(18,12),(36,4),(61,11),(70,37),(68,69)],bark,3,.17)
        line([(25,67),(22,28),(27,13)]);line([(50,12),(56,37),(55,66)])
        blob(39,26,9,10,cream,2);blob(56,47,5,6,'#ffc163',1.7)
    save(id)
if 'forest' in sys.argv:sys.exit()
# Each pose follows the existing 8-frame, 5-direction contract.
def pose(wet,v,state,i):
    new(64,64,s=4)
    t=i*pi/4;side=v in (1,3,4);back=v in (2,4)
    stride=sin(t) if state in (1,2) else 0
    lift=abs(stride)*(4 if state==2 else 2)
    x=32+side*(2 if state else 0)+sin(t)*.7;y=43-lift+cos(t)*.75
    if not wet:
        for k in [-1,1]:
            fx=32+k*(6+stride*(6 if state==2 else 4)*side)
            fy=54-max(0,k*stride)*6-lift*.4
            line([(32+k*4,y),(fx,fy)],dark,4)
            blob(fx+1,fy,4,2.6,'#54363a',1.8,dark)
            blob(32+k*9-k*stride*4+hands[k>0][0],y+2+hands[k>0][1],3,4,'#70504a',1.8,dark)
        shape([(22,y-5),(43,y-5),(40,y+5),(24,y+6)],'#834655',2,.17,dark)
        def bag(p,c,w=0,k=.08):
            shape([(x+a-b*(.12 if side and state==2 else 0),y+b+a*(.05+.08*sin(t))) for a,b in p],c,w,k,dark)
        bag([(-17,0),(-15,-13),(-17,-24),(-13,-31),(-3,-30),(9,-32),(16,-27),(15,-12),(17,0),(11,-2),(7,1),(1,-1),(-5,2),(-10,-2)],'#da9957',2.45)
        f=-9+side*4
        bag([(-15,-23),(f,-16),(f+1,-3),(-10,-4),(-15,-1),(-14,-13)],'#ae6640')
        bag([(-14,-25),(-12,-30),(-1,-29),(9,-31),(14,-27),(f,-24)],'#f3c482')
        for p in [[(-15,-24),(f,-17),(-13,-10),(f-2,-16)],[(f,0),(f+1,-12),(f+2,-5)],[(15,-3),(11,-10),(14,-7)],[(-12,-27),(f,-23),(4,-25),(f,-21)]]:
            bag(p,'#935234')
        if back:bag([(-3,-18),(9,-7),(4,-15)],'#b46b40')
        else:
            for a,b in [(-2+side*6,-13),(10+side,-14)]:
                if v==1 and a>7:continue
                bag([(a-2,b-3),(a+1,b-4),(a+3,b-1),(a+2,b+3),(a-2,b+4),(a-3,b)],dark,0,.27)
                bag([(a-1.7,b-2),(a,b-2.5),(a,b-.8),(a-1.4,b-.5)],cream)
            if v!=1:bag([(2,-8),(5,-7),(7,-9),(6,-6),(4,-6)],dark)
    else:
        f=i/7 if state==3 else float(state in (2,4))
        h=(1-f)*(25+sin(t)*2+lift)+6
        x+=side*f*6
        base=55
        water='#64b8ae';blue='#367b80'
        for k in [-1,1]:
            foot=32+k*(6+side*stride*4)
            blob(foot,base-max(0,k*stride)*4-2,5,3,blue,2,dark)
        shape([(12-4*f,54),(24,48-h*.28),(x-14,base-h-2),(x-7,base-h-12+6*f),(x+4,base-h-13+6*f),(x+13,base-h-5),(x+11,base-h+5),(51+3*f,52),(43,56),(34,54),(26,57)],water,2.4,.24,dark)
        if f<.75:
            for k in [-1,1]:blob(32+k*12+hands[k>0][0],base-h*.49+k*stride*3+hands[k>0][1],3.4,5*(1-f),blue,1.8,dark)
        blob(x-4,base-h-7+f*5,3,1.5,'#cdedd0')
        blob(x-8,base-h-4+f*4,1.2,1,'#cdedd0')
        blob(x-14,base-h-7,2,2,water,1.2,dark)
        if not back:
            for k in [-1,1]:
                if v==1 and k==1:continue
                blob(x+k*5+side*4,base-h,1.7,2.75-f,dark)
            if v!=1 and f<.6:line([(x-2,base-h+4),(x,base-h+5),(x+2,base-h+3)],dark,1.15)
    return im
for wet,name in enumerate(['nobody','puddle']):
    sheet=Image.new('RGBA',(2048,256*(25 if wet else 15)))
    for row in range(sheet.height//256):
        for i in range(8):sheet.paste(pose(wet,row%5,row//5,i),(i*256,row*256))
    sheet.save(dest/(name+'.png'))
# Rows: dodge, attack, ability, hurt. Poses: gather, strike, follow through, settle.
ACTS=[
    [((-.10,1.18,.78,0,-2),((-2,2),(2,2))),((.34,1.12,.80,5,4),((8,-4),(10,-2))),((.22,1.20,.74,2,6),((6,2),(9,3))),((.04,1.08,.90,0,2),((0,0),(0,0)))],
    [((-.22,.96,1.05,0,-4),((-2,0),(-9,-7))),((.24,1.10,.93,1,5),((-6,2),(15,-9))),((.30,1.14,.88,0,7),((-8,4),(13,0))),((.06,1.02,.98,0,2),((0,0),(3,0)))],
    [((-.06,1.16,.80,0,0),((-4,4),(4,4))),((-.10,.92,1.14,5,0),((-7,-18),(7,-18))),((.16,1.10,.92,0,4),((8,-8),(14,-6))),((.03,1.03,.96,0,1),((1,-2),(3,-2)))],
    [((-.34,1.06,.90,2,-5),((-8,-9),(1,-12))),((-.24,1.04,.93,1,-4),((-6,-6),(2,-8))),((-.14,1.02,.96,0,-2),((-3,-3),(1,-4))),((-.05,1.00,.99,0,-1),((0,0),(0,0)))],
]
for wet,name in enumerate(['nobody','puddle']):
    sheet=Image.new('RGBA',(1024,1024))
    for row,frames in enumerate(ACTS):
        for i,(pose_shift,hands) in enumerate(frames):
            sheet.paste(pose(wet,3,0,[1,2,3,0][i]),(i*256,row*256))
    pose_shift=None
    hands=((0,0),(0,0))
    sheet.save(dest/('act_'+name+'.png'))
# Re-ink the original pen alphabet with softer joins and eased open strokes.
letters=ast.literal_eval(next(n.value for n in ast.parse(Path('art_source/letters.py').read_text(encoding='utf-8-sig')).body if isinstance(n,ast.Assign) and n.targets[0].id=='glyphs'))
letters.update({'O':'31210306285876635131','o':'33130406285876644333','a':'6368:63130406285867','d':'6168:63130406285867','e':'05556452220306082868','r':'0308:052353','s':'5313041556674808'})
new(384,144,s=4)
for i in range(33,127):
    x=(i-32)%16*24+4;y=(i-32)//16*24+4
    paths=[]
    for p in letters.get(chr(i),'0240623425:2828').split(':'):
        q=[(x+int(a)*1.56+(8-int(b))*.09,y+int(b)*1.6+.26*sin(i+int(a))) for a,b in zip(p[::2],p[1::2])]
        if len(q)>2:
            for repeat in range(2):
                q=[q[0]]+[(a*(1-t)+u*t,b*(1-t)+v*t) for (a,b),(u,v) in zip(q,q[1:]) for t in (.2,.8)]+[q[-1]]
        paths.append(q)
    for c,w,off in [(dark,7,.45),(dark,6.45,0),('#fff2d5',2.82,0)]:
        for p in paths:line([(a,b+off) for a,b in p],c,w)
save('pen')
# Continuous landscape. Keep the authored route points and the water footprint.
roads=Path('resources/region/roads.gd').read_text().splitlines()
new(4100,2400,'#948044',1)
for x,y,a,b,c in [(1130,660,1300,790,'#66533d'),(860,139,1160,541,'#504035'),(3030,1110,807,689,'#ac9055'),(2350,1786,473,374,'#808044'),(561,1343,427,321,'#a06d43')]:blob(x,y,a,b,c)
for j in range(190):
    x=(j*521)%3900;y=(j*151)%2200
    blob(x,y,55+j%80,44+j%42,'#685b3b' if y<720 and x<2000 else '#8d7c43')
for row in roads[1:]:
    hidden='SECRET' in row
    for path in ast.literal_eval(row.split(' = ')[1]):
        for (x,y),(a,b) in zip(path,path[1:]):
            n=int(hypot(x-a,y-b)/6)+1
            road([(900+x+(a-x)*j/n,2400+y+(b-y)*j/n) for j in range(n+1)],17 if hidden else 49,'#906c4a' if y<-1480 and x<1200 else '#b69d65')
for j in range(1340):
    x=(j*421)%4100;y=(j*321+j//3*74)%2300
    if j%4==0:blade(x,y,.85)
    else:blob(x,y,6+j%8,2+j%3,'#775f40')
for r,c in [(266,'#665737'),(258,'#bda168'),(249,'#aec3ac'),(235,'#779d9f')]:blob(2420,1835,r,r*.65,c)
blob(2300,1835,132,41,'#9bbba5')
blob(2420,1835,77,59,'#d6ba7b')
blob(2420,1835,64,48,'#888048')
save('region')
# Joinery. Each edge has a spring, a change of thickness and a different slope.
wood='#945d3c';cedar='#704034';light='#c0864c'
def plank(x,y,w,h,c,lean=0,bow=1,z=2):
    shape([(x,y+1),(x+w*.42,y+bow),(x+w-1,y+lean),(x+w+1,y+h*.67+lean),(x+w-2,y+h+lean),(x+w*.4,y+h+bow*.55),(x+2,y+h)],c,z,.065)
def shelf(x,y,w,rows,side):
    h=rows*35
    shape([(x-4,y-h-3),(x+w*.65,y-h+side*3),(x+w+4,y-h-5),(x+w-2,y),(x+3,y+2)],'#4c3030',3,.06)
    for j in range(rows):
        slope=(j%2*2-1)*side*3
        yy=y-35*j
        off=7
        for k in range(16):
            index=(k*3+j*7+side)%11
            bw=[9,12,8,7,14,9,10,11,6,7,12][index]
            if off+bw>w-6:break
            height=[26,19,25,22,24,17,20,26,23,19,25][index]
            cx=x+off;cy=yy-5+slope*off/w
            drift=-5 if k==1 and j%2==1 else 1.5*sin(index)
            shape([(cx+drift,cy-height),(cx+bw+drift,cy-height+.7),(cx+bw,cy),(cx,cy+1)],['#b4593d','#a08b4d','#61746b','#885060','#c28746'][index%5],1.5,.09)
            if index%3:line([(cx+drift+2,cy-height+5),(cx+drift+bw-2,cy-height+5.7)],cream,1.1)
            off+=bw+1
        plank(x-5,yy-6,w+9,8,wood,slope,3,1.9)
    plank(x-8,y-h-9,w+15,10,light,side*2,-3,2.5)
def pane(x,y,r):
    blob(x,y,r*1.2,r*1.34,cedar,2.6)
    blob(x+1,y-2,r,r*1.12,'#ffdd88',2)
    line([(x-4,y-r-3),(x-1,y+4),(x+3,y+r)],cedar,4)
    line([(x-r,y-2),(x-4,y+3),(x+r,y+1)],cedar,4)
    line([(x+6,y-9),(x+10,y-14)],'#fff7c1',2.6)
for room in ['library','shop','inn','kettle','workshop']:
    new(640,360,'#30232b',2)
    shape([(37,115),(64,19),(287,26),(519,12),(574,18),(602,121),(588,333),(356,326),(55,337)],'#653c32',4,.043)
    for j in range(17):
        x=58+j*31
        plank(x,29+4*sin(j*.6),32,129,wood if j%3 else '#845039',3*sin(j),3,1.4)
    plank(55,20,521,12,cedar,-6,6,3)
    plank(51,126,534,15,cedar,2,-4,3)
    y=142
    for j,h in enumerate([15,20,17,23,20,24,19,23,26]):
        cuts=[50+j*.64,160+sin(j*2.3)*73,332+cos(j*3)*64,489+sin(j*1.7)*49,591-j*.5]
        for k,(x,b) in enumerate(zip(cuts,cuts[1:])):
            plank(x,y,b-x,h+2,['#ab744a','#a46947','#945f40','#a86f46'][(j+k)%4],2*sin(j+k),4*sin(j+2*k),1.35)
            if (j+k)%3==0:line([(x+11,y+6),(x+29,y+5),(x+37,y+6)],'#784b37',1.3)
        y+=h
    pane(318,77,37)
    for x in [223,395]:
        line([(x,30),(x+2,59),(x-3,75)],ink,2)
        shape([(x-6,69),(x+7,68),(x+12,95),(x-14,93)],'#ffbd67',2)
    # The window light is drawn in the engine, above these floorboards.
    for a,b,c in [(154,54,ink),(149,51,'#60796c'),(144,48,'#e3b474'),(140,46,{'library':'#884539','shop':'#75505b','inn':'#8a493c','workshop':'#676445','kettle':'#597367'}[room])]:blob(323,232,a,b,c)
    if room=='library':
        shelf(79,143,116,3,-1);shelf(451,140,110,3,1)
        for x in [86,471]:
            for j in range(4):plank(x+5*sin(j+x),299-j*10,51-j*2,10,['#a74538','#829070','#f3bd63','#946348'][j],sin(j+x)*3)
    else:
        shelf(78,140,110,2,-1)
        if room in ('shop','workshop'):shelf(454,138,106,2,1)
        else:
            for x in (451,510):plank(x,51,42,53,'#d4a464',-3)
    save('room_'+room)
new(100,100);shelf(10,90,80,2,1);save('shelf')
new(100,100)
for s in [-1,1]:
    shape([(50,54),(50+34*s,47),(50+44*s,85),(50,93)],'#87382e',2)
    shape([(50,52),(50+18*s,45),(50+32*s,46),(50+42*s,80),(50+17*s,81),(50,88)],'#f5d298',2,.09)
    for j in range(4):line([(50+s*6,56+6*j),(50+15*s,53+6*j),(50+s*(25+j*2),53+6*j)],'#a97754',1.4)
line([(51,82),(49,98)],'#b34d36',2.7)
save('journal')
new(160,156)
shape([(9,143),(25,119),(13,105),(42,105),(35,83),(66,93),(68,74),(96,85),(122,75),(114,99),(148,96),(126,116),(152,122),(135,148),(102,142),(67,151)],'#65603a',2.6,.18)
for x,y in [(48,130),(75,105),(106,127)]:blade(x,y,1.35)
save('bush')
new(160,156);cap(83,150,47);save('cap')
for id in ['library','inn','shop','workshop','empty']:
    new(212,182)
    shape([(24,172),(17,73),(115,26),(190,79),(185,173),(103,171)],'#ae7148',3,.08)
    for j in range(5):plank(24,92+j*15,162,16,wood,-2,4*sin(j),1.5)
    if id=='library':
        for j,c in enumerate(['#48716a','#b74e35','#7a4d50']):
            x=6+10*j
            plank(x,76-j*26,201-19*j,28,c,(-1)**j*6,-5,3)
            plank(x+13,82-j*26,171-20*j,15,'#eacf8b',(-1)**j*6,-5,1.6)
        shape([(139,35),(156,34),(152,65),(146,58),(137,66)],'#ab412e',2,.07)
    else:
        shape([(6,99),(39,64),(108,8),(157,36),(205,93),(140,86),(55,101)],{'shop':'#a14a39','inn':'#56686a','workshop':'#834236','empty':'#54503b'}[id],3,.11)
        line([(35,79),(115,58),(178,70)],ink,2)
        if id=='shop':
            for j in range(7):plank(21+j*24,83,25,25,'#edb566' if j%2 else '#c26044',-2)
        if id=='inn':blob(108,51,18,19,cream);blob(116,47,17,17,'#56686a')
        if id=='workshop':
            blob(108,54,21,21,'#c88646',2);blob(108,54,9,10,wood,2)
    pane(154,130,17)
    if id!='empty':
        shape([(77,176),(74,130),(82,109),(102,102),(126,108),(132,129),(131,175)],'#714030',3,.17)
        line([(95,112),(98,148),(96,173)],ink)
        blob(119,148,4,5,cream,1.7)
    else:
        pane(65,128,20);plank(37,112,136,14,wood,37)
    blade(32,176,1.5);blade(179,172,1.2)
    save(id)
# Title artwork is split at the animation joints. No words in the landscape.
new(640,360,'#f3d699')
blob(451,100,69,70,'#ffedb8')
for x,y in [(330,87),(536,54),(240,148)]:
    shape([(x-38,y),(x-21,y-4),(x-12,y-15),(x,y-16),(x+15,y-7),(x+37,y-5),(x+53,y+1)],'#fff0c2',0)
shape([(-40,180),(70,161),(158,181),(263,119),(344,171),(452,134),(530,150),(697,97),(685,374),(-30,384)],'#d7aa70',0)
save('sky')
new(640,360)
for x in range(-10,692,24):
    y=186+16*sin(x*.024)+8*sin(x*.11)
    blob(x,y,32,42+11*sin(x), '#9c985f')
shape([(-30,168),(65,188),(236,158),(405,227),(555,179),(680,176),(680,399),(-20,396)],'#777d50',0)
for x in range(-10,690,26):
    y=207+15*cos(x*.016)
    blob(x,y,27,20+16*sin(x),'#777d50')
shape([(-30,251),(90,237),(234,271),(356,241),(478,229),(676,232),(677,391),(-24,392)],'#b19b54',0)
shape([(-60,356),(246,291),(437,258),(524,264),(438,286),(206,372)],'#d7b774',0)
for x,y in [(275,269),(325,314),(488,301),(573,232),(32,292),(241,333),(405,312)]:blade(x,y)
save('hills')
new(640,360)
shape([(661,289),(572,268),(607,238),(592,135),(555,82),(456,57),(419,12),(472,35),(536,36),(512,-22),(571,-38),(593,59),(619,78),(647,34),(679,0)],'#795039',4,.105)
line([(552,67),(607,126),(624,212),(619,242)],'#51332a',4)
for j,(x,y,r) in enumerate([(632,80,59),(538,11,67),(432,-5,59),(479,2,55),(578,-3,73),(641,23,69)]):
    blob(x,y,r,r*.84,['#81442f','#ad5431','#c66b37'][j%3],3.4)
    blob(x-13,y+15,r*.26,r*.13,'#e3934e')
for x,y in [(614,240),(574,255),(640,227)]:
    blob(x,y,38,33,'#616638',3)
    blade(x-3,y,1.4)
save('bough')
new(640,360)
for x,y,s in [(20,366,58),(73,367,35),(548,373,52),(610,365,66),(647,342,45)]:
    blob(x,y,s,s*.8,'#565433',3)
    blade(x,y-20,1.8)
cap(596,333,31);cap(558,347,19);cap(61,345,18)
blade(83,345,1.6);blade(533,349,1.8);blade(399,335,1.45)
save('front')
new(66,105)
line([(32,0),(35,26),(31,56)],ink,2.5)
blob(32,61,13,12,'#edaa43',3)
blob(32,61,6,5,'#ffedb8',2)
shape([(28,73),(36,72),(36,84),(46,83),(45,92),(37,91),(37,100),(29,100)],'#e6a13b',2.6,.07)
shape([(29,47),(9,38),(3,45),(13,46),(7,55),(19,54),(34,50),(52,47),(58,34),(42,37)],'#be4b30',2.3,.11)
save('key')
# Letter forms are cut separately for individual placement, tilt and squash.
for name,outer,hole in [
('O',[(1,23),(6,7),(24,0),(45,2),(56,18),(54,47),(42,61),(18,64),(3,53)],[(21,22),(29,16),(37,21),(35,41),(27,47),(20,40)]),
('R',[(3,62),(1,6),(25,0),(45,3),(53,12),(53,27),(43,37),(58,56),(39,65),(24,43),(22,62)],[(21,16),(32,15),(36,21),(31,28),(21,29)]),
('D',[(4,63),(1,4),(26,0),(45,5),(55,17),(56,38),(47,56),(28,63)],[(22,18),(33,20),(37,31),(34,41),(24,46)]),
('E',[(5,63),(2,3),(49,1),(50,15),(22,19),(22,25),(43,24),(43,38),(23,39),(24,47),(52,45),(50,61)],[])]:
    new(76,84)
    def letter(p,dy,c,w):shape([(x+9,y+8+dy) for x,y in p],c,w,.24 if name=='O' else .12,dark)
    letter(outer,4,dark,10)
    letter(outer,0,'#fff6d7',8)
    if hole:letter(hole,0,dark,2)
    save('letter'+name)
# Feathered ambient light, drawn behind the HUD.
new(320,180,s=1)
for y in range(180):
    for x in range(320):
        k=min(1,((x-156)/210)**2+((y-86)/126)**2)
        im.putpixel((x,y),(48,29,43,round(87*k*k)))
save('shade')
new(30,26)
shape([(15,24),(5,16),(1,10),(3,4),(8,2),(14,6),(19,1),(26,3),(29,10),(24,17)],'#e75640',2.1,.24,dark)
line([(5,10),(6,7),(9,6)],'#ffbd8a',1.9)
save('heart')

