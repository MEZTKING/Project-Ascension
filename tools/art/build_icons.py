"""Generate original icon masters and transparent PNG exports with CairoSVG."""
import pathlib
import cairosvg
root=pathlib.Path(__file__).resolve().parents[2]
out=root/'art/generated/icons';out.mkdir(parents=True,exist_ok=True)
icons={
 'flame':('#ff8c43','<path d="M64 16 C82 42 100 48 100 77 A36 36 0 0 1 28 77 C28 60 43 48 48 36 Q49 55 60 58 Q73 40 64 16Z"/><path fill="#ffe2a0" d="M64 66 Q88 88 64 105 Q42 92 64 66Z"/>'),
 'lightning':('#80caff','<path d="M70 12 L28 72 H58 L48 116 L101 50 H72 L88 12Z"/>'),
 'plasma':('#bd87ff','<circle cx="64" cy="64" r="20"/><ellipse cx="64" cy="64" rx="49" ry="19" fill="none" stroke-width="6" transform="rotate(45 64 64)"/><ellipse cx="64" cy="64" rx="49" ry="19" fill="none" stroke-width="6" transform="rotate(-45 64 64)"/>'),
 'kitsune':('#70e9ce','<path d="M22 18 L50 40 Q64 34 78 40 L106 18 L100 78 L64 112 L28 78Z"/><path fill="#233b40" d="M36 62 L56 70 L43 76Z M92 62 L72 70 L85 76Z M56 90 L72 90 L64 98Z"/>'),
 'ring':('#e5b65d','<circle cx="64" cy="77" r="32" fill="none" stroke-width="13"/><path fill="#91d8ce" d="M43 32 L55 18 H73 L85 32 L64 54Z"/>'),
 'cloak':('#7a9fa1','<path d="M46 20 L82 20 L110 105 Q64 119 18 105Z"/><path fill="#d2ac68" d="M46 20 L64 48 L82 20 L75 15 H53Z"/><path fill="none" stroke-width="3" d="M64 48 L52 105 M64 48 L76 105"/>'),
 'sword':('#c5d5e5','<path d="M100 14 L108 20 L102 39 L49 92 L36 79 L89 26Z"/><path fill="#be9753" d="M27 67 L61 101 L53 109 L19 75Z"/><path fill="#63564a" d="M34 88 L44 98 L23 119 L13 109Z"/>'),
 'ore':('#aab7b4','<path d="M16 79 L35 35 L77 20 L111 52 L104 99 L58 114Z"/><path fill="#697e80" d="M35 35 L58 68 L77 20Z M58 68 L104 99 L58 114Z"/><path fill="#d6e0d9" d="M58 68 L111 52 L77 20Z"/>')
}
for key,(color,shape) in icons.items():
    svg=f'<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128"><g fill="{color}" stroke="{color}" stroke-linejoin="round" stroke-linecap="round">{shape}</g></svg>'
    (out/f'{key}.svg').write_text(svg)
    cairosvg.svg2png(bytestring=svg.encode(),write_to=str(out/f'{key}.png'))
print(f'Generated {len(icons)} icon masters and PNGs')
