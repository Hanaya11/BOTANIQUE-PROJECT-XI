# BOTANIQUÉ frontend

## Menjalankan aplikasi

1. Siapkan MySQL dan isi `backend/.env` berdasarkan `backend/.env.example`.
   Pastikan database `DB_NAME` beserta tabel yang dipakai backend sudah tersedia.
2. Jalankan backend dari folder `backend` dengan `npm install` lalu `npm run dev`.
   API berjalan di port `3000` secara default.
3. Jalankan frontend dari folder `frontend`:

   ```sh
   flutter pub get
   flutter run
   ```

Frontend memakai `http://192.168.1.7:3000/api` secara default untuk menjangkau
backend dari perangkat di jaringan lokal. Jika alamat IP komputer atau jaringan
berbeda, arahkan ke alamat host backend yang dapat dijangkau perangkat:

```sh
flutter run --dart-define=BOTANIQUE_API_URL=http://<IP-KOMPUTER>:3000/api
```

HP dan komputer backend harus tersambung ke jaringan yang sama. Android Emulator
tetap dapat memakai `http://10.0.2.2:3000/api` dengan define yang sama. Untuk
produksi, gunakan HTTPS.
