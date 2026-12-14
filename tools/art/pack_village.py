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
import resvg_py, io
crest=Image.open(io.BytesIO(resvg_py.svg_to_bytes(svg_path=str(src/'Dawnleaf.svg')))).convert('RGBA')
assert crest.size==(256,256)
tide=Image.open(src/'Tidework.png').convert('RGBA').resize((512,512), Image.Resampling.LANCZOS)
counts={}
for name,data in [('Tidework',tide.tobytes()),('Geometry',geo),('Paint',rgba),('Dawnleaf',crest.tobytes())]:
    packed=base64.b64encode(zstandard.ZstdCompressor(level=12).compress(data)).decode()
    for old in dst.glob(name+'*.luau'):
        old.unlink()
    for i in range(0,len(packed),120000):
        (dst/f'{name}{i//120000+1}.luau').write_text('return "'+packed[i:i+120000]+'"\n')
    counts[name]=(len(packed)+119999)//120000
    print(name,len(packed))
(dst/'ChunkCounts.luau').write_text('return {'+', '.join(f'{key}={value}' for key,value in counts.items())+'}\n')
