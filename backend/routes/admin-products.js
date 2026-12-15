const express = require("express");
const pool = require("../database");
const { requireAdmin } = require("../middleware/auth");

const router = express.Router();

router.use(requireAdmin);

// دریافت همه محصولات، حتی محصولات غیرفعال
router.get("/", async (req, res) => {
  try {
    const result = await pool.query(`
      SELECT p.*, c.name AS category_name
      FROM products p
      LEFT JOIN categories c ON c.id = p.category_id
      ORDER BY p.created_at DESC
    `);

    res.json({
      success: true,
      count: result.rows.length,
      data: result.rows
    });
  } catch (error) {
    console.error("Admin products error:", error.message);
    res.status(500).json({
      success: false,
      message: "خطا در دریافت محصولات"
    });
  }
});

// ثبت محصول جدید
router.post("/", async (req, res) => {
  try {
    const {
      category_id,
      sku,
      slug,
      name,
      description,
      price_toman,
      compare_at_price_toman,
      stock,
      image_url
    } = req.body;

    if (
      typeof name !== "string" || !name.trim() ||
      typeof slug !== "string" || !/^[a-z0-9-]+$/.test(slug) ||
      !Number.isSafeInteger(price_toman) || price_toman <= 0 ||
      !Number.isInteger(stock) || stock < 0 ||
      (category_id != null &&
        (!Number.isSafeInteger(category_id) || category_id <= 0)) ||
      (compare_at_price_toman != null &&
        (!Number.isSafeInteger(compare_at_price_toman) ||
         compare_at_price_toman <= 0)) ||
      (image_url != null &&
        (typeof image_url !== "string" ||
         !/^https?:\/\/\S+$/i.test(image_url)))
    ) {
      return res.status(400).json({
        success: false,
        message: "اطلاعات محصول نامعتبر است"
      });
    }

    const result = await pool.query(`
      INSERT INTO products (
        category_id, sku, slug, name, description,
        price_toman, compare_at_price_toman,
        stock, image_url
      )
      VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9)
      RETURNING *
    `, [
      category_id ?? null,
      sku ?? null,
      slug,
      name.trim(),
      description ?? null,
      price_toman,
      compare_at_price_toman ?? null,
      stock,
      image_url ?? null
    ]);

    res.status(201).json({
      success: true,
      message: "محصول با موفقیت ثبت شد",
      data: result.rows[0]
    });
  } catch (error) {
    console.error("Create product error:", error.message);
    res.status(error.code === "23505" ? 409 : 500).json({
      success: false,
      message: error.code === "23505"
        ? "شناسه یا کد محصول تکراری است"
        : "خطا در ثبت محصول"
    });
  }
});

// ویرایش اطلاعات محصول
router.patch("/:id", async (req, res) => {
  try {
    const id = req.params.id;

    if (!/^[1-9]\d*$/.test(id)) {
      return res.status(400).json({
        success: false,
        message: "شناسه محصول نامعتبر است"
      });
    }

    const fields = {
      category_id: "category_id",
      sku: "sku",
      slug: "slug",
      name: "name",
      description: "description",
      price_toman: "price_toman",
      compare_at_price_toman: "compare_at_price_toman",
      stock: "stock",
      image_url: "image_url",
      is_active: "is_active"
    };

    const values = [];
    const updates = [];

    for (const [key, column] of Object.entries(fields)) {
      if (!Object.prototype.hasOwnProperty.call(req.body, key)) continue;

      const value = req.body[key];

      if (key === "name" &&
          (typeof value !== "string" || !value.trim())) {
        return res.status(400).json({ success: false, message: "نام محصول نامعتبر است" });
      }

      if (key === "slug" &&
          (typeof value !== "string" || !/^[a-z0-9-]+$/.test(value))) {
        return res.status(400).json({ success: false, message: "شناسه محصول نامعتبر است" });
      }

      if (key === "price_toman" &&
          (!Number.isSafeInteger(value) || value <= 0)) {
        return res.status(400).json({ success: false, message: "قیمت نامعتبر است" });
      }

      if (key === "stock" &&
          (!Number.isInteger(value) || value < 0)) {
        return res.status(400).json({ success: false, message: "موجودی نامعتبر است" });
      }

      if (key === "is_active" && typeof value !== "boolean") {
        return res.status(400).json({ success: false, message: "وضعیت محصول نامعتبر است" });
      }

      if (key === "category_id" &&
          value !== null &&
          (!Number.isSafeInteger(value) || value <= 0)) {
        return res.status(400).json({ success: false, message: "دسته‌بندی نامعتبر است" });
      }

      if (key === "compare_at_price_toman" &&
          value !== null &&
          (!Number.isSafeInteger(value) || value <= 0)) {
        return res.status(400).json({ success: false, message: "قیمت قبلی نامعتبر است" });
      }

      if (key === "image_url" &&
          value !== null &&
          (typeof value !== "string" || !/^https?:\/\/\S+$/i.test(value))) {
        return res.status(400).json({ success: false, message: "آدرس تصویر نامعتبر است" });
      }

      values.push(key === "name" && typeof value === "string" ? value.trim() : value);
      updates.push(`${column} = $${values.length}`);
    }

    if (updates.length === 0) {
      return res.status(400).json({
        success: false,
        message: "هیچ اطلاعاتی برای ویرایش ارسال نشده است"
      });
    }

    updates.push("updated_at = NOW()");
    values.push(id);

    const result = await pool.query(`
      UPDATE products
      SET ${updates.join(", ")}
      WHERE id = $${values.length}
      RETURNING *
    `, values);

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: "محصول پیدا نشد"
      });
    }

    res.json({
      success: true,
      message: "محصول ویرایش شد",
      data: result.rows[0]
    });
  } catch (error) {
    console.error("Update product error:", error.message);
    res.status(error.code === "23505" ? 409 : 500).json({
      success: false,
      message: error.code === "23505"
        ? "شناسه یا کد محصول تکراری است"
        : "خطا در ویرایش محصول"
    });
  }
});

// غیرفعال کردن محصول بدون حذف سوابق آن
router.delete("/:id", async (req, res) => {
  try {
    const id = req.params.id;

    if (!/^[1-9]\d*$/.test(id)) {
      return res.status(400).json({
        success: false,
        message: "شناسه محصول نامعتبر است"
      });
    }

    const result = await pool.query(`
      UPDATE products
      SET is_active = FALSE, updated_at = NOW()
      WHERE id = $1
      RETURNING id
    `, [id]);

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: "محصول پیدا نشد"
      });
    }

    res.json({
      success: true,
      message: "محصول غیرفعال شد"
    });
  } catch (error) {
    console.error("Deactivate product error:", error.message);
    res.status(500).json({
      success: false,
      message: "خطا در غیرفعال کردن محصول"
    });
  }
});

module.exports = router;
