import { Request, Response } from "express";
import db from "../config/database.js";
import jwt from "jsonwebtoken";
import { randomBytes, scrypt, timingSafeEqual } from "node:crypto";
import { ResultSetHeader, RowDataPacket } from "mysql2";

const isScryptPassword = (storedPassword: string) => {
  const [salt, storedHash, extra] = storedPassword.split(":");
  return (
    salt !== undefined &&
    /^[\da-f]{32}$/i.test(salt) &&
    storedHash !== undefined &&
    /^[\da-f]{128}$/i.test(storedHash) &&
    extra === undefined
  );
};

const derivePasswordHash = (password: string, salt: string) =>
  new Promise<Buffer>((resolve, reject) => {
    scrypt(password, salt, 64, (error, derivedKey) => {
      if (error) {
        reject(error);
      } else {
        resolve(derivedKey);
      }
    });
  });

const hashPassword = async (password: string) => {
  const salt = randomBytes(16).toString("hex");
  const hash = (await derivePasswordHash(password, salt)).toString("hex");

  return `${salt}:${hash}`;
};

const verifyPassword = async (password: string, storedPassword: string) => {
  if (!isScryptPassword(storedPassword)) return false;
  const [salt, storedHash] = storedPassword.split(":");
  const hash = await derivePasswordHash(password, salt);
  const originalHash = Buffer.from(storedHash, "hex");

  return timingSafeEqual(hash, originalHash);
};

const safeStringEqual = (left: string, right: string) => {
  const leftBuffer = Buffer.from(left);
  const rightBuffer = Buffer.from(right);
  return (
    leftBuffer.length === rightBuffer.length &&
    timingSafeEqual(leftBuffer, rightBuffer)
  );
};

// REGISTER
export const register = async (req: Request, res: Response) => {
  try {
    const { nama, email, password } = req.body;

    if (!nama || !email || !password) {
      return res.status(400).json({
        message: "Nama, email, dan password wajib diisi",
      });
    }

    if (password.length < 8) {
      return res.status(400).json({
        message: "Password minimal 8 karakter",
      });
    }

    const hashedPassword = await hashPassword(password);

    const [result] = await db.query<ResultSetHeader>(
      "INSERT INTO users (nama, email, password, role) VALUES (?, ?, ?, ?)",
      [nama, email, hashedPassword, "customer"],
    );

    return res.status(201).json({
      message: "Registrasi berhasil",
      id_user: result.insertId,
    });
  } catch (error: any) {
    if (error.code === "ER_DUP_ENTRY") {
      return res.status(409).json({
        message: "Email sudah digunakan",
      });
    }

    return res.status(500).json({
      message: "Registrasi gagal",
    });
  }
};

// LOGIN
export const login = async (req: Request, res: Response) => {
  try {
    const { email, password } = req.body;

    if (
      typeof email !== "string" ||
      typeof password !== "string" ||
      !email.trim() ||
      !password
    ) {
      return res.status(400).json({
        message: "Email dan password wajib diisi",
      });
    }

    const [users] = await db.query<RowDataPacket[]>(
      "SELECT * FROM users WHERE LOWER(TRIM(email)) = ?",
      [email.trim().toLowerCase()],
    );

    const user = users[0];
    if (!user) {
      return res.status(401).json({
        message: "Email atau password salah",
      });
    }

    const storedPassword = String(user.password);
    const storedAsScrypt = isScryptPassword(storedPassword);
    const passwordMatches = storedAsScrypt
      ? await verifyPassword(password, storedPassword)
      : user.role === "admin" && safeStringEqual(password, storedPassword);

    if (!passwordMatches) {
      return res.status(401).json({
        message: "Email atau password salah",
      });
    }

    if (!storedAsScrypt) {
      const hashedPassword = await hashPassword(password);
      const [migration] = await db.query<ResultSetHeader>(
        "UPDATE users SET password = ? WHERE id_user = ? AND password = ?",
        [hashedPassword, user.id_user, storedPassword],
      );
      if (migration.affectedRows === 0) {
        const [currentUsers] = await db.query<RowDataPacket[]>(
          "SELECT password FROM users WHERE id_user = ?",
          [user.id_user],
        );
        const currentPassword = currentUsers[0]?.password;
        if (
          !currentPassword ||
          !(await verifyPassword(password, String(currentPassword)))
        ) {
          return res.status(401).json({
            message: "Email atau password salah",
          });
        }
      }
    }

    const secret = process.env.JWT_SECRET;

    if (!secret) {
      throw new Error("JWT_SECRET belum diatur");
    }

    const token = jwt.sign(
      {
        id_user: user.id_user,
        role: user.role,
      },
      secret,
      { expiresIn: "1d" },
    );

    return res.json({
      message: "Login berhasil",
      token,
      user: {
        id_user: user.id_user,
        nama: user.nama,
        email: user.email,
        role: user.role,
      },
    });
  } catch (error) {
    console.error("Login gagal:", error);
    return res.status(500).json({
      message: "Login gagal",
    });
  }
};

