const { setCookie, sameOrigin, send } = require('../../lib/admin-auth')
module.exports = (req, res) => {
  if (req.method !== 'POST') return send(res, 405, { ok: false })
  if (!sameOrigin(req)) return send(res, 403, { ok: false })
  setCookie(res, '', 0)
  return send(res, 200, { ok: true })
}
