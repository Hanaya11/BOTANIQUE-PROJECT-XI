import { Router } from "express";

import {
  register,
  login,
  getUsers,
  getUserById,
  updateUser,
  deleteUser,
  getMyProfile,
  updateMyProfile,
} from "../controllers/user.controller.js";

import { authentication } from "../middleware/authentication.js";
import { adminOnly } from "../middleware/authorization.js";

const router = Router();

// Register dan Login (tanpa token)
router.post("/register", register);
router.post("/login", login);
router.get("/me", authentication, getMyProfile);
router.put("/me", authentication, updateMyProfile);

// Manajemen User (khusus admin)
router.get("/", authentication, adminOnly, getUsers);
router.get("/:id", authentication, adminOnly, getUserById);
router.put("/:id", authentication, adminOnly, updateUser);
router.delete("/:id", authentication, adminOnly, deleteUser);

export default router;
