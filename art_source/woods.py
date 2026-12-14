from PIL import Image,ImageDraw,ImageFilter
from random import seed,randint as r,choice
from math import sin,cos
seed(71)
ink='#38282a'
def start(w=80,h=80,c=None):
    global a,d
    a=Image.new('RGBA',(w,h),c)
    d=ImageDraw.Draw(a)
def save(name,folder='forest',n=5):
    out=Image.new('RGBA',a.size,ink)
    out.putalpha(a.getchannel('A').filter(ImageFilter.MaxFilter(n)))
    out.alpha_composite(a)
    out.save(f'assets/environment/{folder}/{name}.png')
def blob(x,y,w,h,c,noise=.1):
    pts=[]
    for i in range(36):
        t=i*6.283/36
        f=1+r(-100,100)*noise*.01
        pts.append((x+cos(t)*w*f,y+sin(t)*h*f))
    d.polygon(pts,c)
def grass(x,y,c):
    d.polygon([(x-5,y-5),(x-1,y-2),(x,y-8),(x+1,y-1),(x+6,y-5),(x+2,y+1),(x-2,y)],c)
start(1120,720,'#777843')
for _ in range(240):
    x,y=r(0,1120),r(0,720)
    blob(x,y,r(22,86),r(12,39),choice(['#89864b','#868347','#696e42','#73743e']),.25)
for k in range(2):
    for i in range(0,1120,4):
        x,y=(i,362+sin(i*.013)*34+sin(i*.027)*12) if not k else (612+sin(i*.013)*68,i)
        blob(x,y,r(39,53),r(25,39),'#aa8852',.21)
        blob(x,y,r(25,40),r(16,30),'#bf995f',.18)
for _ in range(1800):
    x,y=r(0,1119),r(0,719)
    if a.getpixel((x,y))[0]>150:
        blob(x,y,r(1,5),r(1,2),choice(['#a37c4e','#cfa66c']))
    elif r(0,4)==1:
        grass(x,y,choice(['#555b34','#a8a052']))
    else:blob(x,y,r(2,9),r(1,3),choice(['#9a9149','#696c40']))
a.save('assets/environment/forest/earth.png')
for i,(deep,mid,tip) in enumerate([('#36483b','#526039','#848034'),('#464732','#787337','#a49742'),('#493832','#965134','#c57a3e'),('#2e3d35','#405540','#607044')]):
    start(160,184)
    d.polygon([(39,175),(57,157),(70,119),(50,68),(69,65),(84,95),(112,57),(124,68),(98,114),(91,144),(97,162),(121,177),(85,172),(77,180),(69,170)],'#654130')
    d.polygon([(44,173),(66,150),(75,120),(65,87),(85,113),(73,158)],'#9f633c')
    for j in range(4):
        x=r(73,94)
        d.line([(x-4,116),(x-9,143),(x-8,163)],'#472f2c',2)
    blob(81,134,7,10,ink)
    blob(83,138,4,5,'#825037')
    for x,y,w in [(47,78,36),(111,76,38),(81,49,46)]:
        for j in range(9):
            t=j*.698
            X,Y=x+cos(t)*w*.58,y+sin(t)*w*.51
            blob(X,Y,22,22,ink,.06)
            blob(X,Y,20,20,deep,.07)
            blob(X-3,Y-6,17,14,mid)
        blob(x,y-4,w*.85,w*.7,mid)
        for _ in range(16):
            X,Y=x+r(-22,20),y+r(-24,6)
            blob(X,Y,r(3,10),r(2,6),tip,.18)
    for x in (25,36,116,124):
        d.line([(x,90),(x-3,109),(x+2,r(116,138))],deep,3)
    grass(58,169,tip)
    save('oak'+str(i))