export const getMyProfile = async (req: Request, res: Response) => {
  try {
    const [rows] = await db.query<RowDataPacket[]>(
      "SELECT id_user, nama, email, role FROM users WHERE id_user = ?",
      [req.user?.id_user],
    );
    if (!rows.length) {
      return res.status(404).json({ message: "User tidak ditemukan" });
    }
    return res.json({ user: rows[0] });
  } catch (error) {
    console.error("Gagal mengambil profil user:", error);
    return res.status(500).json({ message: "Gagal mengambil profil user" });
  }
};

export const updateMyProfile = async (req: Request, res: Response) => {
  try {
    const { nama, email } = req.body;
    if (!nama || !email) {
      return res.status(400).json({ message: "Nama dan email wajib diisi" });
    }

    await db.query("UPDATE users SET nama = ?, email = ? WHERE id_user = ?", [
      nama,
      email,
      req.user?.id_user,
    ]);

    return res.json({
      message: "Profil berhasil diperbarui",
      user: {
        id_user: req.user?.id_user,
        nama,
        email,
        role: req.user?.role,
      },
    });
  } catch (error: any) {
    if (error.code === "ER_DUP_ENTRY") {
      return res.status(409).json({ message: "Email sudah digunakan" });
    }
    console.error("Gagal memperbarui profil user:", error);
    return res.status(500).json({ message: "Gagal memperbarui profil user" });
  }
};

// GET ALL USERS
export const getUsers = async (req: Request, res: Response) => {
  try {
    const [data] = await db.query(
      "SELECT id_user, nama, email, role FROM users",
    );

    return res.json(data);
  } catch (error) {
    return res.status(500).json({
      message: "Gagal mengambil data user",
    });
  }
};

// GET USER BY ID
export const getUserById = async (req: Request, res: Response) => {
  try {
    const [data] = await db.query(
      "SELECT id_user, nama, email, role FROM users WHERE id_user = ?",
      [req.params.id],
    );

    return res.json(data);
  } catch (error) {
    return res.status(500).json({
      message: "Gagal mengambil data user",
    });
  }
};

// UPDATE USER
export const updateUser = async (req: Request, res: Response) => {
  try {
    const { nama, email } = req.body;

    await db.query("UPDATE users SET nama = ?, email = ? WHERE id_user = ?", [
      nama,
      email,
      req.params.id,
    ]);

    return res.json({
      message: "User berhasil diperbarui",
    });
  } catch (error) {
    return res.status(500).json({
      message: "Gagal memperbarui user",
    });
  }
};

// DELETE USER
export const deleteUser = async (req: Request, res: Response) => {
  try {
    const [result] = await db.query<ResultSetHeader>(
      "DELETE FROM users WHERE id_user = ?",
      [req.params.id],
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        message: "User tidak ditemukan",
      });
    }

    return res.json({
      message: "User berhasil dihapus",
    });
  } catch (error) {
    return res.status(500).json({
      message: "Gagal menghapus user",
    });
  }
};