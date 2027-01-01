"""Transforme Orbite.html (version PC) en page pour l'appli iPhone, format paysage."""
import pathlib, sys
ici = pathlib.Path(__file__).parent
s = pathlib.Path(sys.argv[1]).read_text(encoding='utf8')
if s.startswith('<!-- Orbite-1'): s = s.split('\n', 1)[1]
for a, b in {'__MARQUE__': 'Designer-Web', '__INSTA__': 'designerwebfr', '__ID__': 'orbite'}.items(): s = s.replace(a, b)
def remplacer(a, b):
    global s
    if s.count(a) != 1: raise SystemExit(f'Repère introuvable : {a[:60]}')
    s = s.replace(a, b)
remplacer('content="width=device-width, initial-scale=1"', 'content="width=device-width, initial-scale=1, maximum-scale=1, viewport-fit=cover"')
remplacer('g.fillText(Math.round(u*100)', 'if(h>480)g.fillText(Math.round(u*100)')
i = s.rindex('</style>'); s = s[:i] + (ici / 'iphone.css').read_text(encoding='utf8') + s[i:]
i = s.index('<script>'); s = s[:i] + '<script>' + (ici / 'avant.js').read_text(encoding='utf8') + '</script>' + s[i:]
i = s.rindex('</script>'); s = s[:i + 9] + '<script>' + (ici / 'apres.js').read_text(encoding='utf8') + '</script>' + s[i + 9:]
(ici.parent / 'Orbite' / 'index.html').write_text(s, encoding='utf8')
print('Page iPhone écrite :', len(s), 'caractères')
