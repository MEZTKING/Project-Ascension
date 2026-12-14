import json,pathlib
root=pathlib.Path(__file__).resolve().parents[2]
m=json.loads((root/'art/manifest.json').read_text())
lines=['-- Generated from art/manifest.json; do not edit.','return {']
for a in m['materials']:
    if a['status']!='approved': continue
    ids=a['assetIds']
    fields=', '.join(f'{k}="rbxassetid://{int(ids[k])}"' for k in ('albedo','normal','roughness','metalness'))
    lines.append(f' {a["key"]}={{ {fields}, studsPerTile={float(a["studsPerTile"])} }},')
lines.append('}')
(root/'src/shared/ArtAssetRegistry.luau').write_text('\n'.join(lines)+'\n')
