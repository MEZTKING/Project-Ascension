"""Shrine channel, in local Roblox axes. The centre crossing is the origin."""
from math import cos, sin, tau
from random import Random


def build_banks(panel, finish):
    rng = Random(247)

    def rock(x, z, width, depth, height, moss):
        # Shared broken edges keep the cap and the sloped faces together.
        angles = [i*tau/7+rng.uniform(-.17,.17) for i in range(7)]
        radii = [rng.uniform(.8,1) for _ in angles]
        rings=[]
        for radius,level in ((.8,-.4),(1,.42),(.76,.88),(.53,1)):
            rings.append([(x+width*r*radius*cos(a),height*(level+.08*sin(2*a)),
                           z+depth*r*radius*sin(a)) for a,r in zip(angles,radii)])
        for j in range(3):
            for i in range(7):
                k=(i+1)%7
                u=.08+.2*(i%3)
                panel([rings[j][k],rings[j][i],rings[j+1][i],rings[j+1][k]],
                      'grass' if j==2 and moss else 'slate',
                      [(u+.22,.72),(u,.72),(u,.21),(u+.22,.21)])
        for i in range(7):
            panel([rings[-1][(i+1)%7],rings[-1][i],(x,height*1.04,z)],
                  'grass' if moss else 'slate',[(.1,.65),(.7,.65),(.4,.23)])

    for bank in (-1,1):
        for side in (-1,1):
            for start,end in ((4.4,17.6),(26.4,35.9)):
                # Shoulder above the water plane, tapering back into the lawn.
                count=round(end-start)
                last=None
                for i in range(count+1):
                    x=side*(start+(end-start)*i/count)
                    shift=.44*sin(x*.93+bank)
                    row=[(x,y,bank*(z+shift)) for y,z in
                         ((-.08,2.52),(.36,3.38),(.4+.12*sin(x),3.94),(-.08,5.1))]
                    if last:
                        for j in range(3):
                            panel([last[j],row[j],row[j+1],last[j+1]],
                                  'slate' if j==0 else 'grass')
                    last=row
                x=start
                while end-x>1.05:
                    w=min(rng.uniform(.65,1.35),(end-x)/2)
                    mid=side*(x+w)
                    z=bank*(3.28+.47*sin(mid*.93+bank))
                    rock(mid,z,w,rng.uniform(.7,1.19),rng.uniform(.48,1.03),rng.random()<.54)
                    if rng.random()<.5:
                        rock(mid,z-bank*.97,.46,.49,.42,False)
                    x+=2*w-.08
    finish("Riverbank",1280)

    # A reusable lily patch. Offset notches leave a sliver of open water.
    for x,z,r in [(0,0,.62),(.83,.37,.45),(-.56,.54,.32),(.45,-.58,.27)]:
        def rim(i):
            a=i*tau/12+.7+x
            return x+r*cos(a),.024+.02*sin(a*3),z+r*sin(a)
        for i in range(11):
            panel([(x,0,z),rim(i+1),rim(i)],'grass',[(.5,.5),(.1,.8),(.86,.14)])
    for n,r,h in [(8,.44,.28),(6,.27,.39)]:
        for i in range(n):
            a=tau*i/n+h
            def petal(d,w,y):
                return d*cos(a)-w*sin(a),y,d*sin(a)+w*cos(a)
            panel([petal(0,0,.05),petal(.22,-.13,.14),petal(r,0,h),petal(.22,.13,.14)],
                  'paper' if n==8 else 'mikan')
    finish("WaterLily",1330)
