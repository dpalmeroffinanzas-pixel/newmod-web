#!/bin/sh
set -e
sed -i 's/forma propia de vivir el golf/una forma propia de vivir cada dÃ­a/g' newmod-web/index.html
sed -i 's/una una forma/una forma/g' newmod-web/index.html
sed -i 's/The Art of the Game/The Art of Everyday/g' newmod-web/index.html
python3 - <<'PY'
from pathlib import Path
import re
p=Path('newmod-web/src/App.tsx'); s=p.read_text()
s,n=re.subn(r'\n\s*<section className="intro-strip">.*?(?=\n\s*<section className="collection)', '\n\n', s, count=1, flags=re.S)
if n: p.write_text(s)
s=p.read_text().replace('<img src={p.image} alt={p.name} loading="lazy"/>','<img src={p.image} alt={p.name} loading="lazy" decoding="async"/>'); p.write_text(s)
PY
echo 'LyogQ0FTVEVMSUVSIGVkaXRvcmlhbCAvIG1vYmlsZSAqLwpodG1sLGJvZHksI3Jvb3R7d2lkdGg6MTAwJTttYXgtd2lkdGg6MTAwJTtvdmVyZmxvdy14OmNsaXB9KiwqOjpiZWZvcmUsKjo6YWZ0ZXJ7bWluLXdpZHRoOjB9aW1ne21heC13aWR0aDoxMDAlfQouaGVyby1iZ3tiYWNrZ3JvdW5kLWltYWdlOmxpbmVhci1ncmFkaWVudCg5MGRlZyxyZ2JhKDEzLDI1LDIwLC43NikscmdiYSgxMywyNSwyMCwuMzgpIDQ2JSxyZ2JhKDEzLDI1LDIwLC4wOCkpLHVybCgiaHR0cHM6Ly9pbWFnZXMudW5zcGxhc2guY29tL3Bob3RvLTE1MTU4ODY2NTc2MTMtOWYzNTE1YjBjNzhmP2F1dG89Zm9ybWF0JmZpdD1jcm9wJnc9MjAwMCZxPTkwIikhaW1wb3J0YW50O2JhY2tncm91bmQtcG9zaXRpb246Y2VudGVyIDM2JSFpbXBvcnRhbnQ7YmFja2dyb3VuZC1zaXplOmNvdmVyIWltcG9ydGFudDthbmltYXRpb246Y2FzdGVsaWVyRHJpZnQgMjRzIGVhc2UtaW4tb3V0IGluZmluaXRlIGFsdGVybmF0ZSFpbXBvcnRhbnR9CkBrZXlmcmFtZXMgY2FzdGVsaWVyRHJpZnR7ZnJvbXt0cmFuc2Zvcm06c2NhbGUoMS4wMTUpfXRve3RyYW5zZm9ybTpzY2FsZSgxLjA4KSB0cmFuc2xhdGVYKC0xJSl9fQouY29sbGVjdGlvb¶»§q«^