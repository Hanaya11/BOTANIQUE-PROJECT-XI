import { Request, Response } from "express";
import db from "../config/database.js";

export const getDetailPesanan = async (req: Request, res: Response) => {
  try {
    const [data] = await db.query(
      `
            SELECT detail_pesanan.*, produk.nama_produk, produk.gambar
            FROM detail_pesanan
            JOIN produk ON detail_pesanan.id_produk = produk.id_produk
            WHERE detail_pesanan.id_pesanan = ?
        `,
      [req.params.id_pesanan],
    );

    res.json(data);
  } catch (error) {
    res.status(500).json({ message: "Gagal mengambil detail pesanan" });
  }
};

export const createDetailPesanan = async (req: Request, res: Response) => {
  try {
    const { id_pesanan, id_produk, jumlah, harga, subtotal } = req.body;

    await db.query(
      `INSERT INTO detail_pesanan
            (id_pesanan, id_produk, jumlah, harga, subtotal)
            VALUES (?, ?, ?, ?, ?)`,
      [id_pesanan, id_produk, jumlah, harga, subtotal],
    );

    res.status(201).json({ message: "Detail pesanan berhasil ditambahkan" });
  } catch (error) {
    res.status(500).json({ message: "Gagal menambahkan detail pesanan" });
  }
};

export const deleteDetailPesanan = async (req: Request, res: Response) => {
  try {
    await db.query("DELETE FROM detail_pesanan WHERE id_detail_pesanan = ?", [
      req.params.id,
    ]);

    res.json({ message: "Detail pesanan berhasil dihapus" });
  } catch (error) {
    res.status(500).json({ message: "Gagal menghapus detail pesanan" });
  }
};