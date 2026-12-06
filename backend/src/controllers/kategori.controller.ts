import { Request, Response } from "express";
import db from "../config/database.js";

export const getKategori = async (req: Request, res: Response) => {
  try {
    const [data] = await db.query("SELECT * FROM kategori");
    res.json(data);
  } catch (error) {
    res.status(500).json({ message: "Gagal mengambil kategori" });
  }
};

export const getKategoriById = async (req: Request, res: Response) => {
  try {
    const [data] = await db.query(
      "SELECT * FROM kategori WHERE id_kategori = ?",
      [req.params.id],
    );
    res.json(data);
  } catch (error) {
    res.status(500).json({ message: "Gagal mengambil kategori" });
  }
};

export const createKategori = async (req: Request, res: Response) => {
  try {
    const { nama_kategori, deskripsi } = req.body;

    await db.query(
      "INSERT INTO kategori (nama_kategori, deskripsi) VALUES (?, ?)",
      [nama_kategori, deskripsi],
    );

    res.status(201).json({ message: "Kategori berhasil ditambahkan" });
  } catch (error) {
    res.status(500).json({ message: "Gagal menambahkan kategori" });
  }
};

export const updateKategori = async (req: Request, res: Response) => {
  try {
    const { nama_kategori, deskripsi } = req.body;

    await db.query(
      "UPDATE kategori SET nama_kategori = ?, deskripsi = ? WHERE id_kategori = ?",
      [nama_kategori, deskripsi, req.params.id],
    );

    res.json({ message: "Kategori berhasil diperbarui" });
  } catch (error) {
    res.status(500).json({ message: "Gagal memperbarui kategori" });
  }
};

export const deleteKategori = async (req: Request, res: Response) => {
  try {
    await db.query("DELETE FROM kategori WHERE id_kategori = ?", [
      req.params.id,
    ]);

    res.json({ message: "Kategori berhasil dihapus" });
  } catch (error) {
    res.status(500).json({ message: "Gagal menghapus kategori" });
  }
};