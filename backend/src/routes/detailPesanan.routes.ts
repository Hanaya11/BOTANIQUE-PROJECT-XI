import { Router } from "express";
import {
  getDetailPesanan,
  createDetailPesanan,
  deleteDetailPesanan,
} from "../controllers/detailPesanan.controller.js";

import { authentication } from "../middleware/authentication.js";

const router = Router();

router.get("/:id_pesanan", authentication, getDetailPesanan);
router.post("/", authentication, createDetailPesanan);
router.delete("/:id", authentication, deleteDetailPesanan);

export default router;