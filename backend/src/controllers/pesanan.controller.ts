import { Request, Response } from "express";
import db from "../config/database.js";
import type { ResultSetHeader, RowDataPacket } from "mysql2";

export const getPesanan = async (req: Request, res: Response) => {
  try {
    const query = `
            SELECT pesanan.*, users.nama, alamat.nama_penerima,
              (SELECT COALESCE(SUM(detail_pesanan.jumlah), 0)
               FROM detail_pesanan
               WHERE detail_pesanan.id_pesanan = pesanan.id_pesanan) AS jumlah_item,
              (SELECT produk.gambar
               FROM detail_pesanan
               JOIN produk ON detail_pesanan.id_produk = produk.id_produk
               WHERE detail_pesanan.id_pesanan = pesanan.id_pesanan
               ORDER BY detail_pesanan.id_detail_pesanan
               LIMIT 1) AS gambar
            FROM pesanan
            JOIN users ON pesanan.id_user = users.id_user
            JOIN alamat ON pesanan.id_alamat = alamat.id_alamat
            ${req.user?.role === "admin" ? "" : "WHERE pesanan.id_user = ?"}
        `;
    const [data] = await db.query(
      query,
      req.user?.role === "admin" ? [] : [req.user?.id_user],
    );
    res.json(data);
  } catch (error) {
    res.status(500).json({ message: "Gagal mengambil pesanan" });
  }
};

export const getPesananById = async (req: Request, res: Response) => {
  try {
    const [data] = await db.query(
      `SELECT * FROM pesanan WHERE id_pesanan = ? ${
        req.user?.role === "admin" ? "" : "AND id_user = ?"
      }`,
      req.user?.role === "admin"
        ? [req.params.id]
        : [req.params.id, req.user?.id_user],
    );
    res.json(data);
  } catch (error) {
    res.status(500).json({ message: "Gagal mengambil pesanan" });
  }
};

export const createPesanan = async (req: Request, res: Response) => {
  try {
    const { id_user, id_alamat, total_harga } = req.body;

    const [result] = await db.query<ResultSetHeader>(
      `INSERT INTO pesanan (id_user, id_alamat, total_harga)
            VALUES (?, ?, ?)`,
      [req.user?.id_user, id_alamat, total_harga],
    );

    res.status(201).json({
      message: "Pesanan berhasil dibuat",
      id_pesanan: result.insertId,
    });
  } catch (error) {
    res.status(500).json({ message: "Gagal membuat pesanan" });
  }
};

export const checkout = async (req: Request, res: Response) => {
  const connection = await db.getConnection();
  try {
    const idUser = req.user?.id_user;
    const { id_alamat, metode_pembayaran } = req.body;
    if (!idUser || !id_alamat || !metode_pembayaran) {
      return res.status(400).json({
        message: "Alamat dan metode pembayaran wajib dipilih",
      });
    }

    await connection.beginTransaction();
    const [addresses] = await connection.query<RowDataPacket[]>(
      "SELECT id_alamat FROM alamat WHERE id_alamat = ? AND id_user = ?",
      [id_alamat, idUser],
    );
    if (!addresses.length) {
      await connection.rollback();
      return res.status(404).json({ message: "Alamat tidak ditemukan" });
    }

    const [items] = await connection.query<RowDataPacket[]>(
      `SELECT keranjang.id_produk, keranjang.jumlah, produk.harga, produk.stok
       FROM keranjang
       JOIN produk ON produk.id_produk = keranjang.id_produk
       WHERE keranjang.id_user = ?
       FOR UPDATE`,
      [idUser],
    );
    if (!items.length) {
      await connection.rollback();
      return res.status(400).json({ message: "Keranjang masih kosong" });
    }

    for (const item of items) {
      if (Number(item.stok) < Number(item.jumlah)) {
        await connection.rollback();
        return res.status(409).json({
          message: `Stok produk dengan ID ${item.id_produk} tidak mencukupi`,
        });
      }
    }

    const total = items.reduce(
      (sum, item) => sum + Number(item.harga) * Number(item.jumlah),
      12000,
    );
    const [orderResult] = await connection.query<ResultSetHeader>(
      `INSERT INTO pesanan (id_user, id_alamat, total_harga)
       VALUES (?, ?, ?)`,
      [idUser, id_alamat, total],
    );

    for (const item of items) {
      const subtotal = Number(item.harga) * Number(item.jumlah);
      await connection.query(
        `INSERT INTO detail_pesanan
         (id_pesanan, id_produk, jumlah, harga, subtotal)
         VALUES (?, ?, ?, ?, ?)`,
        [
          orderResult.insertId,
          item.id_produk,
          item.jumlah,
          item.harga,
          subtotal,
        ],
      );
      await connection.query(
        "UPDATE produk SET stok = stok - ? WHERE id_produk = ?",
        [item.jumlah, item.id_produk],
      );
    }

    await connection.query(
      `INSERT INTO pembayaran (id_pesanan, metode_pembayaran, jumlah_bayar)
       VALUES (?, ?, ?)`,
      [orderResult.insertId, metode_pembayaran, total],
    );
    await connection.query("DELETE FROM keranjang WHERE id_user = ?", [idUser]);
    await connection.commit();

    return res.status(201).json({
      message: "Pesanan berhasil dibuat",
      id_pesanan: orderResult.insertId,
      total_harga: total,
    });
  } catch (error) {
    await connection.rollback();
    console.error("Gagal checkout:", error);
    return res.status(500).json({ message: "Gagal membuat pesanan" });
  } finally {
    connection.release();
  }
};

export const updateStatusPesanan = async (req: Request, res: Response) => {
  try {
    const { status_pesanan } = req.body;

    await db.query(
      "UPDATE pesanan SET status_pesanan = ? WHERE id_pesanan = ?",
      [status_pesanan, req.params.id],
    );

    res.json({ message: "Status pesanan berhasil diperbarui" });
  } catch (error) {
    res.status(500).json({ message: "Gagal memperbarui pesanan" });
  }
};

export const deletePesanan = async (req: Request, res: Response) => {
  try {
    await db.query("DELETE FROM pesanan WHERE id_pesanan = ?", [req.params.id]);
    res.json({ message: "Pesanan berhasil dihapus" });
  } catch (error) {
    res.status(500).json({ message: "Gagal menghapus pesanan" });
  }
};