-- Rancangan tabel Lapakita tahap awal. Uang = rupiah bulat. Waktu = timestamptz.

CREATE TABLE pengguna (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  telepon       text        NOT NULL UNIQUE,             -- tanpa 0 atau 62 di depan, mis. 81234567
  nama          text        NOT NULL DEFAULT '',
  email         text        NOT NULL DEFAULT '',
  bahasa        text        NOT NULL DEFAULT 'id',
  notifikasi    boolean     NOT NULL DEFAULT true,
  metode_utama  text,                                    -- metode bayar utama, boleh kosong
  saldo         integer     NOT NULL DEFAULT 0 CHECK (saldo >= 0),
  dibuat_pada   timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE alamat (
  id           bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pengguna_id  bigint      NOT NULL REFERENCES pengguna(id) ON DELETE CASCADE,
  label        text        NOT NULL,
  penerima     text        NOT NULL,
  hp           text        NOT NULL,
  alamat       text        NOT NULL,
  catatan      text        NOT NULL DEFAULT '',
  lat          double precision,
  lng          double precision,
  bawaan       boolean     NOT NULL DEFAULT false,
  dibuat_pada  timestamptz NOT NULL DEFAULT now()
);
-- Setiap pengguna hanya boleh punya satu alamat bawaan.
CREATE UNIQUE INDEX alamat_satu_bawaan ON alamat (pengguna_id) WHERE bawaan;

CREATE TABLE pasar (
  id               bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nama             text         NOT NULL UNIQUE,
  jarak_km         numeric(4,1) NOT NULL,
  jam_buka         time         NOT NULL,
  jam_tutup        time         NOT NULL,
  lat              double precision,
  lng              double precision,
  dalam_jangkauan  boolean      NOT NULL DEFAULT true,
  aktif            boolean      NOT NULL DEFAULT true
);

CREATE TABLE produk (
  id             bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pasar_id       bigint  NOT NULL REFERENCES pasar(id),
  nama           text    NOT NULL,
  satuan         text    NOT NULL,
  lapak          text    NOT NULL,
  harga          integer NOT NULL CHECK (harga > 0),
  kategori       text    NOT NULL CHECK (kategori IN
                   ('Sayur', 'Buah', 'Bumbu Dapur', 'Ikan & Daging', 'Telur, Tahu & Tempe')),
  deskripsi      text    NOT NULL DEFAULT 'Segar, dipilih langsung dari lapak di pasar. Harga tetap, sudah termasuk biaya belanja.',
  berkas_gambar  text,                                   -- kosong = nama gambar diambil dari nama produk
  tersedia       boolean NOT NULL DEFAULT true,
  UNIQUE (pasar_id, nama)
);
CREATE INDEX produk_pasar_kategori ON produk (pasar_id, kategori);

CREATE TABLE keranjang_item (
  pengguna_id  bigint  NOT NULL REFERENCES pengguna(id) ON DELETE CASCADE,
  produk_id    bigint  NOT NULL REFERENCES produk(id),
  jumlah       integer NOT NULL CHECK (jumlah > 0),
  catatan      text    NOT NULL DEFAULT '',
  PRIMARY KEY (pengguna_id, produk_id)
);

CREATE TABLE voucher (
  kode             text PRIMARY KEY,
  judul            text    NOT NULL,
  syarat           text    NOT NULL,
  jenis            text    NOT NULL CHECK (jenis IN ('persen', 'nominal', 'ongkir')),
  nilai            integer NOT NULL DEFAULT 0,
  minimum_belanja  integer NOT NULL DEFAULT 0,
  maks_diskon      integer NOT NULL DEFAULT 0,
  hanya_pertama    boolean NOT NULL DEFAULT false,
  aktif            boolean NOT NULL DEFAULT true
);

CREATE TABLE pesanan (
  id             bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  kode           text        NOT NULL UNIQUE,            -- mis. LPK-261209-001
  pengguna_id    bigint      NOT NULL REFERENCES pengguna(id),
  pasar_id       bigint      NOT NULL REFERENCES pasar(id),
  -- Salinan alamat saat memesan, supaya pesanan lama tidak ikut berubah.
  penerima       text        NOT NULL,
  hp             text        NOT NULL,
  alamat         text        NOT NULL,
  catatan_kurir  text        NOT NULL DEFAULT '',
  tanggal_kirim  date        NOT NULL,
  batch          smallint    NOT NULL CHECK (batch BETWEEN 1 AND 3),
  subtotal       integer     NOT NULL CHECK (subtotal >= 0),
  ongkir         integer     NOT NULL DEFAULT 0,
  biaya_layanan  integer     NOT NULL DEFAULT 0,
  diskon         integer     NOT NULL DEFAULT 0,
  total          integer     NOT NULL CHECK (total >= 0),
  metode_bayar   text        NOT NULL,
  status_bayar   text        NOT NULL DEFAULT 'Belum dibayar' CHECK (status_bayar IN ('Belum dibayar', 'Dibayar')),
  status         text        NOT NULL DEFAULT 'Pesanan Diterima' CHECK (status IN
                   ('Pesanan Diterima', 'Sedang Belanja di Pasar', 'Sedang Dikemas',
                    'Dalam Pengiriman', 'Selesai', 'Dibatalkan')),
  voucher_kode   text        REFERENCES voucher(kode),
  bintang        smallint    CHECK (bintang BETWEEN 1 AND 5),
  ulasan         text        NOT NULL DEFAULT '',
  komplain       text,
  dibuat_pada    timestamptz NOT NULL DEFAULT now(),
  selesai_pada   timestamptz
);
CREATE INDEX pesanan_pengguna ON pesanan (pengguna_id, dibuat_pada DESC);

CREATE TABLE item_pesanan (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pesanan_id    bigint  NOT NULL REFERENCES pesanan(id) ON DELETE CASCADE,
  produk_id     bigint  REFERENCES produk(id),
  nama          text    NOT NULL,                        -- salinan saat dipesan
  satuan        text    NOT NULL,
  lapak         text    NOT NULL DEFAULT '',
  harga_satuan  integer NOT NULL CHECK (harga_satuan > 0),
  jumlah        integer NOT NULL CHECK (jumlah > 0),
  catatan       text    NOT NULL DEFAULT ''
);
CREATE INDEX item_pesanan_pesanan ON item_pesanan (pesanan_id);

CREATE TABLE riwayat_status (
  id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pesanan_id  bigint      NOT NULL REFERENCES pesanan(id) ON DELETE CASCADE,
  status      text        NOT NULL,
  waktu       timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX riwayat_status_pesanan ON riwayat_status (pesanan_id, waktu);

CREATE TABLE pesan_chat (
  id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pesanan_id      bigint      NOT NULL REFERENCES pesanan(id) ON DELETE CASCADE,
  peran           text        NOT NULL CHECK (peran IN ('picker', 'kurir', 'bantuan')),
  dari_pelanggan  boolean     NOT NULL,
  teks            text        NOT NULL,
  tawaran         jsonb,                                 -- tawaran barang habis: barang, pengganti, jawaban
  dibaca          boolean     NOT NULL DEFAULT false,
  dibuat_pada     timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX pesan_chat_percakapan ON pesan_chat (pesanan_id, peran, dibuat_pada);

CREATE TABLE mutasi_saldo (
  id           bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pengguna_id  bigint      NOT NULL REFERENCES pengguna(id) ON DELETE CASCADE,
  jumlah       integer     NOT NULL CHECK (jumlah <> 0), -- positif = masuk, negatif = keluar
  keterangan   text        NOT NULL,
  status       text,                                     -- mis. 'Diproses' untuk penarikan
  pesanan_id   bigint      REFERENCES pesanan(id),
  dibuat_pada  timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX mutasi_saldo_pengguna ON mutasi_saldo (pengguna_id, dibuat_pada DESC);
