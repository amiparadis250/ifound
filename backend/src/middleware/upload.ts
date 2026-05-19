import multer from 'multer';
import { v2 as cloudinary } from 'cloudinary';

let configured = false;

function ensureConfig() {
  if (!configured) {
    cloudinary.config({
      cloud_name: process.env.CLOUDINARY_CLOUD_NAME,
      api_key: process.env.CLOUDINARY_API_KEY,
      api_secret: process.env.CLOUDINARY_API_SECRET,
    });
    configured = true;
  }
}

export const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 10 * 1024 * 1024 },
  fileFilter: (_req, file, cb) => {
    console.log('[MULTER FILTER] file:', file.fieldname, file.mimetype, file.originalname);
    const allowed = ['image/jpeg', 'image/png', 'image/webp'];
    if (!allowed.includes(file.mimetype)) {
      console.log('[MULTER FILTER] REJECTED mimetype:', file.mimetype);
    }
    cb(null, allowed.includes(file.mimetype));
  },
});

export async function uploadToCloudinary(file: Express.Multer.File, folder: string = 'ifound'): Promise<string> {
  ensureConfig();
  return new Promise((resolve, reject) => {
    cloudinary.uploader.upload_stream(
      { folder, resource_type: 'image' },
      (error, result) => {
        if (error || !result) {
          console.error('Cloudinary upload error:', error);
          reject(error || new Error('Upload failed'));
        } else {
          resolve(result.secure_url);
        }
      }
    ).end(file.buffer);
  });
}
