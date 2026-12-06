import { Request, Response } from "express";
import db from "../config/database.js";

export const getAlamat = async (req: Request, res: Response) => {
  try {
    const [data] = await db.query("SELECT * FROM alamat WHERE id_user = ?", [
      req.user?.id_user,
    ]);
    res.json(data);
  } catch (error) {
    res.status(500).json({ message: "Gagal mengambil alamat" });
  }
};

export const createAlamat = async (req: Request, res: Response) => {
  try {
    const { nama_penerima, no_telepon, alamat_lengkap } = req.body;
    if (!nama_penerima || !no_telepon || !alamat_lengkap) {
      return res.status(400).json({ message: "Data alamat wajib diisi" });
    }

    await db.query(
      `INSERT INTO alamat (id_user, nama_penerima, no_telepon, alamat_lengkap)
            VALUES (?, ?, ?, ?)`,
      [req.user?.id_user, nama_penerima, no_telepon, alamat_lengkap],
    );

    res.status(201).json({ message: "Alamat berhasil ditambahkan" });
  } catch (error) {
    res.status(500).json({ message: "Gagal menambahkan alamat" });
  }
};

export const updateAlamat = async (req: Request, res: Response) => {
  try {
    const { nama_penerima, no_telepon, alamat_lengkap } = req.body;

    await db.query(
      `UPDATE alamat SET nama_penerima = ?, no_telepon = ?, alamat_lengkap = ?
            WHERE id_alamat = ? AND id_user = ?`,
      [nama_penerima, no_telepon, alamat_lengkap, req.params.id, req.user?.id_user],
    );

    res.json({ message: "Alamat berhasil diperbarui" });
  } catch (error) {
    res.status(500).json({ message: "Gagal memperbarui alamat" });
  }
};

export const deleteAlamat = async (req: Request, res: Response) => {
  try {
    await db.query(
      "DELETE FROM alamat WHERE id_alamat = ? AND id_user = ?",
      [req.params.id, req.user?.id_user],
    );

    res.json({ message: "Alamat berhasil dihapus" });
  } catch (error) {
    res.status(500).json({ message: "Gagal menghapus alamat" });
  }
};