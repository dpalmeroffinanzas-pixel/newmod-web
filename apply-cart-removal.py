from pathlib import Path

app = Path("newmod-web/src/App.tsx")
css_target = Path("newmod-web/src/styles.css")
css_source = Path("cart-remove.css")
s = app.read_text(encoding="utf-8")

state_anchor = "  const [cartOpen, setCartOpen] = useState(false)\n"
state_line = "  const [pendingRemoval, setPendingRemoval] = useState<{ product: Product; size: string } | null>(null)\n"
if "pendingRemoval" not in s:
    if state_anchor not in s:
        raise SystemExit("Cart state anchor not found; refusing unsafe patch")
    s = s.replace(state_anchor, state_anchor + state_line, 1)

old_qty = '<div className="qty"><button onClick={() => changeQty(item.product.id, item.size, -1)}><Minus size={13}/></button><span>{item.qty}</span><button onClick={() => changeQty(item.product.id, item.size, 1)}><Plus size={13}/></button></div>'
new_qty = '<div className="cart-item-actions"><div className="qty"><button aria-label="Reducir unidades" onClick={() => changeQty(item.product.id, item.size, -1)}><Minus size={13}/></button><span>{item.qty}</span><button aria-label="Aumentar unidades" onClick={() => changeQty(item.product.id, item.size, 1)}><Plus size={13}/></button></div><button className="cart-remove-btn" onClick={() => setPendingRemoval({ product: item.product, size: item.size })}>Quitar</button></div>'
if 'className="cart-remove-btn"' not in s:
    if old_qty not in s:
        raise SystemExit("Cart quantity markup not found; refusing unsafe patch")
    s = s.replace(old_qty, new_qty, 1)

modal = """      {pendingRemoval && <div className="remove-confirm-layer" role="presentation" onMouseDown={e => { if (e.target === e.currentTarget) setPendingRemoval(null) }}>
        <section className="remove-confirm" role="dialog" aria-modal="true" aria-labelledby="remove-confirm-title">
          <button className="remove-confirm-close" aria-label="Cerrar" onClick={() => setPendingRemoval(null)}><X size={17}/></button>
          <p className="eyebrow dark">GESTIÓN DE BOLSA</p>
          <h2 id="remove-confirm-title">¿Quitar este artículo?</h2>
          <p className="remove-confirm-product">{pendingRemoval.product.name} · Talla {pendingRemoval.size}</p>
          <p className="remove-confirm-copy">El artículo se eliminará de tu selección.</p>
          <div className="remove-confirm-actions">
            <button className="remove-cancel-btn" onClick={() => setPendingRemoval(null)}>Conservar</button>
            <button className="remove-accept-btn" onClick={() => { setCart(current => current.filter(item => !(item.product.id === pendingRemoval.product.id && item.size === pendingRemoval.size))); setPendingRemoval(null) }}>Sí, quitar</button>
          </div>
        </section>
      </div>}
"""
if "remove-confirm-title" not in s:
    marker = "      <AnalyticsConsent />"
    if marker not in s:
        raise SystemExit("Storefront insertion point not found; refusing unsafe patch")
    s = s.replace(marker, modal + marker, 1)

app.write_text(s, encoding="utf-8")
css = css_target.read_text(encoding="utf-8")
if "Casteyen Club — minimal cart removal and confirmation" not in css:
    css_target.write_text(css.rstrip() + "\n\n" + css_source.read_text(encoding="utf-8") + "\n", encoding="utf-8")
print("Cart removal and confirmation patch applied")
