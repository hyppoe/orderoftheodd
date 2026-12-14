"""Original pose and prop drawings for the training grove. Run from project root."""
from PIL import Image,ImageDraw,ImageFilter
ink='#302126'
pale='#ffe3a3'
def start():
    global page,d
    page=Image.new('RGBA',(80,80))
    d=ImageDraw.Draw(page)
def oval(x,y,w,h,c):
    d.ellipse((x-w,y-h,x+w,y+h),c)
def line(pts,c=ink,w=2):
    d.line(pts,c,w,joint='curve')
def poly(pts,c):
    d.polygon(pts,c)
def finish():
    a=Image.new('RGBA',page.size,ink)
    a.putalpha(page.getchannel('A').filter(ImageFilter.MaxFilter(5)))
    a.alpha_composite(page)
    return a
def save(name):
    finish().save('assets/combat/'+name+'.png')
def eyes(y,spread):
    for k in (-1,1):
        x=40+k*spread
        if pose>=5:
            line([(x-3,y-3),(x+3,y+3)])
            line([(x-3,y+3),(x+3,y-3)])
        elif pose==3:
            line([(x-4*k,y+1),(x+4*k,y-3)],ink,3)
        else:
            oval(x,y,2,3,ink)
            oval(x+1,y-2,0,0,pale)
for mob in ['grub','spore','stump','dummy']:
    sheet=Image.new('RGBA',(560,80))
    for pose in range(7):
        start()
        step=[0,3,-3,0,0,0,0][pose]
        dip=[0,-2,-1,3,-5,1,5][pose]
        for k in [-1,1]:
            x=40+k*(8+step+(6 if mob=='stump' else 0))
            oval(x,65-max(k*step,0),5,3,'#684332')
        if mob=='grub':
            y=49+dip
            oval(39,y+2,20,14,'#824434')
            oval(40,y-1,18,14,'#c07643')
            for x,j in [(23,0),(30,-10),(33,-13),(50,-11),(58,1)]:
                oval(x,y+j,4,3,'#794333')
                oval(x,y+j-2,2,1,'#a35b34')
            line([(38,y-12),(34,y-21),(39,y-23)],ink,2)
            oval(40,y-23,3,2,'#a7a24e')
            eyes(y-7,8)
            h=11 if pose==4 else (3 if pose==3 else 7)
            oval(41,y+6,14,h,ink)
            oval(42,y+6+h//2,7,h//3,'#ce6254')
            for x in (31,37,48):
                poly([(x,y+7-h),(x+4,y+6-h),(x+2,y+11-h)],pale)
        if mob=='spore':
            y=45+dip
            for k in [-1,1]:
                oval(40+14*k,y+9,4,6,'#9c884f')
            oval(40,y+5,13,13,'#bd975a')
            oval(40,y+2,12,12,'#f3d98e')
            eyes(y+3,6)
            oval(40,y+8,4 if pose==4 else 2,4 if pose==4 else 1,ink)
            oval(39,y-8,24,6,ink)
            oval(39,y-8,21,4,'#efa45b')
            poly([(14,y-8),(21,y-23),(40,y-30),(48,y-34),(56,y-20),(65,y-11),(55,y-9),(37,y-12),(21,y-7)],'#a53635')
            poly([(18,y-12),(24,y-23),(46,y-31),(52,y-20),(37,y-19)],'#d45b37')
            for x,j,r in [(27,-18,4),(43,-26,3),(52,-16,3),(36,-17,2)]:
                oval(x,y+j,r,r-1,pale)
        if mob=='stump':
            y=33+dip
            for k in [-1,1]:
                x=40+k*29
                b=y+(-13 if pose==3 else (23 if pose==4 else 14+k*step))
                line([(40+k*18,y+6),(x,b)],ink,11)
                oval(x,b,8,9,'#925437')
                line([(x-4,b+3),(x+4,b+2)],'#60362e')
            poly([(16,y-9),(64,y-8),(60,y+13),(68,y+28),(52,y+25),(42,y+31),(27,y+26),(12,y+27),(20,y+13)],'#7d422c')
            poly([(20,y-8),(53,y-9),(54,y+19),(43,y+24),(24,y+19)],'#ad6738')
            for x in (22,28,48,54,59):
                line([(x,y-4),(x-2,y+8),(x+1,y+20)],'#87442e')
            for w,c in [(25,ink),(23,'#e5a459'),(17,'#975132'),(14,'#e5a459'),(8,'#975132'),(5,'#e5a459')]:
                oval(40,y-9,w,w//3,c)
            for x,j in [(17,-10),(24,-14),(30,-13),(57,-6)]:oval(x,y+j,6,4,'#858837')
            eyes(y+8,9)
            line([(24,y+1),(36,y+6)],ink,4)
            line([(44,y+6),(55,y+1)],ink,4)
            line([(34,y+18),(38,y+15),(46,y+17)])
        if mob=='dummy':
            line([(39,27),(41,67)],'#835031',9)
            line([(13,47),(65,40)],'#a66836',6)
            for k in [-1,1]:
                for i in range(4):line([(40+20*k,43),(40+(25+i)*k,36+i*4)],pale,2)
            for w,c in [(18,ink),(16,'#d09851'),(12,'#a43f2d'),(8,pale),(4,'#b3442f')]:oval(40,44,w,w,c)
            poly([(27,24),(26,9),(49,12),(53,24)],'#dfac65')
            eyes(18,6)
        sheet.paste(finish(),(pose*80,0))
    sheet.save('assets/combat/'+mob+'.png')
start()
poly([(31,68),(37,20),(43,21),(41,68)],'#915035')
poly([(8,22),(51,19),(72,32),(52,45),(9,47)],'#d4a459')
line([(22,35),(55,32)],ink,4)
line([(45,26),(56,32),(46,40)],ink,4)
poly([(29,45),(44,44),(48,54),(39,52),(32,61)],'#b94439')
save('way')
start()
oval(55,47,15,12,ink)
oval(56,47,11,8,'#75753f')
poly([(14,32),(22,61),(30,66),(47,65),(54,59),(57,31)],'#c5a378')
oval(35,32,22,7,ink)
oval(35,32,19,5,'#664538')
line([(29,37),(34,46),(29,54),(33,61)])
for x,y in [(26,26),(39,19),(50,28)]:
    line([(35,34),(x,y)],'#506033',3)
    oval(x,y,6,4,'#e89541')
    oval(x,y,2,2,'#87392d')
save('cup')
start()
poly([(39,54),(25,42),(24,34),(28,29),(35,29),(40,34),(45,28),(53,30),(56,37),(53,43)],'#902f36')
poly([(27,39),(28,32),(35,30),(40,36),(46,30),(53,33),(52,40),(39,50)],'#de5843')
line([(30,36),(32,33),(35,34)],pale,2)
save('heart')
