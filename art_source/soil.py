from math import sin,pi,exp
from random import random,seed
import wave,array
seed(420)
rate=22050
def clip(name,length,events):
    samples=[0.0]*int(length*rate)
    for start,duration,f,h,gain,grain in events:
        phase=low=0
        for j in range(int(rate*duration)):
            t=j/rate
            u=t/duration
            phase+=2*pi*(f+(h-f)*u+sin(t*44)*f*.025)/rate
            low=.88*low+.12*(random()*2-1)
            samples[(int(rate*start)+j)%len(samples)]+=gain*min(t*63,1)*exp(-3*u)*(1-u)*(sin(phase)*(1-grain)+low*grain*3)
    with wave.open('assets/roots/'+name+'.wav','wb') as w:
        w.setparams((1,2,rate,0,'NONE',''))
        w.writeframes(array.array('h',(int(26000*max(-1,min(1,s))) for s in samples)).tobytes())
clip('below',12,[(j,4,62,49,.18,.56) for j in range(12)]+[(j,1.8,165,75,.22,.48) for j in [1.3,6,9.4]]+[(j,.35,570,1190,.11,.06) for j in [.25,2,2.28,5.91,8.3,10.9]]+[(4,3,348,275,.08,.02)])
clip('pulse',4,[(j*.5,.57,94,36,.49,.12) for j in range(8)]+[(j+.21,.3,145,84,.25,.92) for j in range(4)])
clip('scrape',3,[(j*.13,.35,344,98,.34,.81) for j in range(5)])
clip('wood',.76,[(j*.07,.4,190-j*10,52,.42,.76) for j in range(6)])
for name,notes in dict(clear=[245,370,490],find=[780,390,587,980],bloom=[392,494,587,784],prize=[523,659,784,1046,1318],low=[294],mid=[370],high=[440]).items():
    clip(name,1.4,[(j*.12,.72,n,n*.99,.36,.016) for j,n in enumerate(notes)])
