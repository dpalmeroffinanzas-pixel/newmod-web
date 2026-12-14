const { neon } = require('@neondatabase/serverless')
module.exports = async (req,res) => {
  res.setHeader('Cache-Control','no-store')
  res.setHeader('Content-Type','application/json; charset=utf-8')
  if (req.method !== 'POST') { res.statusCode=405; return res.end(JSON.stringify({ok:false})) }
  try {
    const b=req.body||{}, session=String(b.session_id||'').slice(0,80), path=String(b.path||'/').slice(0,300)
    const allowed=['page_view','product_view','add_to_cart','newsletter_signup','heartbeat']
    if (!/^[a-zA-Z0-9_-]{12,80}$/.test(session) || !allowed.includes(b.event_name)) {res.statusCode=400;return res.end(JSON.stringify({ok:false}))}
    const sql=neon(process.env.DATABASE_URL)
    await sql`INSERT INTO visitor_sessions(session_id,current_path,referrer,last_seen_at) VALUES(${session},${path},${String(b.referrer||'').slice(0,300)},now()) ON CONFLICT(session_id) DO UPDATE SET current_path=EXCLUDED.current_path,last_seen_at=now()`
    const meta=b.metadata||{}
    if (b.event_name !== 'heartbeat') await sql`INSERT INTO analytics_events(session_id,event_name,path,metadata) VALUES(${session},${b.event_name},${path},${JSON.stringify(meta)}::jsonb)`
    if (b.event_name==='add_to_cart' && typeof meta.slug==='string' && typeof meta.size==='string') {
      const carts=await sql`INSERT INTO carts(session_id,status,last_activity_at) VALUES(${session},'active',now()) ON CONFLICT(session_id) DO UPDATE SET last_activity_at=now(),status='active' RETURNING id`
      const variants=await sql`SELECT v.id FROM product_variants v JOIN products p ON p.id=v.product_id WHERE p.slug=${meta.slug} AND v.size=${meta.size} LIMIT 1`
      if (variants.length) await sql`INSERT INTO cart_items(cart_id,variant_id,quantity,unit_price_cents) VALUES(${carts[0].id},${variants[0].id},1,${Math.max(0,Math.min(1000000,Number(meta.price_cents)||0))}) ON CONFLICT(cart_id,variant_id) DO UPDATE SET quantity=cart_items.quantity+1`
    }
    res.statusCode=202;res.end(JSON.stringify({ok:true}))
  } catch(e) {res.statusCode=202;res.end(JSON.stringify({ok:false}))}
}