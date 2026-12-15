const { neon } = require("@neondatabase/serverless");
const Stripe = require("stripe");
const { randomUUID } = require("crypto");

const sql = () => neon(process.env.DATABASE_URL);
const stripe = () => new Stripe(process.env.STRIPE_SECRET_KEY);

function send(res, status, body) {
  res.status(status).json(body);
}

function parseBody(req) {
  if (req.body && typeof req.body === "object") return Promise.resolve(req.body);
  return new Promise((resolve, reject) => {
    let raw = "";
    req.on("data", chunk => { raw += chunk; if (raw.length > 100_000) reject(new Error("Body too large")); });
    req.on("end", () => {
      try { resolve(JSON.parse(raw || "{}")); } catch { reject(new Error("Invalid JSON")); }
    });
    req.on("error", reject);
  });
}

async function releaseReservation(db, orderId) {
  await db`
    WITH cancelled AS (
      UPDATE orders SET status = 'cancelled', updated_at = now()
      WHERE id = ${orderId}::uuid AND status = 'pending_payment'
      RETURNING id
    )
    UPDATE product_variants pv
    SET stock_quantity = pv.stock_quantity + oi.quantity
    FROM order_items oi, cancelled c
    WHERE oi.order_id = c.id AND oi.variant_id = pv.id
  `;
}

module.exports = async function handler(req, res) {
  if (req.method !== "POST") return send(res, 405, { error: "Method not allowed" });
  if (!process.env.DATABASE_URL || !process.env.STRIPE_SECRET_KEY) {
    return send(res, 503, { error: "Payment service is not configured" });
  }
  const shippingRates = (process.env.STRIPE_SHIPPING_RATE_IDS || process.env.STRIPE_SHIPPING_RATE_ID || "")
    .split(",").map(value => value.trim()).filter(Boolean);
  if (!shippingRates.length) {
    return send(res, 503, { error: "Shipping rates have not been configured" });
  }

  let orderId;
  try {
    const body = await parseBody(req);
    if (!Array.isArray(body.items) || body.items.length < 1 || body.items.length > 20) {
      return send(res, 400, { error: "Invalid cart" });
    }

    const quantities = new Map();
    for (const item of body.items) {
      const id = String(item.variantId || "");
      const quantity = Number(item.quantity);
      if (!/^[0-9a-f-]{36}$/i.test(id) || !Number.isInteger(quantity) || quantity < 1 || quantity > 10) {
        return send(res, 400, { error: "Invalid product or quantity" });
      }
      quantities.set(id, (quantities.get(id) || 0) + quantity);
    }
    if (quantities.size > 20 || [...quantities.values()].some(q => q > 10)) {
      return send(res, 400, { error: "Cart quantity limit exceeded" });
    }

    const db = sql();
    const ids = [...quantities.keys()];
    const rows = await db`
      SELECT pv.id AS variant_id, pv.price_cents, pv.stock_quantity, pv.sku,
             pv.size, p.name AS product_name, p.status AS product_status
      FROM product_variants pv
      JOIN products p ON p.id = pv.product_id
      WHERE pv.id = ANY(${ids}::uuid[]) AND pv.active = true AND p.status = 'active'
    `;
    if (rows.length !== ids.length) return send(res, 400, { error: "One or more products are unavailable" });

    const byId = new Map(rows.map(row => [row.variant_id, row]));
    let subtotal = 0;
    for (const [id, quantity] of quantities) {
      const row = byId.get(id);
      if (!row || row.stock_quantity < quantity) return send(res, 409, { error: "Insufficient stock for one or more items" });
      subtotal += Number(row.price_cents) * quantity;
    }
    if (!Number.isSafeInteger(subtotal) || subtotal <= 0) return send(res, 400, { error: "Invalid order total" });

    orderId = randomUUID();
    const requestedIds = [...quantities.keys()];
    const requestedQuantities = requestedIds.map(id => quantities.get(id));
    const reservation = await db`
      WITH requested AS (
        SELECT * FROM unnest(${requestedIds}::uuid[], ${requestedQuantities}::int[]) AS x(variant_id, quantity)
      ),
      locked AS MATERIALIZED (
        SELECT pv.id, pv.stock_quantity, pv.active, p.status AS product_status
        FROM product_variants pv
        JOIN requested r ON r.variant_id = pv.id
        JOIN products p ON p.id = pv.product_id
        ORDER BY pv.id
        FOR UPDATE OF pv
      ),
      candidates AS (
        SELECT l.id FROM locked l
        JOIN requested r ON r.variant_id = l.id
        WHERE l.active = true AND l.product_status = 'active' AND l.stock_quantity >= r.quantity
      ),
      updated AS (
        UPDATE product_variants pv
        SET stock_quantity = pv.stock_quantity - r.quantity
        FROM requested r
        WHERE pv.id = r.variant_id
          AND pv.stock_quantity >= r.quantity
          AND pv.active = true
          AND (SELECT count(*) FROM candidates) = (SELECT count(*) FROM requested)
        RETURNING pv.id
      ),
      new_order AS (
        INSERT INTO orders (id, status, currency, subtotal_cents, total_cents, payment_provider)
        SELECT ${orderId}::uuid, 'pending_payment', 'EUR', ${subtotal}, ${subtotal}, 'stripe'
        WHERE (SELECT count(*) FROM updated) = (SELECT count(*) FROM requested)
        RETURNING id
      ),
      new_items AS (
        INSERT INTO order_items (order_id, variant_id, product_name, sku, size, quantity, unit_price_cents)
        SELECT o.id, pv.id, p.name, pv.sku, pv.size, r.quantity, pv.price_cents
        FROM new_order o
        JOIN requested r ON true
        JOIN product_variants pv ON pv.id = r.variant_id
        JOIN products p ON p.id = pv.product_id
        RETURNING id
      )
      SELECT (SELECT count(*) FROM new_order) AS order_created
    `;
    if (!reservation.length || Number(reservation[0].order_created) !== 1) {
      return send(res, 409, { error: "Stock changed. Please refresh your cart." });
    }

    const siteUrl = (process.env.SITE_URL || "https://castey-club.vercel.app").replace(/\/$/, "");
    const session = await stripe().checkout.sessions.create({
      mode: "payment",
      line_items: rows.map(row => ({
        price_data: {
          currency: "eur",
          unit_amount: Number(row.price_cents),
          product_data: { name: row.product_name + (row.size ? " — " + row.size : "") },
        },
        quantity: quantities.get(row.variant_id),
      })),
      shipping_address_collection: { allowed_countries: ["ES"] },
      shipping_options: shippingRates.map(id => ({ shipping_rate: id })),
      billing_address_collection: "required",
      phone_number_collection: { enabled: true },
      customer_creation: "always",
      metadata: { order_id: orderId },
      payment_intent_data: { metadata: { order_id: orderId } },
      success_url: siteUrl + "/?checkout=success&session_id={CHECKOUT_SESSION_ID}",
      cancel_url: siteUrl + "/?checkout=cancelled",
    }, { idempotencyKey: "castey-order-" + orderId });

    await db`UPDATE orders SET payment_reference = ${session.id}, updated_at = now() WHERE id = ${orderId}::uuid`;
    return send(res, 200, { checkoutUrl: session.url });
  } catch (error) {
    if (orderId && process.env.DATABASE_URL) {
      try { await releaseReservation(sql(), orderId); } catch (releaseError) { console.error("Stock release failed", releaseError); }
    }
    console.error("Stripe checkout error", error);
    return send(res, 500, { error: "Could not start secure checkout" });
  }
};
