const { valid, send } = require('../../lib/admin-auth')
module.exports = (req, res) => {
  if (req.method !== 'GET') return send(res, 405, { authenticated: false, error: 'Método no permitido.' })
  return send(res, 200, { authenticated: valid(req) })
}
