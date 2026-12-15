const { neon } = require("@neondatabase/serverless");
const Stripe = require("stripe");

const stripe = new Stripe(process.env.STRIPE_SECRET_KEY);

function rawBody(req) {
  return new Promise((resolve, reject) => {
    const chunks = [];
    req.on("data", chunk => chunks.push(Buffer.from(chunk)));
    req.on("end", () => resolve(Buffer.concat(chunks)));
    req.on("error", reject);
  });
}

module.exports = async function handler(req, res) {
  if (req.method !== "POST") return res.status(405).send("Method not allowed");
  if (!process.env.DATABASE_URL || !process.env.STRIPE_WEBHOOK_SECRET) {
    return res.status(503).send("Webhook is not configured");
  }

  let event;
  try {
    const body = await rawBody(req);
    event = stripe.webhooks.constructEvent(body, req.headers["stripe-signature"], process.env.STRIPE_WEBHOOK_SECRET);
  } catch (error) {
    console.error("Stripe webhook signature verification failed", error.message);
    return res.status(400).send("Invalid signature");
  }

  const db = neon(process.env.DATABASE_URL);
  try {
    if (event.type === "checkout.session.completed" || event.type === "checkout.session.async_payment_succeeded") {
      const session = event.data.object;
      if (session.payment_status !== "paid") return res.status(200).json({ received: true });
      const orderId = session.metadata && session.metadata.order_id;
      if (!orderId) return res.status(400).send("Missing order reference");

      const email = session.customer_details && session.customer_details.email;
      const name = session.customer_details && session.customer_details.name;
      const phone = session.customer_details && session.customer_details.phone;
      const shipping = session.shipping_details && session.shipping_details.address;
      const billing = session.customer_details && session.customer_details.address;
      const shippingJson = shipping ? JSON.stringify({
        name: session.shipping_details.name || name || null,
        phone: phone || null,
        address: shipping,
      }) : null;
      const billingJson = billing ? JSON.stringify({ name: name || null, address: billing }) : null;

      await db`
        WITH customer_row AS (
          INSERT INTO customers (email, full_name, phone)
          SELECT ${email || null}, ${name || null}, ${phone || null}
          WHERE ${email || null} IS NOT NULL
          ON CONFLICT (email) DO UPDATE SET
            full_name = COALESCE(EXCLUDED.full_name, customers.full_name),
            phone = COALESCE(EXCLUDED.phone, customers.phone),
            updated_at = now()
          RETURNING id
        )
        UPDATE orders SET
          customer_id = COALESCE((SELECT id FROM customer_row), customer_id),
          status = CASE WHEN status = 'pending_payment' THEN 'paid' ELSE status END,
          currency = UPPER(COALESCE(${session.currency || "eur"}, 'eur')),
          subtotal_cents = COALESCE(${session.amount_subtotal}, subtotal_cents),
          shipping_cents = COALESCE(${session.total_details && session.total_details.amount_shipping}, shipping_cents),
          total_cents = COALESCE(${session.amount_total}, total_cents),
          payment_provider = 'stripe',
          payment_reference = ${session.id},
          shipping_address = COALESCE(${shippingJson}::jsonb, shipping_address),
          billing_address = COALESCE(${billingJson}::jsonb, billing_address),
          updated_at = now()
        WHERE id = ${orderId}::uuid
      `;
    } else if (event.type === "checkout.session.expired") {
      const session = event.data.object;
      const orderId = session.metadata && session.metadata.order_id;
      if (orderId) {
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
    }
    return res.status(200).json({ received: true });
  } catch (error) {
    console.error("Stripe webhook processing failed", error);
    return res.status(500).send("Webhook processing failed");
  }
};

module.exports.config = { api: { bodyParser: false } };
