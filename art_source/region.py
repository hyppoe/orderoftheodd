"""Discarded Woods. Outline-first drawings in logical pixels, feet at centre bottom."""
from PIL import Image,ImageDraw,ImageFilter
from random import seed,choice,randint as r
from math import sin,cos,pi
seed(37)
ink='#34252a'; oak='#885035'; honey='#da9044'; light='#ffdb86'; cream='#f3d499'
red='#ac4434'; teal='#477571'; leaf='#77813e'; dark='#573835'
def new(w=100,h=100,bg=None):
    global a,d
    a=Image.new('RGBA',(w,h),bg)
    d=ImageDraw.Draw(a)
def save(id,n=5):
    out=Image.new('RGBA',a.size,ink)
    out.putalpha(a.getchannel('A').filter(ImageFilter.MaxFilter(n)))
    out.alpha_composite(a)
    out.save('assets/region/'+id+'.png')
def o(x,y,w,h,c,b=0):
    d.ellipse((x-w,y-h,x+w,y+h),c,ink,b)
def p(c,*pts,b=0):
    d.polygon(pts,c,ink,b)
def l(c,w,*pts):
    d.line(pts,c,w,joint='curve')
def box(x,y,w,h,c,b=2):
    d.rectangle((x,y,x+w,y+h),c,ink,b)
def wood(x,y,w,h,c=oak):
    box(x,y,w,h,c,3)
    for j in range(y+7,y+h-3,8):
        l(dark,1,(x+3,j),(x+w-3,j-2))
        if w<13:continue
        t=r(x+3,x+w-9)
        l(honey,1,(t,j+2),(t+4,j+2))
def plant(x,y):
    for i in range(5):
        dx,dy=r(-12,12),r(-20,-4)
        p(choice([leaf,'#545f39','#af9f4f']),(x,y),(x+dx-4,y+dy+3),(x+dx,y+dy),(x+dx+3,y+dy+5))
def glass(x,y,s=15):
    o(x,y,s,s,ink)
    o(x,y,s-3,s-3,light)
    l(oak,3,(x-s,y),(x+s,y))
    l(oak,3,(x,y-s),(x,y+s))
def door(x,y):
    o(x,y-36,23,25,ink)
    box(x-23,y-35,46,35,ink)
    o(x,y-36,19,20,oak)
    box(x-19,y-36,38,33,oak,0)
    for j in [-11,0,11]:
        l(dark,2,(x+j,y-50),(x+j+1,y-4))
    glass(x,y-38,9)
    o(x+13,y-18,4,4,light,1)
def books(x,y,w):
    wood(x,y,w,8)
    for j in range(x+4,x+w-8,8):
        h=r(14,24)
        box(j,y-h,8,h,choice([teal,red,oak,honey,'#877045']),1)
        l(cream,1,(j+1,y-h+4),(j+6,y-h+4))
