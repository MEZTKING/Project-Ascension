"""Deterministic tileable stylized albedo source generator; standard library only."""
import json, math, pathlib, struct, zlib
ROOT=pathlib.Path(__file__).resolve().parents[2]
manifest=json.loads((ROOT/'art/manifest.json').read_text())
out=ROOT/'art/generated'
out.mkdir(parents=True,exist_ok=True)
def png(path,n,rows):
    def chunk(tag,data):
        return struct.pack('>I',len(data))+tag+data+struct.pack('>I',zlib.crc32(tag+data)&0xffffffff)
    path.write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',n,n,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(b''.join(b'\0'+row for row in rows),9))+chunk(b'IEND',b''))
def texture(m,n):
    rows=[]
    for y in range(n):
        row=bytearray()
        for x in range(n):
            u,v=x/n,y/n
            a,b=2*math.pi*u,2*math.pi*v
            noise=3*math.sin(31*a+17*b)+2*math.cos(47*a-23*b)
            p=m['pattern']
            if p=='wood':
                grain=math.sin(22*a+1.6*math.sin(3*b)+.7*math.sin(7*b))
                shade=10*grain+5*math.sin(5*a+math.sin(b))
                if (u*4)%1<.018: shade-=30
            elif p in ('stone','tile'):
                yy=v*8; xx=u*4+(int(yy)%2)*.5
                edge=min(xx%1,1-xx%1,yy%1,1-yy%1)
                shade=-34 if edge<.035 else 10 if edge<.075 else 6*math.sin(2*a+3*b)+5*math.cos(7*a-2*b)
            elif p=='grass':
                shade=8*math.sin(13*a+5*b)*math.cos(9*b)+6*math.cos(4*a-7*b)
            else:
                shade=4*math.sin(9*a+3*b)+3*math.cos(5*a-11*b)
            row.extend(max(0,min(255,round(c+shade+noise))) for c in m['base'])
        rows.append(bytes(row))
    return rows
def maps(rows,n,roughness,metalness):
    heights=[[sum(row[x*3:x*3+3])/765 for x in range(n)] for row in rows]
    normal=[]; rough=[]; metal=[]
    for y in range(n):
        nr=bytearray(); rr=bytearray()
        for x in range(n):
            dx=(heights[y][(x+1)%n]-heights[y][(x-1)%n])*2
            dy=(heights[(y+1)%n][x]-heights[(y-1)%n][x])*2
            length=math.sqrt(dx*dx+dy*dy+1)
            nr.extend(round(127.5*(1+v/length)) for v in (-dx,dy,1))
            q=max(0,min(255,round(255*roughness+(heights[y][x]-.5)*18)))
            rr.extend((q,q,q))
        normal.append(bytes(nr));rough.append(bytes(rr))
        metal.append(bytes([round(metalness*255)])*(n*3))
    return normal,rough,metal
for material in manifest['materials']:
    n=manifest['resolution']
    rows=texture(material,n)
    png(out/(material['key']+'_albedo.png'),n,rows)
    for suffix,data in zip(('normal','roughness','metalness'),maps(rows,n,material.get('roughness',.8),material.get('metalness',0))):
        png(out/(material['key']+'_'+suffix+'.png'),n,data)
print('Generated',len(manifest['materials']),'tileable albedo textures')
