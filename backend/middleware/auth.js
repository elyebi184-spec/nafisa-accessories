const jwt = require("jsonwebtoken");
const pool = require("../database");

async function requireAdmin(req, res, next) {
  try {
    const authHeader = req.headers.authorization;

    if (!authHeader || !authHeader.startsWith("Bearer ")) {
      return res.status(401).json({
        success: false,
        message: "ابتدا وارد حساب کاربری شوید"
      });
    }

    const token = authHeader.slice(7);
    const decoded = jwt.verify(token, process.env.JWT_SECRET);

    const result = await pool.query(
      "SELECT id, role, is_active FROM users WHERE id = $1",
      [decoded.userId]
    );

    if (
      result.rows.length === 0 ||
      !result.rows[0].is_active ||
      result.rows[0].role !== "admin"
    ) {
      return res.status(403).json({
        success: false,
        message: "دسترسی مدیر مورد تأیید نیست"
      });
    }

    req.user = result.rows[0];
    next();
  } catch (error) {
    return res.status(401).json({
      success: false,
      message: "توکن نامعتبر یا منقضی شده است"
    });
  }
}

module.exports = { requireAdmin };
