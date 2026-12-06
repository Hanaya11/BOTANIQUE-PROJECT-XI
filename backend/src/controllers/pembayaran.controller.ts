import { Request, Response } from "express";
import db from "../config/database.js";

export const getPembayaran = async (req: Request, res: Response) => {
  try {
    const [data] = await db.query(`
            SELECT pembayaran.*, pesanan.id_user, pesanan.total_harga
            FROM pembayaran
            JOIN pesanan ON pembayaran.id_pesanan = pesanan.id_pesanan
        `);
    res.json(data);
  } catch (error) {
    res.status(500).json({ message: "Gagal mengambil pembayaran" });
  }
};

export const getPembayaranById = async (req: Request, res: Response) => {
  try {
    const [data] = await db.query(
      "SELECT * FROM pembayaran WHERE id_pembayaran = ?",
      [req.params.id],
    );
    res.json(data);
  } catch (error) {
    res.status(500).json({ message: "Gagal mengambil pembayaran" });
  }
};

export const createPembayaran = async (req: Request, res: Response) => {
  try {
    const { id_pesanan, metode_pembayaran, jumlah_bayar } = req.body;

    await db.query(
      `INSERT INTO pembayaran
            (id_pesanan, metode_pembayaran, jumlah_bayar)
            VALUES (?, ?, ?)`,
      [id_pesanan, metode_pembayaran, jumlah_bayar],
    );

    res.status(201).json({ message: "Pembayaran berhasil ditambahkan" });
  } catch (error) {
    res.status(500).json({ message: "Gagal menambahkan pembayaran" });
  }
};

export const updatePembayaran = async (req: Request, res: Response) => {
  try {
    const { status_pembayaran, tanggal_pembayaran } = req.body;

    await db.query(
      `UPDATE pembayaran SET status_pembayaran = ?, tanggal_pembayaran = ?
            WHERE id_pembayaran = ?`,
      [status_pembayaran, tanggal_pembayaran, req.params.id],
    );

    res.json({ message: "Pembayaran berhasil diperbarui" });
  } catch (error) {
    res.status(500).json({ message: "Gagal memperbarui pembayaran" });
  }
};

export const deletePembayaran = async (req: Request, res: Response) => {
  try {
    await db.query("DELETE FROM pembayaran WHERE id_pembayaran = ?", [
      req.params.id,
    ]);

    res.json({ message: "Pembayaran berhasil dihapus" });
  } catch (error) {
    res.status(500).json({ message: "Gagal menghapus pembayaran" });
  }
};