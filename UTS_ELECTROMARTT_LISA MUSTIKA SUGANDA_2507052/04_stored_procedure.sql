--- TUGAS 4 - STORED PROCEDURE ---


USE electromartt;

DELIMITER //

-- 1. SP_Tampil_Produk : menampilkan seluruh data produk

CREATE PROCEDURE SP_Tampil_Produk()
BEGIN
    SELECT * FROM produk;
END //

-- 2. SP_Tambah_Produk : menambahkan produk baru menggunakan parameter

CREATE PROCEDURE SP_Tambah_Produk(
    IN p_id VARCHAR(10),
    IN p_nama VARCHAR(100),
    IN p_kategori VARCHAR(50),
    IN p_harga DECIMAL(12,2),
    IN p_stok INT
)
BEGIN
    INSERT INTO produk (id_produk, nama_produk, kategori, harga, stok)
    VALUES (p_id, p_nama, p_kategori, p_harga, p_stok);

-- Stok awal dicatat ke log_stok

    INSERT INTO log_stok (id_produk, jumlah_perubahan, tipe_transaksi, keterangan)
    VALUES (p_id, p_stok, 'MASUK', 'Stok awal produk baru');
END //

-- 3. SP_Ubah_Harga : mengubah harga berdasarkan ID produk dan harga baru

CREATE PROCEDURE SP_Ubah_Harga(
    IN p_id VARCHAR(10),
    IN p_harga_baru DECIMAL(12,2)
)
BEGIN
    UPDATE produk
    SET harga = p_harga_baru
    WHERE id_produk = p_id;
END //

-- Procedure contoh, nanti dihapus dengan DROP PROCEDURE

CREATE PROCEDURE SP_Contoh()
BEGIN
    SELECT 'Ini procedure contoh' AS pesan;
END //

DELIMITER ;

-- Cek procedure yang sudah dibuat

SHOW PROCEDURE STATUS WHERE Db = 'electromartt';


--- PENGUJIAN ---

-- Menampilkan produk

CALL SP_Tampil_Produk();

-- Menambah produk (2 data berbeda)

CALL SP_Tambah_Produk('PRD011', 'Power Bank Anker 20000mAh', 'Aksesoris', 650000, 30);
CALL SP_Tambah_Produk('PRD012', 'Speaker JBL Flip 6', 'Audio', 1800000, 15);

-- Cek produk baru dan log stoknya

CALL SP_Tampil_Produk();
SELECT * FROM log_stok WHERE id_produk IN ('PRD011', 'PRD012');

-- Mengubah harga (2 data berbeda)

SELECT id_produk, nama_produk, harga FROM produk WHERE id_produk IN ('PRD011', 'PRD012');
CALL SP_Ubah_Harga('PRD011', 700000);
CALL SP_Ubah_Harga('PRD012', 1750000);
SELECT id_produk, nama_produk, harga FROM produk WHERE id_produk IN ('PRD011', 'PRD012');

-- Menghapus procedure

CALL SP_Contoh();
DROP PROCEDURE SP_Contoh;
SHOW PROCEDURE STATUS WHERE Db = 'electromartt';
