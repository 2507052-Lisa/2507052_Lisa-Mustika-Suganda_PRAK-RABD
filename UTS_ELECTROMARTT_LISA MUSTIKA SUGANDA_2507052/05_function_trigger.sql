--- TUGAS 5 - IMPLEMENTASI FUNCTION DAN TRIGGER ---

USE electromartt;

-- 1. Membuat stored function --

DELIMITER $$

-- Function untuk menghitung total harga

CREATE FUNCTION hitung_total(
    p_harga DECIMAL(12,2),
    p_jumlah INT
)
RETURNS DECIMAL(12,2)
DETERMINISTIC
BEGIN
    RETURN p_harga * p_jumlah;
END$$

-- Function untuk menghitung diskon 10%

CREATE FUNCTION hitung_diskon(
    p_total DECIMAL(12,2)
)
RETURNS DECIMAL(12,2)
DETERMINISTIC
BEGIN
    IF p_total >= 1000000 THEN
        RETURN p_total * 0.10;
    ELSE
        RETURN 0;
    END IF;
END$$

DELIMITER ;

-- 2. Membuat trigger validasi_penjualan --

DROP TRIGGER IF EXISTS validasi_penjualan;


DELIMITER $$

CREATE TRIGGER validasi_penjualan
BEFORE INSERT ON detail_penjualan
FOR EACH ROW
BEGIN
    DECLARE v_ada INT;
    DECLARE v_stok INT;

    IF NEW.jumlah <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Jumlah pembelian harus lebih dari 0';
    END IF;

    SELECT COUNT(*) INTO v_ada
    FROM produk
    WHERE id_produk = NEW.id_produk;

    IF v_ada = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Produk tidak terdaftar';
    END IF;

    IF NEW.harga_satuan <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Harga harus lebih dari 0';
    END IF;

    SELECT stok INTO v_stok
    FROM produk
    WHERE id_produk = NEW.id_produk;

    IF v_stok < NEW.jumlah THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Stok tidak mencukupi';
    END IF;

    SET NEW.subtotal =
        hitung_total(NEW.harga_satuan, NEW.jumlah);

END$$

DELIMITER ;

-- Membuat trigger update_stok_penjualan --

DROP TRIGGER IF EXISTS update_stok_penjualan;


DELIMITER $$

CREATE TRIGGER update_stok_penjualan
AFTER INSERT ON detail_penjualan
FOR EACH ROW
BEGIN
    DECLARE v_total DECIMAL(12,2);
    DECLARE v_diskon DECIMAL(12,2);

    UPDATE produk
    SET stok = stok - NEW.jumlah
    WHERE id_produk = NEW.id_produk;

    INSERT INTO log_stok
    (id_produk, jumlah_perubahan, tipe_transaksi, keterangan)
    VALUES (
        NEW.id_produk,
        -NEW.jumlah,
        'KELUAR',
        CONCAT('Pengurangan stok dari ', NEW.id_penjualan)
    );

    SELECT SUM(subtotal)
    INTO v_total
    FROM detail_penjualan
    WHERE id_penjualan = NEW.id_penjualan;

    SET v_diskon = hitung_diskon(v_total);

    UPDATE penjualan
    SET
        total_harga = v_total,
        diskon = v_diskon,
        total_bayar = v_total - v_diskon
    WHERE id_penjualan = NEW.id_penjualan;

END$$

DELIMITER ;

-- Memeriksa function dan trigger --

SHOW FUNCTION STATUS
WHERE Db = 'electromartt';

SHOW TRIGGERS;

-- 3. Pengujian stok sebelum transaksi --

SELECT id_produk, stok
FROM produk
WHERE id_produk IN ('PRD002', 'PRD006', 'PRD007', 'PRD008');

-- Pengujian transaksi valid --

-- Pembelian valid tanpa diskon dan pembelian produk dengan jumlah yang tersedia --

INSERT INTO penjualan
(id_penjualan, id_pelanggan, id_pegawai)
VALUES ('TRX101', 'PLG001', 'PGW002');

INSERT INTO detail_penjualan
(id_penjualan, id_produk, jumlah, harga_satuan, subtotal)
VALUES
('TRX101', 'PRD008', 5, 85000,
hitung_total(85000, 5));

SELECT *
FROM penjualan
WHERE id_penjualan = 'TRX101';

-- Pembelian valid dengan diskon --

INSERT INTO penjualan
(id_penjualan, id_pelanggan, id_pegawai)
VALUES ('TRX102', 'PLG002', 'PGW002');

INSERT INTO detail_penjualan
(id_penjualan, id_produk, jumlah, harga_satuan, subtotal)
VALUES
('TRX102', 'PRD007', 1, 4499000,
hitung_total(4499000, 1));

SELECT *
FROM penjualan
WHERE id_penjualan = 'TRX102';

INSERT INTO penjualan
(id_penjualan, id_pelanggan, id_pegawai)
VALUES ('TRX103', 'PLG004', 'PGW002');

INSERT INTO detail_penjualan
(id_penjualan, id_produk, jumlah, harga_satuan, subtotal)
VALUES
('TRX103', 'PRD002', 4, 250000,
hitung_total(250000, 4));

SELECT *
FROM penjualan
WHERE id_penjualan = 'TRX103';

-- Memeriksa stok dan log --

SELECT id_produk, stok
FROM produk
WHERE id_produk IN ('PRD002', 'PRD007', 'PRD008');

SELECT *
FROM detail_penjualan
WHERE id_penjualan IN ('TRX101', 'TRX102', 'TRX103');

SELECT *
FROM log_stok
WHERE keterangan IN (
    'Pengurangan stok dari TRX101',
    'Pengurangan stok dari TRX102',
    'Pengurangan stok dari TRX103'
);

-- Pengujian transaksi tidak valid --

INSERT INTO penjualan
(id_penjualan, id_pelanggan, id_pegawai)
VALUES ('TRX110', 'PLG003', 'PGW002');

-- Pengujian jumlah melebihi stok --

INSERT INTO detail_penjualan
(id_penjualan, id_produk, jumlah, harga_satuan, subtotal)
VALUES ('TRX110', 'PRD006', 5, 8500000, 42500000);

-- Pengujian jumlah nol --

INSERT INTO detail_penjualan
(id_penjualan, id_produk, jumlah, harga_satuan, subtotal)
VALUES ('TRX110', 'PRD002', 0, 250000, 0);

-- Pengujian jumlah negatif --

INSERT INTO detail_penjualan
(id_penjualan, id_produk, jumlah, harga_satuan, subtotal)
VALUES ('TRX110', 'PRD002', -3, 250000, 0);

-- Pengujian jumlah tidak terdaftar --

INSERT INTO detail_penjualan
(id_penjualan, id_produk, jumlah, harga_satuan, subtotal)
VALUES ('TRX110', 'PRD999', 1, 100000, 100000);

SELECT *
FROM detail_penjualan
WHERE id_penjualan = 'TRX110';

-- stok tetap 2 --

SELECT id_produk, stok
FROM produk
WHERE id_produk = 'PRD006';

DELETE FROM penjualan
WHERE id_penjualan = 'TRX110';

