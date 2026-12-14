"""Five layers of original filtered noise and pitched wooden taps."""
import wave,math,random,array
random.seed(33)
for terrain in ['forest','pond','room','town','roots']:
    rate=16000
    n=rate*9
    data=[0.0]*n
    air=0
    for i in range(n):
        t=i/rate
        air+=.085*(random.uniform(-1,1)-air)
        data[i]=air*(.22+.11*math.sin(t*2.1))
        if terrain=='roots':data[i]+=.14*math.sin(2*math.pi*53*t+math.sin(t*1.4)*4)*(.48+.32*math.sin(t*2.1))
    for j in range({'forest':8,'pond':44,'room':6,'town':18,'roots':9}[terrain]):
        start=random.randrange(n)
        f=random.choice({'forest':[1280,1560,2110],'pond':[430,630,820],'room':[102,131,179],'town':[266,330,398,790],'roots':[73,115,121]}[terrain])
        dur=random.uniform(.1,.36)
        for i in range(int(dur*rate)):
            t=i/rate
            u=t/dur
            bend={'forest':.12,'pond':.55,'room':-.08,'town':.03,'roots':-.21}[terrain]
            v=math.sin(math.tau*f*t*(1+bend*u))
            data[(start+i)%n]+=v*math.sin(math.pi*u)*(1-u)*.17
    with wave.open('assets/region/'+terrain+'.wav','wb') as w:
        w.setparams((1,2,rate,0,'NONE',''))
        w.writeframes(array.array('h',[int(25500*x) for x in data]).tobytes())
