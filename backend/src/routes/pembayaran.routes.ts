import { Router } from "express";
import {
  getPembayaran,
  getPembayaranById,
  createPembayaran,
  updatePembayaran,
  deletePembayaran,
} from "../controllers/pembayaran.controller.js";

import { authentication } from "../middleware/authentication.js";
import { adminOnly, customerOnly } from "../middleware/authorization.js";

const router = Router();

router.get("/", authentication, adminOnly, getPembayaran);
router.get("/:id", authentication, getPembayaranById);

router.post("/", authentication, customerOnly, createPembayaran);

router.patch("/:id", authentication, adminOnly, updatePembayaran);
router.delete("/:id", authentication, adminOnly, deletePembayaran);

export default router;