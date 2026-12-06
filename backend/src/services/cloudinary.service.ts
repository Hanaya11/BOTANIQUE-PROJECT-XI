import cloudinary from "../config/cloudinary.js";

export const uploadImage = async (file: Buffer): Promise<string> => {
  return new Promise((resolve, reject) => {
    const uploadStream = cloudinary.uploader.upload_stream(
      {
        folder: "botanique/products",
        resource_type: "image",
      },
      (error, result) => {
        if (error) {
          return reject(error);
        }

        if (!result) {
          return reject(new Error("Upload gambar gagal"));
        }

        resolve(result.secure_url);
      },
    );

    uploadStream.end(file);
  });
};

export const deleteImage = async (imageUrl: string): Promise<void> => {
  try {
    const publicId = imageUrl.split("/").slice(-2).join("/").split(".")[0];

    const result = await cloudinary.uploader.destroy(publicId);

    if (result.result !== "ok" && result.result !== "not found") {
      throw new Error("Gagal menghapus gambar Cloudinary");
    }
  } catch (error) {
    throw error;
  }
};