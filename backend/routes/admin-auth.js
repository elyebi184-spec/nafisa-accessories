const express = require("express");
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const pool = require("../database");

const router = express.Router();

router.post("/admin/login", async (req, res) => {
  try {
    const { phone, password } = req.body;

    if (
      typeof phone !== "string" ||
      typeof password !== "string" ||
      !phone.trim() ||
      !password
    ) {
      return res.status(400).json({
        success: false,
        message: "شماره موبایل و رمز عبور الزامی است"
      });
    }

    if (!process.env.JWT_SECRET) {
      return res.status(500).json({
        success: false,
        message: "تنظیمات امنیتی سرور کامل نیست"
      });
    }

    const result = await pool.query(
      `SELECT id, full_name, phone, password_hash, role, is_active
       FROM users
       WHERE phone = $1`,
      [phone.trim()]
    );

    const user = result.rows[0];

    if (
      !user ||
      user.role !== "admin" ||
      !user.is_active ||
      !user.password_hash
    ) {
      return res.status(401).json({
        success: false,
        message: "شماره موبایل یا رمز عبور نادرست است"
      });
    }

    const validPassword = await bcrypt.compare(
      password,
      user.password_hash
    );

    if (!validPassword) {
      return res.status(401).json({
        success: false,
        message: "شماره موبایل یا رمز عبور نادرست است"
      });
    }

    const token = jwt.sign(
      { userId: user.id },
      process.env.JWT_SECRET,
      { expiresIn: "8h" }
    );

    res.json({
      success: true,
      message: "ورود مدیر موفق بود",
      token,
      user: {
        id: user.id,
        full_name: user.full_name,
        phone: user.phone,
        role: user.role
      }
    });
  } catch (error) {
    console.error("Admin login error:", error.message);
    res.status(500).json({
      success: false,
      message: "خطا در ورود مدیر"
    });
  }
});

module.exports = router;
