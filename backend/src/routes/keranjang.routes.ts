import { Router } from "express";
import {
  getKeranjang,
  addKeranjang,
  updateKeranjang,
  deleteKeranjang,
} from "../controllers/keranjang.controller.js";

import { authentication } from "../middleware/authentication.js";

const router = Router();

router.get("/", authentication, getKeranjang);
router.post("/", authentication, addKeranjang);
router.put("/:id", authentication, updateKeranjang);
router.delete("/:id", authentication, deleteKeranjang);

export default router;