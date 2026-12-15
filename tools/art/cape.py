"""East beach steps. Local X descends seaward from the top landing at X=83."""
from math import sin, cos, tau
from random import Random


def build_cape(panel, beam, finish):
    rng=Random(139)
    # Split slabs with staggered joints and a chipped bevel on each edge.
    for i in range(13):
        top=-(i+1)*.45+.025
        split=rng.uniform(-1.4,1.4)
        for left,right in [(-4,split-.015),(split+.015,4)]:
            x=i*1.2
            corners=[(x+.13,left),(x+1.04,left),(x+1.19,left+.13),
                     (x+1.19,right-.14),(x+1.05,right),(x+.15,right),
                     (x+.01,right-.12),(x+.01,left+.14)]
            u0,v0=rng.uniform(.09,.44),rng.uniform(.39,.5)
            direction=rng.choice((-1,1))
            def ring(shrink,h):
                return [(a+(.6+x-a)*shrink,h,b+((left+right)*.5-b)*shrink) for a,b in corners]
            foot,lip,cap=ring(0,-6.14),ring(0,top-.085),ring(.07,top)
            for k in range(8):
                j=(k+1)%8
                for a,b in [(foot,lip),(lip,cap)]:
                    panel([a[j],a[k],b[k],b[j]],'slate',[(.2,.69),(.46,.69),(.46,.42),(.2,.42)])
                def uv(p):
                    return (u0+.21+direction*(p[0]-x-.6)*.34,v0+(p[2]-left)/(right-left)*.21)
                mid=(x+.6,top,(left+right)*.5)
                panel([cap[j],cap[k],mid],'slate',[uv(cap[j]),uv(cap[k]),uv(mid)])

    # Recessed core behind the mortar joints.
    for i in range(13):
        beam(i*1.2+.6,-3.1-(i+1)*.225,0,1.2,6.1-(i+1)*.45,7.88,'glaze')

    # Cedar bollards and sagging three-sided ropes along both edges.
    for s in (-1,1):
        for i in range(0,13,3):
            x,y,z=i*1.2+.6,-(i+1)*.45,s*3.86
            beam(x,y+1,z,.46,2.4,.46,'wood')
            beam(x,y+2.25,z,.58,.14,.58,'glaze')
            for h in (1.55,1.72,1.89):
                beam(x,y+h,z,.5,.1,.5,'paper')
            if i==12:
                continue
            def rope(t,k):
                a=tau*k/3
                return (x+3.6*t,y+1.74-1.35*t-1.35*t*(1-t)+.073*cos(a),z+.073*sin(a))
            for j in range(6):
                a,b=j/6,(j+1)/6
                for k in range(3):
                    panel([rope(a,k),rope(a,k+1),rope(b,k+1),rope(b,k)],'paper')
    finish('TideSteps',1360)
