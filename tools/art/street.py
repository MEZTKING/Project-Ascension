"""Dawn tide street kit. Origins at ground, waterline or door sill."""
from math import sin, cos, tau
from random import Random

def build_street(panel, beam, finish):
    rng = Random(21)
    def lathe(x,y,z,profile,paint,n=10):
        for i in range(n):
            def p(k,j):
                r,h=profile[j]
                return (x+r*cos(k*tau/n),y+h,z+r*sin(k*tau/n))
            for j in range(len(profile)-1):
                panel([p(i+1,j),p(i,j),p(i,j+1),p(i+1,j+1)],paint)

    beam(0,3.3,0,2,6.6,.09,'paper')
    for x in (-.96,-.49,0,.49,.96):
        beam(x,3.3,-.08,.085,6.6,.12)
    for i in range(9):
        beam(0,.1+i*.8,-.087,2,.09,.13)
    beam(0,.8,-.11,2,1.56,.12)
    beam(.79,2.77,-.17,.16,.66,.09,'glaze')
    finish('Shoji',1120)

    # Hanging racemes, longest at the centre, with petals tucked under the eave.
    for i in range(13):
        x=(i-6)*.49
        length=1.1+.63*cos(i*2.7)+1.2*(1-abs(x)/3)
        z=-.21*cos(i*2.1)
        for j in range(7):
            t=j/7
            radius=.22*(1-.65*t)
            a=i+j*2.4
            cx=x+.13*sin(a)
            cy=-length*t
            cz=z+.14*cos(a)
            lathe(cx,cy,cz,[(0,-radius*1.35),(radius,0),(0,.19)],'violet',4)
    finish('Wisteria',1130)

    # Tile ends, graduated ridge and sweeping eave brackets.
    for s in (-1,1):
        for i in range(25):
            z=(i-12)*.58
            y=.38+.66*(abs(z)/7)**5
            beam(s*7.26,y,z,.79,.43,.57,'glaze')
            if i%2==0:
                beam(s*6.8,y-.41,z,1.17,.23,.26)
        for i in range(5):
            beam(0,4.24+i*.17,s*(6.55+i*.32),1.2-.11*i,.52,.52,'glaze')
        for i in range(8):
            beam(s*(i+.48)*.87,3.75-i*.45,-7.29,.89,.33,.31,'glaze')
        for x in (2,5.64):
            for i in range(3):
                beam(s*x,.14+i*.28,-6.55,.56+.42*i,.28,.81+i*.42)
    beam(0,4.12,0,1.03,.47,13.4,'glaze')
    finish('Crown',1140)

    for name,color in [('Citrus','red'),('Ceramics','blue')]:
        for s in (-1,1):
            for z in (-1.6,1.6):
                beam(s*4,3.05,z,.26,6.1,.26)
                beam(s*4,.26,z,.6,.52,.6,'slate')
            beam(0,6,s*1.6,9.3,.28,.32)
        beam(0,1.31,1,7.8,2.6,1.44,'cedar')
        for j in range(12):
            beam((j-5.5)*.64,1.31,1.74,.61,2.6,.09,'wood')
        for y in (.22,2.39):
            beam(0,y,1.8,7.86,.19,.15,'cedar')
        beam(0,2.65,1,8.35,.2,1.92)
        for i in range(9):
            x=i-4
            def shade(u,v):
                return (x+u-.5,6.86-.94*v+.04*cos(u*tau),-2.25+4.66*v)
            panel([shade(0,1),shade(1,1),shade(1,0),shade(0,0)],color if i%2 else 'paper')
            beam(x,5.36,2.39,.96,1.19,.1,color)
        for i in range(3):
            x=(i-1)*2.5
            beam(x,2.83,1,2.24,.18,1.45,'glaze')
            if name=='Citrus':
                for j in range(7):
                    lathe(x+(j%3-1)*.66 if j<6 else x,3.15 if j<6 else 3.64,
                          .64+j//3*.65 if j<6 else 1,[(.29,-.23),(.33,0),(.23,.24),(0,.29)],'peach' if i==1 else 'mikan',7)
                    if j==6:
                        panel([(x,3.91,1),(x+.15,4.09,.94),(x+.42,4,1),(x+.13,3.93,1.08)],'grass')
            else:
                for s in (-1,1):
                    lathe(x+s*.5,2.92,1,[(.27,0),(.47,.48),(.26,.77),(.21,1),(.29,1.03),(.17,.95)],'indigo' if i!=1 else 'paper')
        finish(name,1160+20*(name=='Ceramics'))

    for i in range(13):
        z=i-6
        y=.18+.88*(1-(z/6)**2)
        beam(0,y-.12,z,8,.24,.98,'cedar')
        for s in (-1,1):
            # Join adjacent sections exactly along the arched profile.
            if i<12:
                for dy in (1,2.14):
                    def section(t):
                        h=.18+.88*(1-(t/6)**2)+dy
                        return [(s*3.86+a,h+b,t) for a,b in
                                ((-.12,-.11),(.12,-.11),(.12,.11),(-.12,.11))]
                    front,back=section(z),section(z+1)
                    for k in range(4):
                        q=(k+1)%4
                        panel([front[k],front[q],back[q],back[k]],'lacquer')
            if i%3==0:
                beam(s*3.86,y+.95,z,.41,2.95,.41,'lacquer')
                beam(s*3.86,y+2.52,z,.51,.28,.51,'glaze')
                lathe(s*3.86,y+2.66,z,[(.22,0),(.25,.17),(0,.48)],'paper')
    finish('Bridge',1200)

    # Tapered skiff with raised ends, thwarts, crates and bamboo push pole.
    def hull(i,s,k):
        t=i/6
        return (t*8,(.3 if k else -.6)+.97*t**4,s*(1.9-.5*(1-k))*(1-.94*t*t))
    for i in range(-6,6):
        for s in (-1,1):
            panel([hull(i,s,0),hull(i+1,s,0),hull(i+1,s,1),hull(i,s,1)],'cedar')
        panel([hull(i,1,0),hull(i+1,1,0),hull(i+1,-1,0),hull(i,-1,0)],'wood')
    for x in (-4,-1,3):
        beam(x,.24,0,.84,.18,3.76-.09*x*x)
    for x in (-2.9,-1.7):
        lathe(x,.12,.1,[(.48,0),(.57,.84),(.44,.94),(0,.94)],'wood')
    beam(0,.43,1,11,.12,.12)
    beam(3,2.1,0,.13,3.9,.13)
    beam(3,3.3,0,.88,1.15,.88,'lacquer')
    finish('Skiff',1220)

    for i in range(4):
        x,z=rng.uniform(-1,1),rng.uniform(-1,1)
        for j in range(i+4):
            lathe(x,j*1.7,z,[(.14,0),(.12,1.57),(.18,1.62),(.14,1.7)],'grass',6)
            if j<2: continue
            for k in range(5):
                a=j*7+k*2.4
                def leaf(r,h,w):
                    return (x+cos(a)*r-sin(a)*w,j*1.7+h,z+sin(a)*r+cos(a)*w)
                panel([leaf(0,1.6,0),leaf(.76,2,.18),leaf(1.86,1.61,0),leaf(.7,1.84,-.19)],'grass')
    finish('Bamboo',1240)
    for i in range(55):
        x,z,a=rng.uniform(-2,2),rng.uniform(-1,1),rng.uniform(0,tau)
        panel([(x-.14,0,z),(x+.14,0,z+.1),(x+.6*cos(a),rng.uniform(.4,1.35),z+.6*sin(a))],
              'grass',[(0,1),(1,1),(.5,0)])
    finish('Sedge',1250)
