import { Router } from "express";
import multer from "multer";

import {
  getProduk,
  getProdukById,
  createProduk,
  updateProduk,
  deleteProduk,
} from "../controllers/produk.controller.js";

import { authentication } from "../middleware/authentication.js";
import { adminOnly } from "../middleware/authorization.js";

const router = Router();

const upload = multer({
  storage: multer.memoryStorage(),
  limits: {
    fileSize: 5 * 1024 * 1024,
  },
});

router.get("/", getProduk);
router.get("/:id", getProdukById);

router.post(
  "/",
  authentication,
  adminOnly,
  upload.single("gambar"),
  createProduk,
);

router.put(
  "/:id",
  authentication,
  adminOnly,
  upload.single("gambar"),
  updateProduk,
);

router.delete("/:id", authentication, adminOnly, deleteProduk);

export default router;