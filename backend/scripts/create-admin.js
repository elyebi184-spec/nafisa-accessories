const bcrypt = require("bcryptjs");
const pool = require("../database");

async function createAdmin() {
  const { ADMIN_PHONE, ADMIN_PASSWORD, ADMIN_NAME } = process.env;

  try {
    if (!ADMIN_PHONE || !ADMIN_PASSWORD || !ADMIN_NAME) {
      throw new Error("اطلاعات مدیر کامل نیست");
    }

    if (ADMIN_PASSWORD.length < 12) {
      throw new Error("رمز عبور باید حداقل ۱۲ کاراکتر باشد");
    }

    const existing = await pool.query(
      "SELECT id FROM users WHERE phone = $1",
      [ADMIN_PHONE]
    );

    if (existing.rows.length) {
      throw new Error("این شماره موبایل قبلاً ثبت شده است");
    }

    const hash = await bcrypt.hash(ADMIN_PASSWORD, 12);

    await pool.query(
      `INSERT INTO users (full_name, phone, password_hash, role)
       VALUES ($1, $2, $3, 'admin')`,
      [ADMIN_NAME, ADMIN_PHONE, hash]
    );

    console.log("Admin account created successfully.");
  } catch (error) {
    console.error("Admin creation failed:", error.message);
    process.exitCode = 1;
  } finally {
    await pool.end();
  }
}

createAdmin();
