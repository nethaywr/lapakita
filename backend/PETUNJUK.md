# Backend Lapakita - Tahap 1

1. Buka pgAdmin, klik kanan Databases > Create > Database, nama: `lapakita`.
2. Salin `.env.example` menjadi `.env`, lalu ganti `KATA_SANDI` dengan kata sandi PostgreSQL kamu.
3. Di terminal VS Code:
   cd C:\lapakita\backend
   npm install
   npm run db:siapkan
   npm run db:isi
   npm run dev
4. Buka http://localhost:3000/api/kesehatan  -> harus muncul jumlah pasar 3, produk 74, voucher 3.
   Coba juga /api/pasar dan /api/produk?kategori=Buah

## Tahap 2: login, profil, alamat, keranjang

Tidak ada paket baru, jadi cukup timpa folder lalu jalankan ulang `npm run dev`
(tidak perlu db:siapkan lagi, tabelnya sudah ada).

Coba di PowerShell (satu per satu):

    $r = Invoke-RestMethod -Method Post http://localhost:3000/api/auth/masuk -ContentType 'application/json' -Body '{"telepon":"0812345678","kode":"123456"}'
    $r.data
    $h = @{ Authorization = "Bearer $($r.data.token)" }
    Invoke-RestMethod http://localhost:3000/api/saya -Headers $h
    Invoke-RestMethod -Method Post http://localhost:3000/api/alamat -Headers $h -ContentType 'application/json' -Body '{"label":"Rumah","penerima":"Budi","hp":"0812345678","alamat":"Jl. Mawar 1"}'
    Invoke-RestMethod -Method Put http://localhost:3000/api/keranjang/1 -Headers $h -ContentType 'application/json' -Body '{"jumlah":2}'
    (Invoke-RestMethod http://localhost:3000/api/keranjang -Headers $h).data

Kode OTP: angka 4-6 digit apa saja (dummy).

## Tahap 3: checkout dan pesanan

Tidak ada paket baru dan tidak ada tabel baru. Timpa folder, server restart sendiri.
Lanjutan dari tes tahap 2 (variabel $h masih ada; pastikan keranjang berisi cukup, minimal Rp 30.000):

    Invoke-RestMethod -Method Put http://localhost:3000/api/keranjang/2 -Headers $h -ContentType 'application/json' -Body '{"jumlah":10}'
    Invoke-RestMethod -Method Post http://localhost:3000/api/alamat -Headers $h -ContentType 'application/json' -Body '{"label":"Rumah","penerima":"Budi","hp":"0812345678","alamat":"Jl. Mawar 1"}'
    (Invoke-RestMethod http://localhost:3000/api/jadwal?pasar_id=1).data.besok
    (Invoke-RestMethod -Method Post http://localhost:3000/api/pesanan/ringkasan -Headers $h -ContentType 'application/json' -Body '{"voucher":"HEMAT10"}').data
    Invoke-RestMethod -Method Post http://localhost:3000/api/pesanan -Headers $h -ContentType 'application/json' -Body '{"hari":1,"batch":1,"metode_bayar":"QRIS","voucher":"HEMAT10"}'
    (Invoke-RestMethod http://localhost:3000/api/pesanan -Headers $h).data

Untuk mencoba jam lain (demo): tambahkan -Headers @{Authorization=...; 'X-Jam-Simulasi'='07:15'}
