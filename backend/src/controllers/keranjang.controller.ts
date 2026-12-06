import { Request, Response } from "express";
import db from "../config/database.js";

export const getKeranjang = async (req: Request, res: Response) => {
  try {
    const [data] = await db.query(
      `
            SELECT keranjang.*, produk.nama_produk, produk.harga, produk.gambar,
              produk.stok, kategori.nama_kategori, produk.deskripsi
            FROM keranjang
            JOIN produk ON keranjang.id_produk = produk.id_produk
            JOIN kategori ON produk.id_kategori = kategori.id_kategori
            WHERE keranjang.id_user = ?
        `,
      [req.user?.id_user],
    );

    res.json(data);
  } catch (error) {
    res.status(500).json({ message: "Gagal mengambil keranjang" });
  }
};

export const addKeranjang = async (req: Request, res: Response) => {
  try {
    const { id_produk, jumlah } = req.body;
    if (!id_produk || !Number.isInteger(Number(jumlah)) || Number(jumlah) < 1) {
      return res.status(400).json({ message: "Produk dan jumlah wajib valid" });
    }

    await db.query(
      `
            INSERT INTO keranjang (id_user, id_produk, jumlah)
            VALUES (?, ?, ?)
            ON DUPLICATE KEY UPDATE jumlah = jumlah + VALUES(jumlah)
        `,
      [req.user?.id_user, id_produk, jumlah],
    );

    res.status(201).json({ message: "Produk ditambahkan ke keranjang" });
  } catch (error) {
    console.error("Gagal menambahkan keranjang:", error);
    if (
      typeof error === "object" &&
      error !== null &&
      "code" in error &&
      error.code === "ER_NO_REFERENCED_ROW_2" &&
      "sqlMessage" in error &&
      typeof error.sqlMessage === "string" &&
      error.sqlMessage.includes("keranjang_ibfk_1")
    ) {
      return res.status(401).json({
        message: "Sesi akun sudah tidak valid. Silakan keluar lalu masuk kembali.",
      });
    }
    res.status(500).json({ message: "Gagal menambahkan keranjang" });
  }
};

export const updateKeranjang = async (req: Request, res: Response) => {
  try {
    const { jumlah } = req.body;

    if (!Number.isInteger(Number(jumlah)) || Number(jumlah) < 1) {
      return res.status(400).json({ message: "Jumlah harus minimal 1" });
    }

    await db.query(
      "UPDATE keranjang SET jumlah = ? WHERE id_keranjang = ? AND id_user = ?",
      [jumlah, req.params.id, req.user?.id_user],
    );

    res.json({ message: "Keranjang berhasil diperbarui" });
  } catch (error) {
    res.status(500).json({ message: "Gagal memperbarui keranjang" });
  }
};

export const deleteKeranjang = async (req: Request, res: Response) => {
  try {
    await db.query(
      "DELETE FROM keranjang WHERE id_keranjang = ? AND id_user = ?",
      [req.params.id, req.user?.id_user],
    );

    res.json({ message: "Produk dihapus dari keranjang" });
  } catch (error) {
    res.status(500).json({ message: "Gagal menghapus keranjang" });
  }
};