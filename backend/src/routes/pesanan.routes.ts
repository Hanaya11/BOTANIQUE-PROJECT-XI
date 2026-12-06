import { Router } from "express";
import {
  getPesanan,
  getPesananById,
  createPesanan,
  updateStatusPesanan,
  deletePesanan,
  checkout,
} from "../controllers/pesanan.controller.js";

import { authentication } from "../middleware/authentication.js";
import { adminOnly, customerOnly } from "../middleware/authorization.js";

const router = Router();

router.get("/", authentication, getPesanan);
router.get("/:id", authentication, getPesananById);

router.post("/", authentication, customerOnly, createPesanan);
router.post("/checkout", authentication, customerOnly, checkout);

router.patch("/:id/status", authentication, adminOnly, updateStatusPesanan);

router.delete("/:id", authentication, adminOnly, deletePesanan);

export default router;