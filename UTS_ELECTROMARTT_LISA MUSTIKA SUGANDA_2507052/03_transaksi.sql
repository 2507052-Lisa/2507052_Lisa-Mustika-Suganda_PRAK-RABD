--- TUGAS 3 - PENGELOLAAN TRANSAKSI ---

USE electromartt;

-- Kondisi awal stok
SELECT id_produk, nama_produk, stok FROM produk
WHERE id_produk IN ('PRD001', 'PRD002', 'PRD006', 'PRD009', 'PRD010');


-- SKENARIO A - Transaksi berhasil (COMMIT)
-- Pelanggan membeli 1 Laptop dan 2 Mouse

START TRANSACTION;

INSERT INTO penjualan (id_penjualan, tanggal, id_pelanggan, id_pegawai, total_harga, diskon, total_bayar)
VALUES ('TRX005', '2026-11-10 09:00:00', 'PLG005', 'PGW002', 0, 0, 0);

INSERT INTO detail_penjualan (id_penjualan, id_produk, jumlah, harga_satuan, subtotal)
VALUES ('TRX005', 'PRD001', 1, 14500000, 14500000);

INSERT INTO detail_penjualan (id_penjualan, id_produk, jumlah, harga_satuan, subtotal)
VALUES ('TRX005', 'PRD002', 2, 250000, 500000);

UPDATE produk SET stok = stok - 1 WHERE id_produk = 'PRD001';
UPDATE produk SET stok = stok - 2 WHERE id_produk = 'PRD002';

INSERT INTO log_stok (id_produk, jumlah_perubahan, tipe_transaksi, keterangan)
VALUES ('PRD001', -1, 'KELUAR', 'Pengurangan stok dari TRX005');

INSERT INTO log_stok (id_produk, jumlah_perubahan, tipe_transaksi, keterangan)
VALUES ('PRD002', -2, 'KELUAR', 'Pengurangan stok dari TRX005');

-- Total 15.000.000, diskon 10% = 1.500.000, total bayar 13.500.000

UPDATE penjualan
SET total_harga = 15000000, diskon = 1500000, total_bayar = 13500000
WHERE id_penjualan = 'TRX005';

-- Periksa dulu sebelum COMMIT

SELECT * FROM penjualan WHERE id_penjualan = 'TRX005';
SELECT id_produk, stok FROM produk WHERE id_produk IN ('PRD001', 'PRD002');

COMMIT;

-- Bukti setelah COMMIT

SELECT * FROM penjualan WHERE id_penjualan = 'TRX005';
SELECT * FROM detail_penjualan WHERE id_penjualan = 'TRX005';
SELECT id_produk, stok FROM produk WHERE id_produk IN ('PRD001', 'PRD002');
SELECT * FROM log_stok WHERE keterangan LIKE '%TRX005%';


-- SKENARIO B - Transaksi gagal (ROLLBACK)
-- Smart TV (PRD006) stoknya hanya 2, tetapi pelanggan membeli 5

SELECT id_produk, stok FROM produk WHERE id_produk = 'PRD006';

START TRANSACTION;

INSERT INTO penjualan (id_penjualan, tanggal, id_pelanggan, id_pegawai, total_harga, diskon, total_bayar)
VALUES ('TRX006', '2026-11-10 10:00:00', 'PLG001', 'PGW002', 42500000, 4250000, 38250000);

INSERT INTO detail_penjualan (id_penjualan, id_produk, jumlah, harga_satuan, subtotal)
VALUES ('TRX006', 'PRD006', 5, 8500000, 42500000);

-- Perintah ini akan error karena stok menjadi negatif (melanggar CHECK stok >= 0)

UPDATE produk SET stok = stok - 5 WHERE id_produk = 'PRD006';

-- Karena gagal, seluruh perubahan dibatalkan

ROLLBACK;

-- Bukti transaksi dibatalkan

SELECT * FROM penjualan WHERE id_penjualan = 'TRX006';
SELECT * FROM detail_penjualan WHERE id_penjualan = 'TRX006';
SELECT id_produk, stok FROM produk WHERE id_produk = 'PRD006';

-- SKENARIO C - Pembatalan sebagian (SAVEPOINT)
-- Pelanggan membeli 1 Webcam lalu 1 Printer, Printer dibatalkan

START TRANSACTION;

INSERT INTO penjualan (id_penjualan, tanggal, id_pelanggan, id_pegawai, total_harga, diskon, total_bayar)
VALUES ('TRX007', '2026-11-10 11:00:00', 'PLG003', 'PGW002', 0, 0, 0);

-- Item pertama: Webcam
INSERT INTO detail_penjualan (id_penjualan, id_produk, jumlah, harga_satuan, subtotal)
VALUES ('TRX007', 'PRD010', 1, 950000, 950000);

UPDATE produk SET stok = stok - 1 WHERE id_produk = 'PRD010';

INSERT INTO log_stok (id_produk, jumlah_perubahan, tipe_transaksi, keterangan)
VALUES ('PRD010', -1, 'KELUAR', 'Pengurangan stok dari TRX007');

SAVEPOINT setelah_webcam;

-- Item kedua: Printer (akan dibatalkan)
INSERT INTO detail_penjualan (id_penjualan, id_produk, jumlah, harga_satuan, subtotal)
VALUES ('TRX007', 'PRD009', 1, 2400000, 2400000);

UPDATE produk SET stok = stok - 1 WHERE id_produk = 'PRD009';

INSERT INTO log_stok (id_produk, jumlah_perubahan, tipe_transaksi, keterangan)
VALUES ('PRD009', -1, 'KELUAR', 'Pengurangan stok dari TRX007');

-- Sementara ada 2 item
SELECT * FROM detail_penjualan WHERE id_penjualan = 'TRX007';

-- Batalkan hanya perubahan setelah savepoint
ROLLBACK TO SAVEPOINT setelah_webcam;

-- Sekarang tinggal 1 item (Webcam)
SELECT * FROM detail_penjualan WHERE id_penjualan = 'TRX007';

-- Menghapus penanda savepoint (ini bukan COMMIT)
RELEASE SAVEPOINT setelah_webcam;

-- Total sesuai item yang tersisa
UPDATE penjualan
SET total_harga = 950000, diskon = 0, total_bayar = 950000
WHERE id_penjualan = 'TRX007';

COMMIT;

-- Bukti hasil akhir
SELECT * FROM penjualan WHERE id_penjualan = 'TRX007';
SELECT * FROM detail_penjualan WHERE id_penjualan = 'TRX007';
SELECT id_produk, stok FROM produk WHERE id_produk IN ('PRD009', 'PRD010');
SELECT * FROM log_stok WHERE keterangan LIKE '%TRX007%';
