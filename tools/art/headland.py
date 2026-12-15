"""Sakura Coast limestone shelves in island coordinates, Y up."""
from math import cos, sin, tau
from random import Random


def build_headland(panel, finish):
    rng = Random(621)
    for side in (-1, 1):
        # Wrap the two supported lips at X 100 and Z +/-5. Keep the stairs clear.
        edge = [(83+i*17/9, 5) for i in range(10)]
        edge += [(100, 5+i*2) for i in range(1,11)]
        columns = []
        for i,(x,z) in enumerate(edge):
            dx = int(i>=9)
            dz = -int(i<=9)
            shift = rng.uniform(.12,.95)
            fault = rng.uniform(-.46,.46)
            band = .54*sin(i*.88+side*2)
            def point(level, distance):
                if not dx:
                    distance=min(distance,.73)
                if i==9:
                    distance=min(distance,.71)
                return (x+dx*distance,level,side*(z+dz*distance))
            columns.append([
                point(-5.4,.74+shift),
                point(-3.78+fault+band,.53+shift),
                point(-3.33+fault+band,.18+shift),
                point(-3.19+fault+band,.09),
                point(-1.28+fault+band,.2+shift),
                point(-.93+fault+band,.09),
                point(.48+fault*.36,.1+shift),
                point(.79,.12+shift),
                point(.93,-.33),
                point(.905,-1.7)
            ])
        for i,(a,b) in enumerate(zip(columns,columns[1:])):
            for j in range(len(a)-1):
                paint='chalk'
                if j>=7 or (j in (2,4) and (i+side)%3):
                    paint='grass'
                elif j in (0,3) and i%3==0:
                    paint='slate'
                u=.01+rng.random()*.36
                vertices=[a[j],a[j+1],b[j+1],b[j]]
                uv=[(u,.96),(u,.04),(u+.6,.04),(u+.6,.96)]
                if i%2: uv=[(1-x,y) for x,y in uv]
                if side<0:
                    vertices.reverse()
                    uv.reverse()
                panel(vertices,paint,uv)

        # Talus and small wind-bent tufts, below the shelf and outside the walk.
        for j in range(11):
            x=100.34+rng.uniform(-.2,.36)
            z=side*(6.35+j*1.73+rng.uniform(-.45,.45))
            h=rng.uniform(.72,2.38)
            width=rng.uniform(.48,1.14)
            def rock(k,r,y):
                a=tau*(k%7)/7
                return (x+width*r*cos(a),-5+h*y+.13*sin(3*a),z+1.18*r*sin(a))
            for k in range(7):
                panel([rock(k+1,1,-.28),rock(k,1,-.28),rock(k,.63,.88),rock(k+1,.63,.88)],
                      'chalk',[(.04,.95),(.6,.95),(.6,.21),(.04,.21)])
                panel([rock(k+1,.63,.88),rock(k,.63,.88),(x-.11,-5+h,z)],
                      'grass' if j%3 else 'chalk',[(.24,.54),(.72,.58),(.46,.13)])
            for k in range(7):
                a=k*2.39
                root=(x+.17*cos(a),-5+h*.86,z+.2*sin(a))
                panel([root,(root[0]+.13,root[1],root[2]+.16),
                       (root[0]+.52*cos(a),root[1]+rng.uniform(.45,1.08),root[2]+.67*sin(a))],
                      'grass',[(0,1),(1,1),(.48,0)])
    finish('Headland',1460)

    # Fractured reef spurs break the even line of surf outside the sand shelf.
    for x,z,w,h in [(115,-17,2.4,2.6),(118,-15,1.3,1.8),(114,-13,.9,1.1),
                    (118,12,1,1.3),(117,13,1.5,1.6),(114,21,2.8,3.8),(118,23,1.8,2.4)]:
        x+=3.2
        def reef(k,j):
            a=tau*(k%8)/8
            radius=(1,.87,.61)[j]*w*(1+.11*sin(3*a+x))
            return (x+radius*cos(a)-.16*j,-7.3+h*(-.51,.44,.88)[j]+.14*sin(3*a),z+radius*sin(a))
        for i in range(8):
            for j in range(2):
                panel([reef(i+1,j),reef(i,j),reef(i,j+1),reef(i+1,j+1)],'slate' if j==0 else 'chalk')
            panel([reef(i+1,2),reef(i,2),(x-.31,-7.3+h,z)],'chalk',[(.1,.42),(.76,.44),(.5,.12)])
            def crest(k,scale):
                a=tau*(k%8)/8
                return (x+scale*w*cos(a),-6.69,z+scale*w*sin(a))
            panel([crest(i,1.02),crest(i+1,1.02),crest(i+1,1.14),crest(i,1.19)],'foam')

    # Small tide-line finds on the dry sand. Keep all below ankle height.
    for x,z in [(103,-9),(104,7),(103,16),(105,-3),(102.8,-18)]:
        for i in range(7):
            a=i*2.4
            cx=x+.51*i*cos(a)
            cz=z+.35*i*sin(a)
            r=rng.uniform(.09,.31)
            for k in range(5):
                def pebble(j):
                    return (cx+r*cos(j*tau/5),-4.958,cz+.77*r*sin(j*tau/5))
                panel([pebble(k+1),pebble(k),(cx,-4.91+r*.48,cz)],'paper' if i%2 else 'slate',[(.21,.47),(.47,.56),(.3,.28)])
        for k in range(5):
            def tip(j,r):
                return (x+r*cos(j*tau/5),-4.907,z+r*sin(j*tau/5))
            panel([tip(k+.5,.14),tip(k,.43),tip(k-.5,.14),(x,-4.79,z)],'peach')
    finish('Reef',1560)