def wheel(x,y,s):
    for j in range(10):
        v=pi*j/5
        l(ink,7,(x,y),(x+cos(v)*s,y+sin(v)*s))
    o(x,y,s-3,s-3,honey,3)
    o(x,y,s//2,s//2,dark,2)
    o(x,y,4,4,cream)
def bulb(x,y):
    box(x-7,y-8,14,19,honey)
    box(x-4,y-5,8,12,'#ffed9b',0)
    p(ink,(x-10,y-7),(x,y-15),(x+10,y-7))
def pennants(x,y,w):
    pts=[(x+i,y+17*sin(pi*i/w)) for i in range(0,w+1,2)]
    d.line(pts,ink,2)
    for i in range(5,len(pts)-8,9):
        X,Y=pts[i]
        p(choice([red,light,teal]),(X,Y),(X+13,Y),(X+6,Y+15),b=2)
# Each roof suggests a former use.
for id,wall,roof in [('library','#b87745','#446662'),('shop','#d6a157',red),('workshop','#97563b','#647470'),('inn','#c48754','#894336'),('empty','#766052','#50523d')]:
    new(212,182)
    wood(144,23,24,69)
    box(139,18,34,12,dark)
    p(wall,(25,84),(108,26),(186,81),(180,168),(39,173),b=4)
    for j in range(101,162,11):l(oak,2,(32,j),(179,j-3))
    for x in [38,173]:l(dark,7,(x,87),(x+2,168))
    if id=='library':
        for x,y,tilt,c in [(8,75,-7,teal),(17,48,6,red),(29,27,-4,leaf)]:
            p(c,(x,y),(202-x,y+tilt),(198-x,y+tilt+28),(x+4,y+28),b=3)
            p(cream,(x+21,y+5),(197-x,y+5+tilt),(193-x,y+tilt+21),(x+19,y+21),b=2)
            l(oak,1,(x+25,y+12),(185-x,y+12+tilt))
        p(red,(143,42),(157,41),(153,76),(146,68),(140,75),b=2)
        books(44,150,38)
    elif id=='workshop':
        p(roof,(11,62),(69,23),(88,40),(161,13),(202,78),(184,92),(13,99),b=4)
        for j in range(22,181,19):l('#889389',3,(j,63),(j+7,89))
        wheel(69,55,34);wheel(124,67,23);wheel(159,39,16)
        wheel(45,149,21)
    else:
        for j in [0,1,2]:
            y=16+j*19
            p(roof,(10+17*j,105-17*j),(28+17*j,75-10*j),(98,y//2),(175-15*j,53),(203-13*j,97-17*j),(125,91-17*j),(81,100-17*j),b=3)
        if id=='inn':
            glass(100,54,18)
            pennants(24,90,163)
        if id=='shop':
            for i in range(9):
                x=17+19*i
                p(cream if i%2 else red,(x+8,71),(x+24,71),(x+20,103),(x,103),b=2)
                o(x+10,102,10,7,cream if i%2 else red,2)
    for x in [61,151]:
        if x==61 and id in ('workshop','library'):continue
        glass(x,129,17)
        wood(x-20,146,41,7)
        if id=='empty':l(dark,9,(x-17,115),(x+17,140))
    door(106,174)
    if id=='empty':
        for y in (131,153):l(dark,12,(74,y+8),(134,y-6))
        for x in range(32,160,9):plant(x,172)
    else:bulb(134,117)
    for x in (24,38,170,188):plant(x,173)
    save(id)
new(358,222)
o(286,108,63,63,teal,5);o(288,108,37,39,(0,0,0,0),4)
p(teal,(99,185),(44,146),(25,84),(7,60),(49,54),(75,106),(124,118),b=4)
o(29,58,24,7,dark,3)
o(179,128,117,88,'#386160',4);o(171,117,105,77,'#79a196')
o(157,106,77,60,'#93b3a1')
o(176,52,83,16,teal,4);o(176,43,67,21,'#93b3a1',3)
o(176,19,18,13,honey,3)
for j in range(87,273,17):o(j,76+14*sin((j-85)/185*pi),6,5,cream,1)
l(dark,3,(239,64),(226,93),(244,105),(235,151),(260,173))
glass(117,138,21);glass(244,137,16)
door(179,209)
pennants(107,88,129)
for x in range(50,303,14):
    if abs(x-179)>33:plant(x,212)
save('kettle')
new(316,242)
o(158,156,115,78,'#302732',4)
o(159,155,80,75,'#181722',3)
for k in [-1,1]:
    for i in range(8):
        x=157+k*(24+i*13)
        path=[(x,9+r(0,45)),(x-k*29,78),(x+k*24,130),(x+k*8,182),(x+k*r(-17,21),229)]
        l(ink,21,*path);l(choice(['#503332','#674233','#493137']),14,*path);l('#945538',3,*[(u-4,v) for u,v in path])
for j in range(9):
    pts=[(r(61,108),r(100,211)),(r(118,187),r(134,217)),(r(207,266),r(99,224))]
    l(ink,13,*pts);l('#774333',7,*pts)
for x in (128,154,186):o(x,110+abs(x-155)//3,4,8,'#e97549')
save('roots')
for id in ['cross','notice','well','bell','arch','cap','cave','bush','reed','bench','spoon','branch']:
    new(160,156)
    if id=='cross':
        l(ink,19,(80,147),(72,91),(89,21));l(oak,12,(80,147),(72,91),(89,21))
        for x,y,k,c in [(83,37,1,honey),(72,67,-1,'#ba7551'),(81,94,1,teal)]:
            p(c,(x-57*k,y-10),(x+41*k,y-13),(x+62*k,y),(x+44*k,y+13),(x-57*k,y+12),b=3)
        o(87,16,9,8,light,2)
    if id=='notice':
        for x in [42,113]:wood(x,80,8,68)
        wood(26,65,106,60)
        for x,y in [(34,78),(80,72),(95,88),(57,84)]:
            box(x,y,24,30,cream)
            for j in (9,14,19):l(oak,2,(x+5,y+j),(x+18,y+j))
            o(x+10,y+3,2,2,red)
    if id in ['well','bell','arch']:
        for x in [35,121]:wood(x,37,10,109)
        if id=='well':
            o(81,129,57,22,'#615651',3)
            for x in range(30,136,18):box(x,113,17,26,'#998270')
            o(81,111,60,19,'#ae9d80',3);o(81,112,42,12,ink)
            l(honey,3,(80,56),(80,120))
        if id=='bell':
            o(82,127,56,21,oak,4)
            o(81,115,49,15,honey,3)
            o(81,89,12,13,red,3)
            p(honey,(43,88),(53,75),(56,53),(78,39),(102,47),(107,74),(119,87),b=4)
            l(light,5,(60,75),(66,56),(74,53))
            l(ink,4,(100,47),(88,61),(94,71),(85,86))
        p(red,(12,52),(71,13),(145,44),(137,55),(77,43),(23,62),b=4)
        if id=='arch':pennants(34,55,94)
    if id=='cap':
        p(cream,(49,144),(71,105),(65,53),(97,58),(89,102),(107,144),b=4)
        o(81,68,67,23,'#9a5945',3)
        for x in range(28,138,15):l(ink,2,(78,58),(x,81))
        p(red,(7,70),(24,32),(61,14),(92,17),(128,32),(151,65),(107,60),(71,67),(28,72),b=4)
        for x,y in [(34,46),(77,32),(105,49),(58,56)]:o(x,y,10,6,cream)
    if id=='cave':
        p('#605555',(8,141),(22,84),(77,47),(129,72),(151,145),b=4)
        o(80,121,32,26,ink)
    if id=='bush':
        for i in range(28):
            x,y=r(29,128),r(104,134)
            o(x,y,18,13,choice([leaf,'#484f36','#626939']),2)
            o(x-5,y-6,6,3,'#a29744')
    if id=='bench':
        for x in [42,106]:wood(x,116,11,32)
        wood(27,88,101,23);wood(21,116,115,15)
    if id=='reed':
        for j in range(8):
            x,y=r(50,105),r(97,129)
            l(leaf,3,(83,149),(x,y));o(x,y,3,8,oak)
    if id=='spoon':
        l(ink,16,(73,145),(96,54));l('#b8ab94',10,(73,145),(96,54))
        o(99,42,22,31,'#cfbd98',3);o(101,42,14,23,'#8d8176')
    if id=='branch':
        for pts in [[(16,136),(74,126),(108,95)],[(71,126),(129,139)],[(47,130),(38,111)]]:
            l(ink,12,*pts);l(oak,7,*pts)
    if id!='arch':plant(49,147);plant(112,149)
    save(id)
# Inhabitants
for id in ['wick','thimble','cham','pip','heel','folio','brass','moth']:
    new(68,76)
    for x in [25,42]:o(x,68,5,3,dark)
    if id=='wick':
        box(23,29,23,36,cream,3);o(34,29,13,5,light,2)
        l(ink,3,(34,28),(35,19))
        p('#ef7534',(34,24),(26,17),(39,4),(43,15),(40,23),b=2)
        o(35,17,3,5,light);o(23,36,3,9,light)
    if id=='thimble':
        o(34,52,20,15,'#99988b',2)
        p('#928775',(11,39),(19,12),(49,16),(58,40),b=3)
        for x in range(20,49,8):
            for y in [23,30]:o(x,y,2,2,dark)
        o(34,38,25,5,honey,2)
    if id=='cham':
        o(53,47,10,10,ink);o(54,47,6,6,(0,0,0,0))
        p('#8ec2b2',(10,35),(56,37),(48,63),(22,66),b=3)
        o(33,34,24,7,cream,2);o(33,34,20,4,oak)
        l(ink,2,(19,35),(25,43),(18,49))
    if id=='pip':
        o(34,45,18,22,honey,2);o(33,30,23,10,oak,3)
        l(ink,4,(33,24),(27,12));o(40,14,13,5,leaf,2)
    if id=='heel':
        p('#c66a4e',(17,12),(43,10),(41,45),(57,48),(60,62),(24,66),(16,54),b=3)
        box(13,12,34,12,cream)
        l(ink,2,(21,31),(34,27));o(51,55,6,6,honey)
    if id=='folio':
        o(33,55,11,11,teal)
        o(33,36,30,23,'#ddb681',3)
        books(19,18,29)
        for x in [25,42]:o(x,45,8,8,cream,2)
    if id=='brass':
        o(35,45,21,19,oak)
        wheel(34,32,25);box(16,37,37,19,honey)
    if id=='moth':
        for x in [16,51]:
            o(x,33,12,21,'#a85843',2);o(x,32,6,8,light);o(x,55,11,9,honey,2)
        o(34,44,14,21,'#edcd8a',2)
        for k in [-1,1]:l(ink,2,(34,24),(34+k*9,14),(34+k*14,12))
    for x in [27,41]:o(x,46,2,3,ink)
    l(ink,2,(32,53),(35,54),(37,52))
    save(id)
for id in ['journal','lamp','bed','junk','map','button','toad','bellcap','smallcap','key','stopper','jar','bottle','seat','shelf','flask']:
    new(96,88)
    if id=='journal':
        p(cream,(13,53),(41,50),(48,54),(78,46),(87,76),(50,82),(8,78),b=3)
        for x in [18,54]:
            for y in [60,65,70]:l(oak,2,(x,y),(x+19,y-2))
        l(red,3,(47,53),(48,84))
    if id=='lamp':
        wood(44,31,7,51);bulb(48,30)
    if id=='bed':
        wood(8,34,81,50)
        box(12,36,72,38,cream)
        o(30,43,14,6,'#fff2c4')
        box(40,34,43,46,red)
        for j in (50,59,68):l(honey,3,(j,37),(j+4,78))
    if id=='junk':
        wood(15,54,67,26)
        wheel(31,43,19);wheel(62,61,17);wheel(58,24,11)
    if id=='map':
        box(12,24,71,56,cream,4)
        l(teal,5,(21,34),(54,45),(33,59),(64,67));o(60,38,6,6,red)
    if id in ['button','seat']:
        o(48,69,26,12,oak,3);o(48,63,26,12,red,3)
        for x in [42,54]:
            for y in [60,66]:o(x,y,3,2,ink)
    if id in ['toad','bellcap','smallcap']:
        n=['smallcap','bellcap','toad'].index(id)+1
        height=72-n*12
        box(40,height,14,n*12+7,cream,3)
        o(47,height,14+n*5,10+n*2,red,3)
        for j in range(n):o(47+(j-(n-1)/2)*12,height-4,4,4,light)
    if id=='key':
        l(ink,11,(22,76),(62,50));l(honey,6,(22,76),(62,50))
        o(63,49,13,13,honey,3);o(63,49,7,7,ink)
        for x in [24,33]:l(honey,4,(x,74),(x+6,81))
    if id=='stopper':
        p(honey,(30,51),(64,45),(62,74),(40,81),b=3)
        o(47,49,18,6,cream,2)
        for j in range(6):o(r(43,59),r(58,70),1,1,oak)
    if id in ['jar','bottle','flask']:
        c={'jar':teal,'bottle':red,'flask':'#8c744b'}[id]
        box(39,33,18,31,c)
        o(48,64,19,17,c,3)
        box(38,29,20,9,honey);o(40,56,4,2,light)
    if id=='shelf':
        wood(4,7,88,76)
        for y in [35,69]:books(8,y,80)
    save(id)
for j,id in enumerate(['library','shop','inn','workshop','kettle']):
    new(640,360,'#241c24')
    wall=['#724239','#704932','#7a4137','#454643','#41635e'][j]
    p(wall,(43,122),(81,24),(544,15),(603,110),(584,300),(55,321),b=6)
    for x in range(80,580,21):l(dark,3,(x,37),(x+3,142))
    for y in range(130,318,15):
        box(52,y,533,16,choice(['#95613f','#86563a','#8e5940']),1)
        for x in range(60+r(0,80),580,109):
            l(dark,2,(x,y),(x+3,y+15))
            l('#ba8053',1,(max(x-27,55),y+7),(x-6,y+6))
    for x in [69,221,414,562]:
        wood(x,35,14,103,dark)
        bulb(x+8,95)
    wood(72,26,502,15)
    glass(320,78,33)
    for w,c in [(153,ink),(148,[teal,leaf,red,'#6c5940','#975437'][j]),(134,cream),(129,wall)]:
        o(320,231,w,w//3,c)
    for i in range(16):
        t=i*pi/8
        o(320+103*cos(t),231+30*sin(t),5,3,honey)
    for x in [89,436]:
        wood(x,127,113,14)
        if j==0:
            books(x,90,115);books(x,122,115)
        elif j==3:
            wheel(x+38,85,32);wheel(x+85,110,17)
        elif j==2:
            box(x+13,55,88,62,dark)
            o(x+57,85,19,19,light);o(x+65,79,17,17,dark)
        else:
            for i in range(4):
                X=x+16+i*25
                box(X-6,91,12,27,teal);o(X,115,11,12,choice([leaf,red,honey]),2)
        plant(x+13,146)
    # Evidence of who lives here. Keep the exit and walking lanes clear.
    if id=='kettle':
        for k in [-1,1]:
            for i in range(8):
                x=320+k*(85+i*22)
                l('#284747',6,(x,42),(x+k*11,83),(x,123))
        for i in range(7):
            x=210+i*33
            y=52+12*sin(i)
            l(ink,2,(x,28),(x,y))
            p(cream,(x-7,y),(x+6,y),(x+8,y+17),(x-8,y+17),b=2)
            o(x,y+9,3,3,leaf)
        for x in [98,540]:
            o(x,295,32,11,ink,2);o(x,293,28,8,teal,2)
            o(x+18,275,11,10,cream,3)
            p('#a7c6a2',(x-20,268),(x+16,267),(x+12,291),(x-13,291),b=2)
            o(x,268,19,6,dark,3)
        l(oak,4,(374,30),(389,45),(381,53),(387,71))
    elif id=='shop':
        pennants(90,35,456)
        for x in [215,390]:
            l(ink,2,(x,39),(x,73))
            wood(x-20,70,41,22)
            o(x,81,5,5,light,2)
        for x in [99,534]:
            wood(x-28,256,59,36)
            for i in range(4):
                o(x-16+i*11,251-r(0,7),8,10,choice([cream,teal,red,leaf]),2)
            l(honey,3,(x-26,259),(x+26,290))
    elif id=='library':
        l(honey,3,(246,34),(255,121),(247,212))
        for x,y in [(105,289),(526,280),(480,294)]:
            for i in range(4):
                t=x+r(-5,5)
                box(t-21,y-i*9,42,10,choice([teal,red,leaf]),2)
                box(t-15,y-i*9+3,33,4,cream,0)
        for x in [258,368]:
            box(x,53,25,57,cream,2)
            l(red,2,(x+4,64),(x+20,64))
            for j in range(5):l(dark,1,(x+5,73+j*5),(x+r(13,21),73+j*5))
    elif id=='inn':
        for x in (89,258,380,543):
            p('#893635',(x-14,43),(x+15,43),(x+6,87),(x+13,132),(x-10,129),(x-4,84),b=2)
            l(honey,3,(x-8,86),(x+7,86))
        wood(393,143,119,20)
        for j in range(5):
            x=403+j*24
            l(ink,3,(x,151),(x,170));o(x,154,5,5,honey,2)
        pennants(70,37,490)
    else:
        for x,y in [(190,292),(122,279),(525,272)]:
            wheel(x,y,21)
        for x in [261,375]:
            for j in range(5):o(x,49+j*10,5,8,ink,2);o(x,49+j*10,3,5,oak)
            wheel(x,113,21)
        for x in (120,476):
            l(ink,14,(x,23),(x,65),(x+35,65))
            l(honey,7,(x,23),(x,65),(x+35,65))
    wood(284,309,72,25)
    a.save('assets/region/room_'+id+'.png')

# Major footpaths, with thinner desire lines between them.
import json
routes=[
[(612,30),(649,-196),(503,-355),(540,-488),(760,-668),(725,-834),(610,-1050)],
[(-350,-475),(-85,-433),(128,-554),(540,-488)],
[(-350,-475),(-477,-799),(-390,-1100),(-171,-1202),(236,-1040),(610,-1050)],
[(610,-1050),(998,-1106),(1290,-978),(1630,-1125),(1830,-1240),(2110,-1350)],
[(610,-1050),(630,-1350),(418,-1580),(529,-1800),(322,-2030)],
[(-390,-1100),(-490,-1470),(-235,-1711),(145,-1650),(418,-1580)],
[(540,-488),(930,-375),(1170,-540),(1290,-978)],
[(1170,-540),(1310,-316),(1782,-296),(1920,-669),(1802,-977),(1830,-1240)],
[(2110,-1350),(1932,-1524),(1990,-1710),(2270,-1818),(2570,-1620),(2500,-1380),(2110,-1350)],
[(2110,-1350),(2180,-1060),(2520,-1025),(2650,-1190),(2500,-1380)],
[(2110,-1350),(2260,-1570),(2270,-1818)],
[(145,-1650),(73,-1370),(236,-1040)]]
secret=[[(-85,-433),(10,-782),(236,-1040)],[(998,-1106),(1110,-1290),(1070,-1490)], [(-477,-799),(-704,-850)]]
new(4100,2400,'#727443')
def xy(x,y):return x+900,y+2400
def patch(x,y,w,h,c,f=.13):
    X,Y=xy(x,y)
    pts=[]
    for i in range(36):
        t=i*pi/18
        b=1+r(-100,100)*f*.01
        pts.append((X+cos(t)*w*b,Y+sin(t)*h*b))
    d.polygon(pts,c)
zones=[(-330,-1190,621,548,['#7d6448','#96674c','#856051','#955b42']),(345,-2190,1050,728,['#433e39','#4c4141','#563f3e','#3e4036']),(2330,-1360,722,695,['#909044','#96934f','#94843d','#a7924c']),(1510,-540,475,424,['#597047','#63764a','#737f4e','#57704b'])]
for i in range(4400):
    x,y=r(-900,3200),r(-2400,0)
    colors=['#7c7e44','#686d3f','#858049','#78723e']
    for X,Y,w,h,options in zones:
        if ((x-X)/w)**2+((y-Y)/h)**2<1:colors=options
    patch(x,y,r(34,115),r(22,64),choice(colors),.24)
mask=Image.new('L',a.size)
md=ImageDraw.Draw(mask)
for idx,route in enumerate(routes+secret):
    hidden=idx>=len(routes)
    md.line([xy(*v) for v in route],255,115 if hidden else 255,joint='curve')
    for (x,y),(X,Y) in zip(route,route[1:]):
        n=int(((x-X)**2+(y-Y)**2)**.5/5)
        for j in range(n):
            u=j/n
            A,B=x+(X-x)*u,y+(Y-y)*u
            width=(13 if hidden else 39)+5*cos(A*.033+B*.02)
            shade=choice(['#907047','#856145']) if B<-1620 and A<1100 else choice(['#b38b52','#c2985c','#b68954'])
            patch(A,B,width,width*.84,shade,.26)
for X,Y,w,h in [(-310,-495,282,199),(-390,-1100,359,259),(610,-1050,265,205),(1520,-540,459,317),(2200,-1340,758,674),(332,-2010,286,229),(1070,-1490,141,102)]:
    md.ellipse((*xy(X-w,Y-h),*xy(X+w,Y+h)),255)
for i in range(16400):
    x,y=r(-899,3199),r(-2399,-1)
    X,Y=xy(x,y)
    R,G,B,A=a.getpixel((X,Y))
    c=tuple(v+r(-2,2)+choice([-14,12]) for v in (R,G,B))
    if i%4==0 and R<157:
        p(c,(X-7,Y-5),(X,Y),(X+1,Y-8),(X+3,Y),(X+7,Y-5),(X+3,Y+3),(X,Y+3))
    else:patch(x,y,r(2,9),r(1,4),c)
# Pond with island and a ribbon of lighter shallows.
for w,c in [(263,'#534c38'),(256,'#b49e67'),(247,'#93b4a0'),(234,'#569091'),(213,'#416f7a')]:
    patch(1520,-565,w,w*.64,c,.022)
patch(1403,-565,138,46,'#7cb4a0',.1)
for i in range(120):
    x,y=r(-237,237),r(-145,145)
    if x*x+2.5*y*y<216**2:patch(1520+x,-565+y,r(4,19),r(1,3),choice(['#8bb9ac','#a9c9b3','#568685']))
for w,c in [(84,'#daf0b6'),(77,'#a9834b'),(68,'#969349')]:patch(1520,-565,w,w*.74,c,.06)
a.save('assets/region/ground.png')
trees=[]
for y in range(-2390,8,82):
    for x in range(-860,3170,91):
        X,Y=x+r(-18,18),y+r(-16,16)
        if -2399<Y<0 and mask.getpixel(xy(X,Y))==0:
            trees.append([X,Y,choice([3,3,0] if Y<-1580 and X<1200 else [0,1,1,2,3])])
with open('resources/region/terrain.gd','w') as file:
    file.write('extends RefCounted\nconst TREES = [\n'+',\n'.join(str(t) for t in trees)+'\n]\n')