for i in range(4):
    start(80,48)
    for _ in range(14):
        x,y=r(10,68),r(22,39)
        grass(x,y,choice(['#4b5735','#5b6235','#9c903d']))
    if i==0:
        for x,y,s in [(24,19,12),(54,27,8),(40,11,9)]:
            d.line((x,y,x+3,y+14), '#ecd193',6)
            blob(x,y,s,7,ink)
            blob(x,y-2,s-1,6,'#ba5032')
            blob(x-3,y-4,2,1,'#ffcf89')
    if i==1:
        for x,y in [(16,24),(34,14),(47,29),(62,16)]:
            d.line((x,y,x-2,y+12),'#4f532f',2)
            blob(x,y,5,4,'#f8d786',.35)
            blob(x,y,2,2,'#c97933')
    if i==2:
        d.polygon([(6,18),(52,9),(66,32),(14,40)],'#815033')
        for y in [23,30]:d.line((10,y,54,y-8),'#522f24',2)
        for s,c in [(13,ink),(11,'#d89c59'),(7,'#975e39'),(5,'#ce9451'),(2,ink)]:blob(61,22,s,s+2,c)
        grass(27,17,'#89813c')
    save('patch'+str(i),n=3)
for name in ['sign','book','rock','clock','door']:
    start()
    if name=='sign':
        d.polygon([(34,74),(32,14),(43,12),(44,73)],'#815031')
        d.polygon([(5,27),(54,20),(75,33),(60,46),(8,51)],ink)
        d.polygon([(7,29),(53,22),(72,33),(58,44),(10,49)],'#d19250')
        d.line((19,38,54,34),ink,4)
        d.line([(44,29),(55,34),(46,41)],ink,4)
        blob(13,34,2,2,ink)
    if name=='book':
        d.polygon([(19,51),(60,51),(66,71),(47,74),(22,71)],'#854935')
        for x in [24,36,49]:d.line((x,55,x-2,69),'#572f28',2)
        d.polygon([(5,54),(17,34),(63,34),(74,55),(38,63)],'#8e3c29')
        for k in [-1,1]:
            def p(x,y):return (39+k*x,y)
            d.polygon([p(0,36),p(9,31),p(23,30),p(32,51),p(14,52),p(0,57)],'#f5dda9')
            for y in range(37,50,4):d.line([p(4,y+2),p(12,y-1),p(y//2+1,y-2)],'#ad8860',2)
        d.line((39,37,39,56),ink,2)
        d.line((47,54,51,64),'#e65339',4)
    if name=='rock':
        d.polygon([(7,68),(11,52),(25,38),(54,36),(71,55),(73,70),(43,75)],'#60595a')
        d.polygon([(7,65),(13,51),(25,38),(52,36),(61,55),(54,68),(32,71)],'#918785')
        d.polygon([(13,52),(25,38),(52,36),(46,45)],'#bfb094')
        d.line((26,55,33,58),ink,3)
        d.line((44,58,51,54),ink,3)
        grass(49,40,'#848338')
    if name=='clock':
        for x in (23,57):
            blob(x,27,12,9,'#ae4932')
            d.line((x,56,x+3,73),ink,5)
        for s,c in [(25,ink),(23,'#be5034'),(19,ink),(17,'#f8d68d')]:blob(40,48,s,s,c,.03)
        d.line([(32,39),(40,48),(50,42)],ink,3)
        d.line([(46,31),(41,39),(49,49),(45,55),(48,64)],'#744230',2)
        blob(40,48,3,3,ink)
    if name=='door':
        for w,c in [(28,'#604136'),(23,ink),(20,'#a45137')]:
            blob(40,39,w,w+4,c,.04)
            d.rectangle((40-w,39,40+w,74),c)
        for x in (29,40,51):d.line((x,21+abs(x-40)//2,x+1,72),'#6f382b',2)
        blob(51,52,5,5,ink)
        blob(50,51,4,4,'#ffca61')
        blob(39,33,8,8,ink)
        blob(39,33,5,5,'#ffda75')
        grass(21,16,'#a39548')
    save(name,'props')
