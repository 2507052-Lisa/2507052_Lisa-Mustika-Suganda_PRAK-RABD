--- TUGAS 2 - HAK AKSES BERBASIS ROLE (Menggunakann Mysql) ----

USE electromartt;

-- 1. Membuat role
CREATE ROLE role_adminn;
CREATE ROLE role_penjualann;
CREATE ROLE role_gudangg;
CREATE ROLE role_manajerr;

-- 2. Memberi hak akses dengan GRANT

-- role_admin: mengelola seluruh objek di database electromartt
GRANT ALL PRIVILEGES ON electromartt.* TO role_adminn;

-- role_penjualan: melihat produk dan pelanggan, menginput transaksi
GRANT SELECT ON electromartt.produk TO role_penjualann;
GRANT SELECT ON electromartt.pelanggan TO role_penjualann;
GRANT SELECT, INSERT, UPDATE ON electromartt.penjualan TO role_penjualann;
GRANT SELECT, INSERT, UPDATE ON electromartt.detail_penjualan TO role_penjualann;

-- role_gudang: melihat produk dan memperbarui stok (hanya kolom stok)
GRANT SELECT ON electromartt.produk TO role_gudangg;
GRANT UPDATE (stok) ON electromartt.produk TO role_gudangg;
GRANT SELECT, INSERT, UPDATE ON electromartt.log_stok TO role_gudangg;

-- role_manajer: melihat produk dan laporan penjualan (hanya baca)
GRANT SELECT ON electromartt.produk TO role_manajerr;
GRANT SELECT ON electromartt.penjualan TO role_manajerr;
GRANT SELECT ON electromartt.detail_penjualan TO role_manajerr;

-- 3. Mencabut hak akses dengan REVOKE

-- Pegawai penjualan tidak boleh mengubah transaksi yang sudah tercatat
REVOKE UPDATE ON electromartt.penjualan FROM role_penjualann;
REVOKE UPDATE ON electromartt.detail_penjualan FROM role_penjualann;

-- Log stok tidak boleh diubah oleh gudang
REVOKE UPDATE ON electromartt.log_stok FROM role_gudangg;

# 4. Membuat akun pengguna
CREATE USER 'user_admin'@'localhost' IDENTIFIED BY 'Admin_2026';
CREATE USER 'user_penjualan'@'localhost' IDENTIFIED BY 'Sales_2026';
CREATE USER 'user_gudang'@'localhost' IDENTIFIED BY 'Gudang_2026';
CREATE USER 'user_manajer'@'localhost' IDENTIFIED BY 'Manajer_2026';

-- 5. Menghubungkan pengguna dengan role
GRANT role_adminn TO 'user_admin'@'localhost';
GRANT role_penjualann TO 'user_penjualan'@'localhost';
GRANT role_gudangg TO 'user_gudang'@'localhost';
GRANT role_manajerr TO 'user_manajer'@'localhost';

-- Mengaktifkan role secara otomatis saat user login
SET DEFAULT ROLE role_adminn TO 'user_admin'@'localhost';
SET DEFAULT ROLE role_penjualann TO 'user_penjualan'@'localhost';
SET DEFAULT ROLE role_gudangg TO 'user_gudang'@'localhost';
SET DEFAULT ROLE role_manajerr TO 'user_manajer'@'localhost';

-- Cek hasil konfigurasi
SHOW GRANTS FOR role_adminn;
SHOW GRANTS FOR role_penjualann;
SHOW GRANTS FOR role_gudangg;
SHOW GRANTS FOR role_manajerr;

-- 6. PENGUJIAN HAK AKSES

----- 6.1 Koneksi: user_penjualan / Sales_2026 -----
 
USE electromartt;
SELECT CURRENT_USER(), CURRENT_ROLE();

-- Yang BERHASIL
SELECT * FROM produk;
SELECT * FROM pelanggan;
START TRANSACTION;
INSERT INTO penjualan (id_penjualan, id_pelanggan, id_pegawai) VALUES ('TRX900', 'PLG001', 'PGW002');
SELECT * FROM penjualan WHERE id_penjualan = 'TRX900';
ROLLBACK;

-- Yang DITOLAK (muncul pesan command denied)
ALTER TABLE produk ADD COLUMN catatan VARCHAR(50);
SELECT * FROM log_stok;
UPDATE produk SET harga = 1000 WHERE id_produk = 'PRD001';
UPDATE penjualan SET diskon = 0 WHERE id_penjualan = 'TRX001';
DELETE FROM penjualan WHERE id_penjualan = 'TRX001';

----- 6.2 Koneksi: user_gudang / Gudang_2026 -----
 
USE electromartt;
SELECT CURRENT_USER(), CURRENT_ROLE();

-- Yang BERHASIL
SELECT id_produk, nama_produk, stok FROM produk;
START TRANSACTION;
UPDATE produk SET stok = stok + 5 WHERE id_produk = 'PRD003';
SELECT id_produk, stok FROM produk WHERE id_produk = 'PRD003';
ROLLBACK;

START TRANSACTION;
INSERT INTO log_stok (id_produk, jumlah_perubahan, tipe_transaksi, keterangan)
VALUES ('PRD003', 5, 'MASUK', 'Uji hak akses gudang');
SELECT * FROM log_stok ORDER BY id_log DESC LIMIT 1;
ROLLBACK;

-- Yang DITOLAK
UPDATE produk SET harga = 1000 WHERE id_produk = 'PRD003';
SELECT * FROM penjualan;
UPDATE log_stok SET jumlah_perubahan = 0 WHERE id_log = 1;
DROP TABLE produk;

 ----- 6.3 Koneksi: user_manajer / Manajer_2026 -----
 
USE electromartt;
SELECT CURRENT_USER(), CURRENT_ROLE();

# Yang BERHASIL
SELECT * FROM penjualan;
SELECT * FROM produk;

# Yang DITOLAK
UPDATE produk SET stok = 0;
INSERT INTO penjualan (id_penjualan) VALUES ('TRX901');
SELECT * FROM pegawai;
SELECT * FROM log_stok;


 ----- 6.4 Koneksi: user_admin / Admin_2026 -----
 
USE electromartt;
SELECT CURRENT_USER(), CURRENT_ROLE();
SELECT * FROM pegawai;
SELECT * FROM log_stok;
SHOW GRANTS;