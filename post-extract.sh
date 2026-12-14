#!/bin/sh
set -e
sed -i 's/forma propia de vivir el golf/una forma propia de vivir cada d√≠a/g' newmod-web/index.html
sed -i 's/una una forma/una forma/g' newmod-web/index.html
sed -i 's/The Art of the Game/The Art of Everyday/g' newmod-web/index.html
python3 - <<'PY'
from pathlib import Path
import re
p=Path('newmod-web/src/App.tsx'); s=p.read_text()
s,n=re.subn(r'\n\s*<section className="intro-strip">.*?(?=\n\s*<section className="collection)', '\n\n', s, count=1, flags=re.S)
if n: p.write_text(s)
p=Path('newmod-web/src/App.tsx'); s=p.read_text().replace('<img src={p.image} alt={p.name} loading="lazy"/>','<img src={p.image} alt={p.name} loading="lazy" decoding="async"/>'); p.write_text(s)
PY
cat >> newmod-web/src/styles.css <<'CSS'
/* Editorial image, spacing, motion and responsive layout */
:root{--paper:#f5f2eb;--ink:#171916;--navy:#17251f;--beige:#ded5c7}
html,body,#root{width:100%;max-width:100%;min-height:100%;margin:0;overflow-x:clip}body{background:var(--paper)}#root{overflow-x:clip}*,*::before,*::after{min-width:0}img,video,svg{max-width:100%}
.hero{isolation:isolate}.hero-bg{background-image:linear-gradient(90deg,rgba(13,25,20,.76),rgba(13,25,20,.38) 46%,rgba(13,25,20,.08)),url('https://images.unsplash.com/photo-1515886657613-9f3515b0c78f?auto=format&fit=crop&w=2000&q=90')!important;background-position:center 36%!important;background-size:cover!important;animation:castelierDrift 24s ease-in-out infinite alternate!important;will-change:transform}
@keyframes castelie∂ªßq´^