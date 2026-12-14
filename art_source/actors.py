from PIL import Image, ImageDraw,ImageFilter
from math import sin,cos,pi
ink='#281f22'
def pose(wet,view,state,i):
    t=i*pi/4
    run=state==2
    stride=sin(t)*(state in (1,2))
    step=abs(stride)
    side=view in (1,3,4)
    back=view in (2,4)
    a=Image.new('RGBA',(64,64))
    d=ImageDraw.Draw(a)
    def oval(x,y,w,h,c):
        x,y=round(x+32),round(56+y)
        d.ellipse((x-w,y-h,x+w,y+h),c)
    def poly(points,c):
        d.polygon([(round(32+x),round(56+y)) for x,y in points],c)
    if not wet:
        y=-13-round(step*(5 if run else 3)+cos(t)*(state==0))
        lean=(4 if run else 2)*side*(state!=0)
        for k in [-1,1]:
            x=k*(6+stride*(6 if run else 4)*side)
            foot=-2-max(0,k*stride)*5-step*run*2
            poly([(k*3,y),(k*7,y),(x+2,foot),(x-2,foot)],ink)
            oval(x+side+k,foot,3,2,"#453337")
            oval(k*10-k*stride*4+lean,y+1-step*3,2,3,"#55403b")
        oval(lean,y,8,6,'#55413a')
        oval(lean+2,y-2,6,4,ink)
        def bag(points,c):
            poly([(x+lean+round(sin(t)*1.5)-v*lean*.12,y+v+x*(.045+sin(t-.7)*.11)) for x,v in points],c)
        bag([(-15,1),(-13,-11),(-16,-20),(-13,-28),(6,-30),(14,-26),(13,-12),(15,0),(10,-2),(7,1),(1,-1),(-3,2),(-6,-2),(-11,1)],'#bd804e')
        fold=-8+side*5
        bag([(fold,0),(fold-1,-15),(-12,-26),(6,-28),(13,-25),(11,-12),(13,-3),(9,-4),(6,-1),(1,-3),(-3,0),(-6,-4)],'#e5ac66')
        bag([(-12,-26),(6,-29),(13,-26),(fold+1,-22)],'#f8cb86')
        for points in [[(-14,-21),(fold,-14),(-12,-9),(fold-2,-14)],[(fold,-2),(fold+1,-13),(fold+2,-6)],[(12,-4),(9,-10),(11,-8)],[(-11,-25),(fold,-21),(3,-23),(fold,-20)]]:
            bag(points,'#946041')
        if not back:
            for x,r in [(0+side*4,3),(10+side,2)]:
                if view==1 and x>8:continue
                bag([(x+cos(j*.63)*r,-13+sin(j*.63)*(r+1)) for j in range(10)],ink)
        else:bag([(-4,-19),(7,-7),(1,-15)],'#bd804e')
    else:
        f=i/7 if state==3 else float(run)
        hop=max(0,sin((i-1)*pi/5)) if state==4 else 0
        if state==4:f=1
        u=1-f
        sway=sin(t)*u
        h=round(20*u+6+sway*2+step*2+hop*9)
        x=round(side*(2+f*8)+sway)
        y=-h-hop*6
        dark,water,lit='#397278','#69b7b0','#cff0c5'
        for k in [-1,1]:
            foot=k*(6+stride*4*side)
            v=-3-max(0,k*stride)*4-hop*7
            oval(foot,v,4,2,dark)
            poly([(k*7,-h*.7),(0,-h*.6),(foot-3,v),(foot+3,v)],dark)
            oval(k*(11+sway)+x*.5,-h*.6+k*stride*3-hop*4,3,round(2+u*4),water)
        oval(0,-h*.55,9,round(h*.43),dark)
        oval(x,y,round(10-2*f),round(10-5*f+sway),water)
        oval(x-2,y+4*u,8,round(6+3*u),water)
        if f>0:
            length=round(7+13*f+sin(t)*2)
            oval(-2,-4-hop*5,length,4,dark)
            poly([(-length,-4-hop*5),(x-5,y-3),(x+6,y),(x+7,-5-hop*6)],water)
            oval(-length+2,-5-hop*5,4,2,water)
            if f>.6:
                oval(-length-6,-7-hop*4+sin(t)*3,2,1,water)
                oval(-14,-12-hop*5,1,1,lit)
        else:
            oval(-10,-27+3*cos(t),3,2,water)
            if i in (2,3,4):oval(13,-5,1,1,water)
        oval(x-4,y-6+f*3,3,1,lit)
        oval(x-7,y-3+f*2,1,1,lit)
        if not back:
            oval(x-3+side*5,y+1,1,2,ink)
            if view!=1:oval(x+4+side*2,y+1,1,2,ink)
    out=Image.new("RGBA",a.size,ink)
    out.putalpha(a.getchannel('A').filter(ImageFilter.MaxFilter(5)))
    out.alpha_composite(a)
    return out
for wet,name in enumerate(['nobody','puddle']):
    sheet=Image.new('RGBA',(512,64*5*(5 if wet else 3)))
    for row in range(sheet.height//64):
        for i in range(8):sheet.paste(pose(wet,row%5,row//5,i),(64*i,row*64))
    sheet.save(f'assets/characters/{name}/motion.png')
    samples=[(0,0,0),(3,1,2),(1,2,3)] if not wet else [(0,0,0),(3,3,2),(3,3,4),(1,3,7),(1,2,3),(1,4,4),(3,3,3),(0,0,2)]
    study=Image.new('RGB',(len(samples)*64,64),'#d4bd8a')
    for j,s in enumerate(samples):
        p=pose(wet,*s)
        study.paste(p,(j*64,0),p)
    study.resize((study.width*3,192),0).save('assets/characters/studies/'+name+'.png')
