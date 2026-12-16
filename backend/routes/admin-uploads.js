
const express = require("express");
const multer = require("multer");
const { toFile } = require("@imagekit/nodejs");

const imagekit = require("../imagekit");
const { requireAdmin } = require("../middleware/auth");

const router = express.Router();

const upload = multer({
  storage: multer.memoryStorage(),
  limits: {
    fileSize: 5 * 1024 * 1024,
  },
  fileFilter: (req, file, callback) => {
    const allowedTypes = [
      "image/jpeg",
      "image/png",
      "image/webp",
    ];

    if (!allowedTypes.includes(file.mimetype)) {
      return callback(
        new Error("فقط تصاویر JPG، PNG و WebP مجاز هستند")
      );
    }

    callback(null, true);
  },
});

router.post(
  "/admin/uploads/product-image",
  requireAdmin,
  (req, res, next) => {
    upload.single("file")(req, res, (error) => {
      if (error) {
        if (error instanceof multer.MulterError) {
          const status = error.code === "LIMIT_FILE_SIZE" ? 413 : 400;
          return res.status(status).json({
            success: false,
            message:
              error.code === "LIMIT_FILE_SIZE"
                ? "حجم تصویر نباید بیشتر از ۵ مگابایت باشد"
                : "خطا در دریافت تصویر",
          });
        }

        return res.status(400).json({
          success: false,
          message: error.message,
        });
      }

      next();
    });
  },
  async (req, res) => {
    try {
      if (!req.file) {
        return res.status(400).json({
          success: false,
          message: "لطفاً یک تصویر انتخاب کنید",
        });
      }

      const fileName = `${Date.now()}-${req.file.originalname.replace(/[^a-zA-Z0-9._-]/g, "_")}`;

      const result = await imagekit.files.upload({
        file: await toFile(req.file.buffer, fileName),
        fileName,
        folder: "/nafisa-products",
      });

      return res.status(201).json({
        success: true,
        message: "تصویر با موفقیت بارگذاری شد",
        data: {
          url: result.url,
          fileId: result.fileId,
        },
      });
    } catch (error) {
      console.error("Image upload error:", error.message);

      return res.status(500).json({
        success: false,
        message: "بارگذاری تصویر با خطا مواجه شد",
      });
    }
  }
);

module.exports = router;
