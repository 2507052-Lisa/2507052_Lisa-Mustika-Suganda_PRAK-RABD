--- TUGAS 6 - SQL VIEW ---

USE electromartt;

-- 1. View dari satu tabel
CREATE VIEW View_Produk AS
SELECT id_produk, nama_produk, kategori, harga,
       CASE
           WHEN stok = 0 THEN 'Habis'
           WHEN stok < 5 THEN 'Terbatas'
           ELSE 'Tersedia'
       END AS status_stok
FROM produk;

-- 2. View dengan JOIN (transaksi beserta nama pelanggan dan pegawai)

CREATE VIEW View_Transaksi AS
SELECT p.id_penjualan, p.tanggal, pl.nama_pelanggan, pg.nama_pegawai,
       p.total_harga, p.diskon, p.total_bayar
FROM penjualan p
JOIN pelanggan pl ON p.id_pelanggan = pl.id_pelanggan
JOIN pegawai pg ON p.id_pegawai = pg.id_pegawai;

-- 3. View dengan fungsi agregasi (laporan per bulan)

CREATE VIEW View_Laporan_Penjualan AS
SELECT DATE_FORMAT(tanggal, '%Y-%m') AS periode,
       COUNT(*) AS jumlah_transaksi,
       SUM(total_harga) AS total_penjualan,
       SUM(diskon) AS total_diskon,
       SUM(total_bayar) AS total_pendapatan
FROM penjualan
GROUP BY DATE_FORMAT(tanggal, '%Y-%m');

-- 4. View stok rendah (stok di bawah 5) dengan WITH CHECK OPTION

CREATE VIEW View_Stok_Rendah AS
SELECT id_produk, nama_produk, kategori, stok
FROM produk
WHERE stok < 5
WITH CHECK OPTION;

-- View contoh, nanti dihapus dengan DROP VIEW

CREATE VIEW View_Contoh AS
SELECT nama_pelanggan, email FROM pelanggan;

--- PENGUJIAN ---

-- Cek view yang sudah dibuat

SHOW FULL TABLES WHERE Table_type = 'VIEW';

-- View_Produk

SELECT * FROM View_Produk;
SELECT * FROM View_Produk WHERE kategori = 'Aksesoris';

-- View_Transaksi (hasil JOIN)

SELECT * FROM View_Transaksi;

-- View_Laporan_Penjualan (hasil agregasi)

SELECT * FROM View_Laporan_Penjualan;

-- View_Stok_Rendah

SELECT * FROM View_Stok_Rendah;


-- Pengujian WITH CHECK OPTION

START TRANSACTION;

-- Berhasil, karena stok 2 masih di bawah 5

UPDATE View_Stok_Rendah SET stok = 2 WHERE id_produk = 'PRD003';
SELECT id_produk, stok FROM produk WHERE id_produk = 'PRD003';

-- Ditolak (muncul error CHECK OPTION failed), karena stok 50 tidak memenuhi syarat view

UPDATE View_Stok_Rendah SET stok = 50 WHERE id_produk = 'PRD003';

ROLLBACK;

-- Stok kembali seperti semula

SELECT id_produk, stok FROM produk WHERE id_produk = 'PRD003';


-- Menghapus view

DROP VIEW View_Contoh;
SHOW FULL TABLES WHERE Table_type = 'VIEW';
