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
python3 - <<'PY'
from pathlib import Path
p=Path('newmod-web/src/AdminPanel.tsx')
s=p.read_text()
old1 = """{tab==='customers'&&<div className="admin-panel-card"><h3>Clientes</h3><Empty text="No hay clientes registrados. Los datos personales no se recopilan hasta habilitar un proceso de compra con base legal y privacidad." /></div>}"""
new1 = """{tab==='customers'&&<DataTable rows={data.customers||[]} columns={['full_name','email','phone','created_at']} empty="No hay clientes registrados; se completará cuando exista registro o checkout."/>}"""
old2 = """{tab==='recommendations'&&<div className="admin-panel-card"><h3>Asistente de recomendaciones</h3><p className="admin-muted">Módulo preparado para recomendaciones basadas en catálogo, stock y comportamiento consentido. No genera consejos ni cifras hasta disponer de datos suficientes.</p><Empty text="Aún no hay recomendaciones registradas." /></div>}"""
new2 = """{tab==='recommendations'&&<div className="admin-panel-card"><h3>Productos con mayor intención de compra</h3><p className="admin-muted">Señales reales de carritos con analítica consentida en los últimos 30 días.</p>{(data.recommendations||[]).map((r:any,i:number)=><div className="admin-data-row" key={r.slug}><span>{i+1}. {r.name}</span><b>{r.add_to_carts} añadidos</b></div>)}{!(data.recommendations||[]).length&&<Empty text="Todavía no hay señales suficientes; aparecerán cuando los visitantes acepten analítica y añadan productos al carrito."/>}</div>}"""
if old1 not in s or old2 not in s: raise SystemExit('admin section anchor missing')
p.write_text(s.replace(old1,new1).replace(old2,new2))
PY
python3 - <<'PY'
from pathlib import Path
p=Path('newmod-web/src/AdminPanel.tsx')
s=p.read_text()
old = "events?: any[] }"
new = "events?: any[]; customers?: any[]; recommendations?: any[] }"
if old not in s: raise SystemExit('payload type anchor missing')
p.write_text(s.replace(old,new,1))
PY
