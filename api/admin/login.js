const crypto = require('node:crypto')
const { HOURS, secret, sign, setCookie, sameOrigin, send } = require('../../lib/admin-auth')
const attempts = new Map()
module.exports = (req, res) => {
  if (req.method !== 'POST') return send(res, 405, { authenticated: false, error: 'Método no permitido.' })
  if (!sameOrigin(req)) return send(res, 403, { authenticated: false, error: 'Origen no permitido.' })
  const password = process.env.CASTELIER_ADMIN_PASSWORD
  if (!password || !secret()) return send(res, 503, { authenticated: false, error: 'Acceso administrativo no configurado. Contacta con el propietario.' })
  const ip = req.headers['x-forwarded-for'] || 'unknown'
  const now = Date.now()
  const record = attempts.get(ip) || { count: 0, reset: now + 15 * 60 * 1000 }
  if (record.reset < now) { record.count = 0; record.reset = now + 15 * 60 * 1000 }
  if (record.count >= 8) return send(res, 429, { authenticated: false, error: 'Demasiados intentos. Espera 15 minutos.' })
  const submitted = typeof req.body?.password === 'string' ? req.body.password : ''
  const a = Buffer.from(submitted), b = Buffer.from(password)
  const ok = a.length === b.length && crypto.timingSafeEqual(a, b)
  if (!ok) { record.count += 1; attempts.set(ip, record); return send(res, 401, { authenticated: false, error: 'Contraseña incorrecta.' }) }
  attempts.delete(ip)
  const expires = String(now + HOURS * 60 * 60 * 1000)
  setCookie(res, expires + '.' + sign(expires), HOURS * 60 * 60)
  return send(res, 200, { authenticated: true })
}
