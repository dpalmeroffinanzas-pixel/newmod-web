const { neon } = require('@neondatabase/serverless')
const { valid, send, sameOrigin } = require('../../lib/admin-auth')
const db = () => {
  if (!process.env.DATABASE_URL) throw new Error('DATABASE_URL no configurada')
  return neon(process.env.DATABASE_URL)
}
module.exports = async (req, res) => {
  if (!valid(req)) return send(res, 401, { error: 'Sesión no válida.' })
  if (req.method === 'GET') {
    try {
      const sql = db()
      const [overview, products, reviews, visitors, carts, orders, events, customers, recommendations] = await Promise.all([
        sql`SELECT (SELECT count(*)::int FROM products) AS products, (SELECT count(*)::int FROM customers) AS customers, (SELECT count(*)::int FROM orders) AS orders, (SELECT count(*)::int FROM carts WHERE status='active') AS active_carts, (SELECT count(*)::int FROM visitor_sessions WHERE last_seen_at > now() - interval '5 minutes') AS live_visitors, (SELECT coalesce(sum(total_cents),0)::bigint FROM orders WHERE status IN ('paid','processing','shipped','delivered')) AS revenue_cents`,
        sql`SELECT p.id,p.slug,p.name,p.category,p.status,p.featured,p.image_url, p.created_at, coalesce(json_agg(json_build_object('id',v.id,'sku',v.sku,'size',v.size,'color',v.color,'price_cents',v.price_cents,'stock_quantity',v.stock_quantity) ORDER BY v.size) FILTER (WHERE v.id IS NOT NULL),'[]') AS variants FROM products p LEFT JOIN product_variants v ON v.product_id=p.id GROUP BY p.id ORDER BY p.created_at DESC LIMIT 100`,
        sql`SELECT r.id,r.author_name,r.rating,r.title,r.body,r.status,r.created_at,p.name AS product_name FROM reviews r LEFT JOIN products p ON p.id=r.product_id ORDER BY r.created_at DESC LIMIT 100`,
        sql`SELECT session_id,current_path,referrer,country_code,started_at,last_seen_at FROM visitor_sessions WHERE last_seen_at > now() - interval '24 hours' ORDER BY last_seen_at DESC LIMIT 100`,
        sql`SELECT c.id,c.session_id,c.status,c.last_activity_at,count(ci.id)::int AS items,coalesce(sum(ci.quantity*ci.unit_price_cents),0)::bigint AS total_cents FROM carts c LEFT JOIN cart_items ci ON ci.cart_id=c.id GROUP BY c.id ORDER BY c.last_activity_at DESC LIMIT 100`,
        sql`SELECT id,order_number,status,currency,total_cents,created_at FROM orders ORDER BY created_at DESC LIMIT 100`,
        sql`SELECT event_name,count(*)::int AS total FROM analytics_events WHERE created_at > now()-interval '7 days' GROUP BY event_name ORDER BY total DESC LIMIT 12`,\n        sql`SELECT id,email,full_name,phone,created_at FROM customers ORDER BY created_at DESC LIMIT 100`,\n        sql`SELECT p.slug,p.name,count(*)::int AS add_to_carts FROM analytics_events e JOIN products p ON p.slug=e.metadata->>'slug' WHERE e.event_name='add_to_cart' AND e.created_at>now()-interval '30 days' GROUP BY p.id ORDER BY add_to_carts DESC LIMIT 10`
      ])
      return send(res, 200, { overview: overview[0], products, reviews, visitors, carts, orders, events, customers, recommendations })
    } catch (e) { return send(res, 500, { error: 'No se pudieron cargar los datos.', detail: process.env.NODE_ENV === 'development' ? e.message : undefined }) }
  }
  if (req.method !== 'POST' || !sameOrigin(req)) return send(res, 405, { error: 'Método no permitido.' })
  try {
    const sql = db(), b = req.body || {}
    if (b.action === 'review_status') {
      if (!['published','rejected','pending'].includes(b.status)) return send(res,400,{error:'Estado no válido.'})
      const rows = await sql`UPDATE reviews SET status=${b.status} WHERE id=${b.id} RETURNING id`
      return send(res, 200, { ok: true, rows: rows.length })
    }
    if (b.action === 'product_save') {
      const name = String(b.name || '').trim(), slug = String(b.slug || '').trim().toLowerCase()
      const price = Math.round(Number(b.price) * 100)
      if (!name || !/^[a-z0-9-]{2,90}$/.test(slug) || !Number.isInteger(price) || price < 0) return send(res,400,{error:'Revisa nombre, slug y precio.'})
      const rows = await sql`INSERT INTO products(slug,name,description,category,status,featured,image_url) VALUES(${slug},${name},${String(b.description||'')},${String(b.category||'Apparel')},${b.status==='active'?'active':'draft'},${!!b.featured},${String(b.image_url||'')}) ON CONFLICT(slug) DO UPDATE SET name=EXCLUDED.name,description=EXCLUDED.description,category=EXCLUDED.category,status=EXCLUDED.status,featured=EXCLUDED.featured,image_url=EXCLUDED.image_url,updated_at=now() RETURNING id,slug,name`
      for (const size of ['XS','S','M','L','XL','XXL']) await sql`INSERT INTO product_variants(product_id,sku,size,price_cents,stock_quantity) VALUES(${rows[0].id},${slug.toUpperCase().replace(/[^A-Z0-9]/g,'')+'-'+size},${size},${price},0) ON CONFLICT(product_id,size,color) DO UPDATE SET price_cents=EXCLUDED.price_cents`
      return send(res,200,{ok:true,product:rows[0]})
    }
    if (b.action === 'inventory') {
      const delta = Number(b.delta), variantId = String(b.variant_id||'')
      if (!Number.isInteger(delta) || delta === 0 || !variantId) return send(res,400,{error:'Movimiento de stock no válido.'})
      const rows = await sql`UPDATE product_variants SET stock_quantity=stock_quantity+${delta} WHERE id=${variantId} AND stock_quantity+${delta} >= 0 RETURNING id,stock_quantity`
      if (!rows.length) return send(res,409,{error:'No existe la variante o el stock quedaría negativo.'})
      await sql`INSERT INTO inventory_movements(variant_id,quantity_delta,reason,reference) VALUES(${variantId},${delta},${String(b.reason||'Ajuste desde panel')},'admin-panel')`
      return send(res,200,{ok:true,variant:rows[0]})
    }
    if (b.action === 'settings') {
      const key = String(b.key||'').trim()
      if (!/^[a-z0-9_.-]{2,80}$/.test(key)) return send(res,400,{error:'Clave no válida.'})
      await sql`INSERT INTO site_settings(key,value) VALUES(${key},${JSON.stringify(b.value ?? null)}::jsonb) ON CONFLICT(key) DO UPDATE SET value=EXCLUDED.value,updated_at=now()`
      return send(res,200,{ok:true})
    }
    return send(res,400,{error:'Acción desconocida.'})
  } catch (e) { return send(res,500,{error:'No se pudo guardar el cambio.'}) }
}
