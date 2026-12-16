const express = require("express");
const router = express.Router();
const pool = require("../database");

// دریافت دسته‌بندی‌های فعال
router.get("/categories", async (req, res) => {
  try {
    const result = await pool.query(`
      SELECT id, name, slug, description
      FROM categories
      WHERE is_active = TRUE
      ORDER BY id
    `);

    res.json({
      success: true,
      data: result.rows
    });
  } catch (error) {
    console.error("Categories API error:", error.message);
    res.status(500).json({
      success: false,
      message: "خطا در دریافت دسته‌بندی‌ها"
    });
  }
});

// دریافت محصولات فعال و فیلتر بر اساس دسته‌بندی
router.get("/products", async (req, res) => {
  try {
    const { category, search } = req.query;

    const conditions = ["p.is_active = TRUE"];
    const values = [];

    if (category) {
      values.push(category);
      conditions.push(`c.slug = $${values.length}`);
    }

    if (search) {
      values.push(`%${search}%`);
      conditions.push(
        `(p.name ILIKE $${values.length} OR p.description ILIKE $${values.length})`
      );
    }

    const result = await pool.query(`
      SELECT
        p.id,
        p.category_id,
        p.name,
        p.slug,
        p.description,
        p.price_toman,
        p.compare_at_price_toman,
        p.stock,
        p.image_url,
        c.name AS category_name,
        c.slug AS category_slug
      FROM products p
      LEFT JOIN categories c ON c.id = p.category_id
      WHERE ${conditions.join(" AND ")}
      ORDER BY p.created_at DESC
    `, values);

    res.json({
      success: true,
      count: result.rows.length,
      data: result.rows
    });
  } catch (error) {
    console.error("Products API error:", error.message);
    res.status(500).json({
      success: false,
      message: "خطا در دریافت محصولات"
    });
  }
});

// دریافت جزئیات یک محصول
router.get("/products/:id", async (req, res) => {
  try {
    const { id } = req.params;

    if (!/^[1-9]\d*$/.test(id)) {
      return res.status(400).json({
        success: false,
        message: "شناسه محصول نامعتبر است"
      });
    }

    const result = await pool.query(`
      SELECT
        p.id,
        p.category_id,
        p.name,
        p.slug,
        p.description,
        p.price_toman,
        p.compare_at_price_toman,
        p.stock,
        p.image_url,
        c.name AS category_name,
        c.slug AS category_slug
      FROM products p
      LEFT JOIN categories c ON c.id = p.category_id
      WHERE p.id = $1 AND p.is_active = TRUE
    `, [id]);

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: "محصول پیدا نشد"
      });
    }

    res.json({
      success: true,
      data: result.rows[0]
    });
  } catch (error) {
    console.error("Product details API error:", error.message);
    res.status(500).json({
      success: false,
      message: "خطا در دریافت اطلاعات محصول"
    });
  }
});

module.exports = router;
