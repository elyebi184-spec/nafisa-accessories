const express = require("express");
const router = express.Router();
const pool = require("../database");
const { requireAdmin } = require("../middleware/auth");

router.use(requireAdmin);

// دریافت تمام دسته‌بندی‌ها برای پنل مدیریت
router.get("/", async (req, res) => {
  try {
    const result = await pool.query(`
      SELECT id, name, slug, description, is_active, created_at
      FROM categories
      ORDER BY id
    `);

    res.json({
      success: true,
      count: result.rows.length,
      data: result.rows
    });
  } catch (error) {
    console.error("Admin categories error:", error.message);
    res.status(500).json({
      success: false,
      message: "خطا در دریافت دسته‌بندی‌ها"
    });
  }
});

// افزودن دسته‌بندی
router.post("/", async (req, res) => {
  try {
    const { name, slug, description } = req.body;

    if (typeof name !== "string" || !name.trim()) {
      return res.status(400).json({
        success: false,
        message: "نام دسته‌بندی الزامی است"
      });
    }

    if (typeof slug !== "string" ||
        !/^[a-z0-9-]+$/.test(slug)) {
      return res.status(400).json({
        success: false,
        message: "شناسه انگلیسی دسته‌بندی معتبر نیست"
      });
    }

    if (description != null && typeof description !== "string") {
      return res.status(400).json({
        success: false,
        message: "توضیحات معتبر نیست"
      });
    }

    const result = await pool.query(`
      INSERT INTO categories (name, slug, description)
      VALUES ($1, $2, $3)
      RETURNING id, name, slug, description, is_active, created_at
    `, [name.trim(), slug, description?.trim() || null]);

    res.status(201).json({
      success: true,
      message: "دسته‌بندی با موفقیت اضافه شد",
      data: result.rows[0]
    });
  } catch (error) {
    if (error.code === "23505") {
      return res.status(409).json({
        success: false,
        message: "این شناسه انگلیسی قبلاً ثبت شده است"
      });
    }

    console.error("Create category error:", error.message);
    res.status(500).json({
      success: false,
      message: "خطا در افزودن دسته‌بندی"
    });
  }
});

// ویرایش دسته‌بندی یا تغییر وضعیت آن
router.patch("/:id", async (req, res) => {
  try {
    const { id } = req.params;

    if (!/^[1-9]\d*$/.test(id)) {
      return res.status(400).json({
        success: false,
        message: "شناسه دسته‌بندی نامعتبر است"
      });
    }

    const allowedFields = ["name", "slug", "description", "is_active"];
    const updates = [];
    const values = [];

    for (const field of allowedFields) {
      if (!Object.prototype.hasOwnProperty.call(req.body, field)) {
        continue;
      }

      const value = req.body[field];

      if (field === "name" &&
          (typeof value !== "string" || !value.trim())) {
        return res.status(400).json({
          success: false,
          message: "نام دسته‌بندی معتبر نیست"
        });
      }

      if (field === "slug" &&
          (typeof value !== "string" ||
           !/^[a-z0-9-]+$/.test(value))) {
        return res.status(400).json({
          success: false,
          message: "شناسه انگلیسی معتبر نیست"
        });
      }

      if (field === "description" &&
          value !== null && typeof value !== "string") {
        return res.status(400).json({
          success: false,
          message: "توضیحات معتبر نیست"
        });
      }

      if (field === "is_active" && typeof value !== "boolean") {
        return res.status(400).json({
          success: false,
          message: "وضعیت دسته‌بندی معتبر نیست"
        });
      }

      values.push(
        typeof value === "string" && field !== "slug"
          ? value.trim()
          : value
      );

      updates.push(`${field} = $${values.length}`);
    }

    if (updates.length === 0) {
      return res.status(400).json({
        success: false,
        message: "موردی برای ویرایش ارسال نشده است"
      });
    }

    values.push(id);

    const result = await pool.query(`
      UPDATE categories
      SET ${updates.join(", ")}
      WHERE id = $${values.length}
      RETURNING id, name, slug, description, is_active, created_at
    `, values);

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: "دسته‌بندی پیدا نشد"
      });
    }

    res.json({
      success: true,
      message: "دسته‌بندی با موفقیت ویرایش شد",
      data: result.rows[0]
    });
  } catch (error) {
    if (error.code === "23505") {
      return res.status(409).json({
        success: false,
        message: "این شناسه انگلیسی قبلاً ثبت شده است"
      });
    }

    console.error("Update category error:", error.message);
    res.status(500).json({
      success: false,
      message: "خطا در ویرایش دسته‌بندی"
    });
  }
});

module.exports = router;
