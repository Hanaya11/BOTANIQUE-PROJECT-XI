import { Request, Response } from "express";
import db from "../config/database.js";
import { uploadImage, deleteImage } from "../services/cloudinary.service.js";

export const getProduk = async (req: Request, res: Response) => {
  try {
    const [data] = await db.query(`
            SELECT produk.*, kategori.nama_kategori
            FROM produk
            JOIN kategori ON produk.id_kategori = kategori.id_kategori
        `);
    res.json(data);
  } catch (error) {
    res.status(500).json({ message: "Gagal mengambil produk" });
  }
};

export const getProdukById = async (req: Request, res: Response) => {
  try {
    const [data] = await db.query("SELECT * FROM produk WHERE id_produk = ?", [
      req.params.id,
    ]);
    res.json(data);
  } catch (error) {
    res.status(500).json({ message: "Gagal mengambil produk" });
  }
};

export const createProduk = async (req: Request, res: Response) => {
  try {
    const { id_kategori, nama_produk, deskripsi, harga, stok } = req.body;

    // Validasi data produk
    if (!id_kategori || !nama_produk || !harga || !stok) {
      return res.status(400).json({
        message: "Data produk belum lengkap",
      });
    }

    // Validasi gambar
    if (!req.file) {
      return res.status(400).json({
        message: "Gambar produk wajib diupload",
      });
    }

    // Upload gambar ke Cloudinary
    const gambar = await uploadImage(req.file.buffer);

    // Simpan data produk ke MySQL
    await db.query(
      `INSERT INTO produk
      (id_kategori, nama_produk, deskripsi, harga, stok, gambar)
      VALUES (?, ?, ?, ?, ?, ?)`,
      [id_kategori, nama_produk, deskripsi, harga, stok, gambar],
    );

    // Response berhasil
    return res.status(201).json({
      message: "Produk berhasil ditambahkan",
      gambar: gambar,
    });
  } catch (error: any) {
    console.error("ERROR TAMBAH PRODUK:");
    console.dir(error, { depth: null });

    return res.status(500).json({
      message: "Gagal menambahkan produk",
      error: error?.message || JSON.stringify(error),
      http_code: error?.http_code || 500,
    });
  }
};

export const updateProduk = async (req: Request, res: Response) => {
  try {
    const { id_kategori, nama_produk, deskripsi, harga, stok } = req.body;

    const [rows]: any = await db.query(
      "SELECT gambar FROM produk WHERE id_produk = ?",
      [req.params.id],
    );

    if (!rows.length) {
      return res.status(404).json({ message: "Produk tidak ditemukan" });
    }

    let gambar = rows[0].gambar;

    if (req.file) {
      if (gambar) await deleteImage(gambar);
      gambar = await uploadImage(req.file.buffer);
    }

    await db.query(
      `UPDATE produk SET
            id_kategori = ?, nama_produk = ?, deskripsi = ?,
            harga = ?, stok = ?, gambar = ?
            WHERE id_produk = ?`,
      [id_kategori, nama_produk, deskripsi, harga, stok, gambar, req.params.id],
    );

    res.json({ message: "Produk berhasil diperbarui" });
  } catch (error) {
    res.status(500).json({ message: "Gagal memperbarui produk" });
  }
};

export const deleteProduk = async (req: Request, res: Response) => {
  try {
    const [rows]: any = await db.query(
      "SELECT gambar FROM produk WHERE id_produk = ?",
      [req.params.id],
    );

    if (!rows.length) {
      return res.status(404).json({ message: "Produk tidak ditemukan" });
    }

    await db.query("DELETE FROM produk WHERE id_produk = ?", [req.params.id]);

    if (rows[0].gambar) await deleteImage(rows[0].gambar);

    res.json({ message: "Produk berhasil dihapus" });
  } catch (error) {
    res.status(500).json({ message: "Gagal menghapus produk" });
  }
};
