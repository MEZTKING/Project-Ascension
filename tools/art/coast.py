"""Blender geometry in local Roblox axes, converted to Blender at export."""
from math import sin, cos, tau
from random import Random

def make_coast(verts, faces, uvs, finish):
    regions = dict(chalk=(0,256/512,100/512,44/512),sand=(0,372/512,100/512,49/512),wet=(0,421/512,100/512,27/512),sandstone=(0,300/512,100/512,72/512),violet=(.375,.875,.125,.125),mikan=(.25,.875,.0625,.125),peach=(.3125,.875,.0625,.125),indigo=(.88,.76,.105,.065),cedar=(.125,.875,.125,.125),lacquer=(.755,.76,.11,.06),glaze=(0,.875,.125,.125),foam=(0,.47,.25,.03),lagoon=(.25,.47,.25,.03),sea=(0,0,.5,.467),grass=(.5,0,.5,.5),slate=(.20,.5,.30,.37),
                   wood=(.5,.5,.25,.5),paper=(.75,.5,.25,.25),
                   red=(.75,.75,.125,.25),blue=(.875,.75,.125,.25))
    def panel(points, paint, coords=((0,1),(1,1),(1,0),(0,0))):
        x,y,w,h = regions[paint]
        k=len(verts)
        verts.extend((a,-c,b) for a,b,c in points)
        faces.append(tuple(range(k,k+len(points))))
        uvs.extend((x+.005+(w-.01)*u,1-y-.005-(h-.01)*v) for u,v in coords)

    # Keep tile edges coincident. Broad swells are far below the shore lip.
    for name,n,step in [('Meadow',10,16),('Sea',22,43)]:
        for i in range(-n//2,n//2):
            for j in range(-n//2,n//2):
                def point(a,b):
                    x,z=(i+a)*step,(j+b)*step
                    if name=='Sea':
                        x+=9*sin(z*.053+x*.121)
                        z+=8*cos(x*.047-z*.094)
                    y=.018 if name=='Meadow' else .31*sin(.14*x+.05*z)+.18*cos(.12*z-.06*x)
                    return (x,y,z)
                corners=[point(0,1),point(1,1),point(1,0),point(0,0)]
                shift=(i*3+j*j)%4 if name=='Meadow' else 2*((i+j)%2)
                panel(corners[shift:]+corners[:shift],'grass' if name=='Meadow' else 'sea')
        finish(name,180 if name=='Meadow' else 660)

    # Closed shoreline. Sample identical corner points on adjacent edges.
    def beach(i,j):
        a=(i%192)*tau/192
        x,z=cos(a),sin(a)
        major=max(abs(x),abs(z))
        lateral=abs(min(abs(x),abs(z))/major)
        coast=102+9*cos(lateral*2.7)+1.4*sin(11*a)+.85*cos(21*a)
        # Round the outer corners while preserving the original playable shelf.
        coast-=5.8*lateral**12
        # Broaden the landing and feather it into the old coast at either end.
        coast+=3.8*max(0,(x-.91)/.09)**2
        dist=coast+[-28,-5,0,1.3,6.7+1.35*sin(13*a),12.8+1.9*sin(13*a)][j]
        y=[-4.93,-4.95,-6.69,-6.73,-6.79,-7.7][j]
        return x*dist/major,y,z*dist/major
    for i in range(192):
        for j in range(5):
            a,b=(i%4)/4,(i%4+1)/4
            panel([beach(i,j),beach(i+1,j),beach(i+1,j+1),beach(i,j+1)],
                  ('sand','wet','foam','lagoon','lagoon')[j],
                  [(a,0),(b,0),(b,1),(a,1)])
    finish('Strand',1260)

    # Sharp asymmetric ledges with a sloping green crown.
    rng=Random(81)
    for name,profile in [('Karst',[(0,1),(.34,.88),(.42,.73),(.73,.65),(.76,.49),(.96,.41),(1,.33)]),
                         ('Bluff',[(0,.87),(.28,1),(.76,.95),(.94,.78),(1,.68)])]:
        def rim(j,i):
            a=tau*(i%11)/11
            h,r=profile[j]
            r*=.91+.1*sin(a*3)+.05*cos(a*5)
            return (.5*r*cos(a)+.11*h, h+.033*sin(a*3+h), .5*r*sin(a))
        for j in range(len(profile)-1):
            for i in range(11):
                panel([rim(j,i+1),rim(j,i),rim(j+1,i),rim(j+1,i+1)],
                      'grass' if j==len(profile)-2 else 'slate',
                      [((i%3+1)/3,.96),((i%3)/3,.96),((i%3)/3,.02),((i%3+1)/3,.02)])
        for i in range(11):
            panel([rim(-1,i+1),rim(-1,i),(0,1.04,0)],'grass',[(0,1),(1,1),(.5,0)])
        finish(name,1060 if name=='Karst' else 1063)

    for i in range(192):
        if i%7 in (0,1): continue
        def curl(k,off):
            x,y,z=beach(k,4)
            return (x*(1+off),y+.05,z*(1+off))
        panel([curl(i,0),curl(i+1,0),curl(i+1,-.002),curl(i,-.008-.004*sin(i))],'foam')
    finish('Wake',1500)

    # Shopfront faces local -Z. Individual timbers, lattices, curved split curtains.
    def beam(x,y,z,w,h,d,paint='wood'):
        l,r=x-w/2,x+w/2
        a,b=y-h/2,y+h/2
        near,far=z-d/2,z+d/2
        bottom=[(l,a,near),(r,a,near),(r,a,far),(l,a,far)]
        top=[(u,b,v) for u,_,v in bottom]
        for i in range(4):
            q=(i+1)%4
            panel([bottom[q],bottom[i],top[i],top[q]],paint)
        panel(top[::-1],paint)
        panel(bottom,paint)

    from headland import build_headland
    build_headland(panel,finish)
    from trail import build_trail
    build_trail(panel,finish)
    from cape import build_cape
    build_cape(panel,beam,finish)
    from riverbank import build_banks
    build_banks(panel,finish)
    from street import build_street
    build_street(panel,beam,finish)
    for name,dye in [('TeaHouse','red'),('Weaver','blue')]:
        # Clear central aisle. Origin at the facade center, floor at -4.
        for sign in (-1,1):
            beam(sign*4,0,-.04,4.1,8.1,.14,'paper')
        beam(0,3.4,-.04,4.1,1.3,.14,'paper')
        for row in range(3):
            for col in range(2):
                beam(col*5.61-2.805,-3.96,2.1+row*3.8,5.51,.1,3.7,'paper')
            beam(0,3.51,2.1+row*3.8,11.6,.38,.31)
        # Recessed display cabinets, sliding screens and low work desk.
        for side in (-1,1):
            cx=side*3.75
            for y in (-3.75,-1.98,-.21,1.56):
                beam(cx,y,11.04,3.55,.18,1.04)
            for x in (-1.71,1.71):
                beam(cx+x,-1.14,11.04,.15,5.4,1.1)
            for i in range(3):
                beam(side*5.72,.05,2+i*3.77,.16,4.65,3.48,'paper')
                for j in range(4):
                    beam(side*5.57,.05,.69+i*3.77+j*.86,.13,4.85,.1)
            for y in (-2.32,0,2.4):
                beam(side*5.54,y,6,.16,.13,11.6)
            for row in range(3):
                for i in range(3):
                    x=cx+i-1
                    h=.64+.17*((i+row)%3)
                    beam(x,-3.64+row*1.77+h/2,11,.83,h,.83,('blue','paper','red')[(row+i)%3])
                    beam(x,-3.61+row*1.77+h,11,.87,.09,.87)
        # Framed silk wall hanging and exposed ceiling joists.
        beam(0,.35,11.44,2.4,5.25,.11,dye)
        for y in (-2.28,3):
            beam(0,y,11.36,2.86,.13,.22)
        for x in (-5,-2.5,0,2.5,5):
            beam(x,3.69,6,.24,.31,11.8)
        beam(0,-1.61,7.15,9.3,.24,1.48)
        for x in (-4,4):
            beam(x,-2.8,7.15,.42,2.4,1.14)
        beam(0,-2.78,7.1,7.68,1.96,.14,dye)
        if name=='TeaHouse':
            for side in (-1,1):
                beam(side*3.9,-2.84,3.5,2.38,.2,1.6)
                for dx in (-.87,.87):
                    beam(side*3.9+dx,-3.4,3.5,.18,1.06,1.22)
                for dz in (-1.56,1.56):
                    beam(side*3.9,-3.73,3.5+dz,1.64,.35,1.12,'red')
                beam(side*3.9,-2.68,3.5,1.34,.1,.79,'blue')
        else:
            for side in (-1,1):
                for i in range(4):
                    beam(side*4.74,-.45,1.65+i*1.28,.13,4.7-i*.31,1.18,('red','blue','paper','blue')[i])
                beam(side*4.74,2,3.6,.19,.19,5.6)
                for z in (1,6.2):
                    beam(side*4.74,-1,z,.16,6,.16)
        for side in (-1,1):
            for x in (2.12,5.75):
                beam(x*side,0,-.25,.36,8.6,.52)
            for i in range(9):
                beam(side*(1.97+i*.42),-2.7,-.31,.41,2.4,.33)
            beam(side*3.74,.65,-.35,3.55,3.65,.18,'paper')
            for i in range(7):
                beam(side*(2+i*.58),.65,-.52,.092,3.85,.14)
            for y in (-1.24,.48,2.54):
                beam(side*3.74,y,-.55,3.87,.14,.2)
            beam(side*3.74,-1.45,-.66,4.2,.22,.85)

        beam(0,3,-.24,12.5,.48,.56)
        beam(0,2.49,-1.73,5.6,.2,.24)
        for side in (-1,1):
            beam(side*2.52,2.49,-.94,.18,.22,1.7)
        for i in range(5):
            def drape(u,v):
                return ((i-2)*.94+(u-.5)*.88+.09*v,2.48-v*(.86+.09*sin(i)), -1.73-.16*sin(u*6+i)-.29*v*v)
            for j in range(4):
                a,b=j/4,(j+1)/4
                panel([drape(b,1),drape(a,1),drape(a,0),drape(b,0)],dye,[(b,1),(a,1),(a,0),(b,0)])
        # The tea house has a low serving bench, the dyer has a swatch rack.
        if name=='TeaHouse':
            beam(-3.7,-2.62,-1.23,4.52,.25,1.28)
            for x in (-5.35,-2.05):
                beam(x,-3.39,-1.24,.31,1.36,.79)
            for i in range(3):
                beam(-5.1+i*1.41,-2.41,-1.24,1.25,.17,1.04,'red')
        else:
            for x in (2.24,5.28):
                beam(x,-2.48,-1.45,.14,3.55,.14)
                beam(x,-3.98,-1.45,.5,.28,.8)
            beam(3.76,-.85,-1.45,3.7,.16,.17)
            for i,cloth in enumerate(('blue','paper','red')):
                beam(2.84+i*.92,-1.99,-1.54,.82,2.38,.13,cloth)
        finish(name,1080 if name=='TeaHouse' else 1100)
