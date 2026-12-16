# Lapakita

Lapakita adalah aplikasi mobile e-grocery berbasis Flutter dan Node.js untuk memudahkan pelanggan berbelanja kebutuhan pokok di pasar tradisional dengan sistem pengiriman terjadwal (batch/time-slot).

## Teknologi

- **Frontend:** Flutter (Dart)  
- **Backend:** Node.js & Express.js  
- **Database:** PostgreSQL

## Struktur Folder

```
lapakita/
├── backend/                # REST API (Node.js)
├── database/               # File dump database PostgreSQL
│   └── lapakita_db.sql
├── frontend/               # Aplikasi mobile customer (Flutter)
└── README.md
```

## Cara Menjalankan Proyek

### 1\. Database (PostgreSQL)

1. Buka pgAdmin dan buat database baru bernama `lapakita`.  
2. Klik kanan pada database `lapakita`, lalu pilih **Query Tool**.  
3. Buka file `database/lapakita_db.sql` menggunakan ikon folder (Open File).  
4. Klik **Execute (F5)** untuk menjalankan skema tabel beserta data awalnya.

### 2\. Backend (Node.js)

1. Masuk ke direktori backend:

```sh
cd backend
```

2. Install dependencies:

```sh
npm install
```

3. Buat file `.env` di dalam folder `backend/` dan isi konfigurasi database lokal:  
   ```env
   PORT=3000
   DB_HOST=localhost
   DB_PORT=5432
   DB_USER=postgres
   DB_PASSWORD=password_postgres_anda
   DB_NAME=lapakita
   ```  
4. Jalankan server:

```sh
npm start
```

### 3\. Frontend (Flutter)

1. Masuk ke direktori frontend:

```sh
cd frontend
```

2. Unduh package yang dibutuhkan:

```sh
flutter pub get
```

3. Sesuaikan alamat Base URL API di dalam proyek Flutter agar mengarah ke server backend yang aktif (gunakan `http://10.0.2.2:3000` jika memakai emulator Android, atau IP lokal komputer jika memakai HP fisik).  
4. Jalankan aplikasi:

```sh
flutter run
```

## Catatan Penggunaan

Aplikasi ini ditujukan untuk sisi pelanggan (customer). Pengguna dapat langsung masuk atau mendaftar melalui halaman awal tanpa perlu kata sandi (password).

## Pengembang

- **Netha Yuwira Almaizzani** (24051214185)  
  Prodi S1 Sistem Informasi, Universitas Negeri Surabaya
