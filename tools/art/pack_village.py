"""Pack exported mesh and RGBA data for local Studio review without cloud uploads."""
import base64, json, pathlib, zstandard
from PIL import Image
root=pathlib.Path(__file__).resolve().parents[2]
src=root/'art/village'
dst=root/'src/client/VillageData'
dst.mkdir(exist_ok=True)
geo=(src/'geometry.json').read_bytes()
for m in json.loads(geo).values():
    assert 0<len(m['triangles'])<20000
    for tri in m['triangles']:
        assert all(1<=i<=len(m['vertices']) for i in tri[:3])
        assert all(1<=i<=len(m['uv']) for i in tri[3:])
atlas=Image.open(src/'Atlas.png').convert('RGB').resize((512,512), Image.Resampling.LANCZOS)
rgba=atlas.quantize(256,dither=Image.Dither.NONE).convert('RGBA').tobytes()
for name,data in [('Geometry',geo),('Paint',rgba)]:
    packed=base64.b64encode(zstandard.ZstdCompressor(level=12).compress(data)).decode()
    for old in dst.glob(name+'*.luau'):
        old.unlink()
    for i in range(0,len(packed),120000):
        (dst/f'{name}{i//120000+1}.luau').write_text('return "'+packed[i:i+120000]+'"\n')
    print(name,len(packed))
