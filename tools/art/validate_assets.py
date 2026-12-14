import json, pathlib, struct, hashlib
root=pathlib.Path(__file__).resolve().parents[2]
m=json.loads((root/'art/manifest.json').read_text())
assert m['resolution'] in (256,512,1024)
seen=set(); report={}
for a in m['materials']:
    key=a['key']
    assert key.isidentifier() and key not in seen
    seen.add(key)
    assert 0<=a['roughness']<=1 and 0<=a['metalness']<=1 and a['studsPerTile']>0
    assert a['status'] in ('draft','approved')
    for kind in ('albedo','normal','roughness','metalness'):
        data=(root/'art/generated'/f'{key}_{kind}.png').read_bytes()
        assert data[:8]==b'\x89PNG\r\n\x1a\n'
        assert struct.unpack('>II',data[16:24])==(m['resolution'],)*2
        report[f'{key}_{kind}']=hashlib.sha256(data).hexdigest()
        if a['status']=='approved':
            assert str(a['assetIds'].get(kind,'')).isdigit() and int(a['assetIds'][kind])>0
(root/'art/generated/checksums.json').write_text(json.dumps(report,indent=2))
print(f'Validated {len(report)} texture maps')
