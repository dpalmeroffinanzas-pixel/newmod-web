#!/bin/sh
set -e
sed -i 's/forma propia de vivir el golf/una forma propia de vivir cada día/g' newmod-web/index.html
sed -i 's/una una forma/una forma/g' newmod-web/index.html
sed -i 's/The Art of the Game/The Art of Everyday/g' newmod-web/index.html
sed -i 's/heritage golf, quiet luxury/modern lifestyle, quiet luxury/g' newmod-web/src/styles.css
python3 - <<'PY'
from pathlib import Path
p=Path('newmod-web/src/App.tsx')
s=p.read_text()
old = """    fetch('/api/track', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ session_id: id, event_name: 'page_view', path: location.pathname, referrer: document.referrer }) }).catch(() => {})
  }, [accepted])"""
new = """    const send = (event_name: string) => fetch('/api/track', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ session_id: id, event_name, path: location.pathname, referrer: document.referrer }) }).catch(() => {})
    send('page_view')
    const heartbeat = window.setInterval(() => send('heartbeat'), 60000)
    return () => window.clearInterval(heartbeat)
  }, [accepted])"""
if old not in s: raise SystemExit('analytics tracking block not found')
p.write_text(s.replace(old,new))
PY
