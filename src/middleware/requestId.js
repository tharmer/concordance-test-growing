module.exports.requestId = (req, res, next) => { req.id = Date.now().toString(36); next(); };
