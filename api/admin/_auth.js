const crypto = require('node:crypto')
const COOKIE = 'castelier_admin'
const HOURS = 8
function secret() { return process.env.CASTELIER_ADMIN_SECRET || '' }
function sign(value) { return crypto.createHmac('sha256', secret()).update(value).digest('hex') }
function valid(req) {
  if (!secret()) return false
  const raw = (req.headers.cookie || '').split(';').map(v => v.trim()).find(v => v.startsWith(COOKIE + '='))
  if (!raw) return false
  const token = decodeURIComponent(raw.slice(COOKIE.length + 1))
  const parts = token.split('.'), expires = parts[0], signature = parts[1]
  if (!expires || !signature || Number(expires) < Date.now()) return false
  const expected = sign(expires), a = Buffer.from(signature), b = Buffer.from(expected)
  return a.length === b.length && crypto.timingSafeEqual(a, b)
}
function setCookie(res, value, maxAge) {
  res.setHeader('Set-Cookie', COOKIE + '=' + value + '; HttpOnly; Secure; SameSite=Strict; Path=/; Max-Age=' + maxAge)
}
function sameOrigin(req) {
  const origin = req.headers.origin
  if (!origin) return true
  try { return new URL(origin).host === req.headers.host } catch { return false }
}
function send(res, status, body) {
  res.setHeader('Cache-Control', 'no-store, private')
  res.setHeader('Content-Type', 'application/json; charset=utf-8')
  res.statusCode = status
  res.end(JSON.stringify(body))
}
module.exports = { COOKIE, HOURS, secret, sign, valid, setCookie, sameOrigin, send }
