"""Broken-joint paving, moss shoulders and coastal flowers on the east lane."""
from math import cos, sin, tau, hypot
from pathlib import Path
from random import Random
import re


def route():
    path=Path(__file__).resolve().parents[2]/'src/shared/CapeTrail.luau'
    points=re.findall(r'Vector3.new\((\d+),1,(\d+)\)',path.read_text())
    assert len(points)==8
    return [(float(x),float(z)) for x,z in points]


def build_trail(panel, finish):
    rng=Random(519)
    nodes=route()
    points=[]
    for (x,z),(u,v) in zip(nodes,nodes[1:]):
        n=round(hypot(u-x,v-z)/2.45)
        for j in range(n):
            points.append((x+(u-x)*j/n,z+(v-z)*j/n))
    points.append(nodes[-1])

    def offset(i,w,y):
        x,z=points[i]
        a,b=points[max(0,i-1)]
        c,d=points[min(len(points)-1,i+1)]
        dx,dz=c-a,d-b
        L=hypot(dx,dz)
        return x-w*dz/L,y,z+w*dx/L

    for i in range(len(points)-1):
        split=rng.uniform(-.94,.94)
        for l,r in [(-2.42,split-.042),(split+.042,2.42)]:
            # Each slab has an inset rim and an irregular octagonal top.
            a,b=l+rng.uniform(0,.1),r-rng.uniform(0,.1)
            h=rng.uniform(.093,.124)
            def slab(t,w,y):
                return tuple(p+(q-p)*t for p,q in zip(offset(i,w,y),offset(i+1,w,y)))
            contour=[(.02,a+.21),(.13,a),(.91,a),(.98,a+.13),
                     (.98,b-.24),(.89,b),(.11,b),(.02,b-.15)]
            rim=[slab(t,w,.038) for t,w in contour]
            cap=[slab(.5+(t-.5)*.95,(a+b)*.025+w*.95,h) for t,w in contour]
            for k in range(8):
                j=(k+1)%8
                panel([rim[k],rim[j],cap[j],cap[k]],'slate',[(.2,.6),(.6,.6),(.6,.48),(.2,.48)])
            u,v=rng.uniform(.01,.14),rng.uniform(.01,.13)
            tex=[(u+t*.84,v+.85*(w-a)/(b-a)) for t,w in contour]
            if rng.random()<.5:
                tex=tex[4:]+tex[:4]
            panel(cap,'sandstone',tex)
        for s in (-1,1):
            # Leave a gap between the verge and the shop foundations.
            if i<2 or i>=len(points)-3 or rng.random()<.26: continue
            x,_,z=offset(i,s*rng.uniform(3.2,3.8),0)
            width=rng.uniform(.47,.98)
            height=rng.uniform(.22,.74)
            def stone(j,r,h):
                a=j*tau/6
                return (x+width*r*cos(a),h+.04*sin(a*2),z+width*r*sin(a))
            for j in range(6):
                panel([stone(j,1,-.12),stone(j+1,1,-.12),stone(j+1,.75,height),stone(j,.75,height)],
                      'slate',[(.24,.68),(.62,.68),(.62,.31),(.24,.31)])
                panel([stone(j,.75,height),stone(j+1,.75,height),(x,height+.11,z)],
                      'grass',[(.1,.7),(.7,.7),(.4,.1)])
            if (i+s)%3==0:
                for dx,dz in ((.33,.12),(-.21,-.26),(-.22,.39)):
                    for k in range(5):
                        def bloom(a,r,h):
                            return x+dx+r*cos(a),height+h,z+dz+r*sin(a)
                        a=k*tau/5
                        panel([bloom(a,0,.14),bloom(a-.56,.21,.23),bloom(a,.34,.31),bloom(a+.56,.21,.23)],'peach' if dx<0 else 'paper')
    finish('CapeTrail',1400)
