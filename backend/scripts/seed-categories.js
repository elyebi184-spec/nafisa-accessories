const pool = require("../database");

const categories = [
  ["زیورآلات", "jewelry", "انواع زیورآلات و بدلیجات"],
  ["ساعت", "watches", "انواع ساعت زنانه و اکسسوری ساعت"],
  ["عینک آفتابی", "sunglasses", "انواع عینک آفتابی"],
  ["کیف و محصولات چرمی", "bags-leather", "انواع کیف و محصولات چرمی"],
  ["اکسسوری مو", "hair-accessories", "انواع اکسسوری مو"],
  ["لوازم آرایشی و زیبایی", "beauty-cosmetics", "محصولات آرایشی و زیبایی"],
  ["شال و روسری", "scarves", "انواع شال و روسری"]
];

async function seedCategories() {
  try {
    for (const [name, slug, description] of categories) {
      await pool.query(
        `INSERT INTO categories (name, slug, description)
         VALUES ($1, $2, $3)
         ON CONFLICT (slug) DO NOTHING`,
        [name, slug, description]
      );
    }

    console.log("دسته‌بندی‌ها با موفقیت ثبت شدند.");
  } catch (error) {
    console.error("خطا در ثبت دسته‌بندی‌ها:", error.message);
    process.exitCode = 1;
  } finally {
    await pool.end();
  }
}

seedCategories();
