import { Request, Response, NextFunction } from "express";

export const adminOnly = (req: Request, res: Response, next: NextFunction) => {
  if (!req.user) {
    return res.status(401).json({
      message: "Silakan login terlebih dahulu",
    });
  }

  if (req.user.role !== "admin") {
    return res.status(403).json({
      message: "Akses hanya untuk admin",
    });
  }

  next();
};

export const customerOnly = (
  req: Request,
  res: Response,
  next: NextFunction,
) => {
  if (!req.user) {
    return res.status(401).json({
      message: "Silakan login terlebih dahulu",
    });
  }

  if (req.user.role !== "customer") {
    return res.status(403).json({
      message: "Akses hanya untuk customer",
    });
  }

  next();
};