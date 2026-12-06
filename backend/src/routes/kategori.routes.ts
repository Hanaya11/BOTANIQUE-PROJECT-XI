import { Router } from "express";
import {
  getKategori,
  getKategoriById,
  createKategori,
  updateKategori,
  deleteKategori,
} from "../controllers/kategori.controller.js";

import { authentication } from "../middleware/authentication.js";
import { adminOnly } from "../middleware/authorization.js";

const router = Router();

router.get("/", getKategori);
router.get("/:id", getKategoriById);

router.post("/", authentication, adminOnly, createKategori);
router.put("/:id", authentication, adminOnly, updateKategori);
router.delete("/:id", authentication, adminOnly, deleteKategori);

export default router;