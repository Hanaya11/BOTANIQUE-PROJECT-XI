import express from "express";
import cors from "cors";
import dotenv from "dotenv";

import db from "./config/database.js";

import userRoutes from "./routes/user.routes.js";
import kategoriRoutes from "./routes/kategori.routes.js";
import produkRoutes from "./routes/produk.routes.js";
import keranjangRoutes from "./routes/keranjang.routes.js";
import alamatRoutes from "./routes/alamat.routes.js";
import pesananRoutes from "./routes/pesanan.routes.js";
import detailPesananRoutes from "./routes/detailPesanan.routes.js";
import pembayaranRoutes from "./routes/pembayaran.routes.js";

dotenv.config();

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Cek server
app.get("/", (req, res) => {
  res.json({
    message: "API BOTANIQUÉ berhasil dijalankan!",
  });
});

// Cek koneksi database
app.get("/api/check-db", async (req, res) => {
  try {
    await db.query("SELECT 1");
    res.json({ message: "Database berhasil terhubung!" });
  } catch (error) {
    res.status(500).json({ message: "Database gagal terhubung!" });
  }
});

// Routes
app.use("/api/users", userRoutes);
app.use("/api/kategori", kategoriRoutes);
app.use("/api/produk", produkRoutes);
app.use("/api/keranjang", keranjangRoutes);
app.use("/api/alamat", alamatRoutes);
app.use("/api/pesanan", pesananRoutes);
app.use("/api/detail-pesanan", detailPesananRoutes);
app.use("/api/pembayaran", pembayaranRoutes);

// Jalankan server
app.listen(PORT, () => {
  console.log(`Server berjalan di http://localhost:${PORT}`);
});
