const express = require("express");
const cors = require("cors");
const dotenv = require("dotenv");
const helmet = require("helmet");
const morgan = require("morgan");
const pool = require("./database");

dotenv.config();

const app = express();

app.use(helmet());
app.use(cors());
app.use(express.json({ limit: "1mb" }));
app.use(morgan("dev"));

app.get("/", (req, res) => {
  res.json({
    success: true,
    message: "NAFISA ACCESSORIES API is running"
  });
});

app.get("/api/health", (req, res) => {
  res.json({
    success: true,
    status: "healthy",
    service: "nafisa-accessories-backend"
  });
});


app.get("/api/db-health", async (req, res) => {
  try {
    await pool.query("SELECT 1");
    res.json({
      success: true,
      database: "connected"
    });
  } catch (error) {
    console.error("Database connection failed:", error.message);
    res.status(500).json({
      success: false,
      database: "disconnected"
    });
  }
});
app.use("/api", require("./routes/store"));

app.use("/api", require("./routes/admin-auth"));

app.use("/api", require("./routes/admin-uploads"));

app.use("/api/admin/products", require("./routes/admin-products"));

app.use("/api/admin/categories", require("./routes/admin-categories"));

const PORT = process.env.PORT || 3000;

app.listen(PORT, "0.0.0.0", () => {
  console.log(`NAFISA API running on port ${PORT}`);
});

