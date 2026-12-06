import { Router } from "express";
import {
  getAlamat,
  createAlamat,
  updateAlamat,
  deleteAlamat,
} from "../controllers/alamat.controller.js";

import { authentication } from "../middleware/authentication.js";

const router = Router();

router.get("/", authentication, getAlamat);
router.post("/", authentication, createAlamat);
router.put("/:id", authentication, updateAlamat);
router.delete("/:id", authentication, deleteAlamat);

export default router;