-- ====================================================================
-- 01_schema_planB.sql
-- Penyesuaian skema database untuk mendukung Plan B (Dataset Coffee Shop)
-- Kompatibel MariaDB 10.4.32 | Collation Konsisten: utf8mb4_general_ci
-- ====================================================================

-- 1. Tambah kolom penanda dataset pada tabel products (idempoten)
SET @col_exist_kategori := (SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'products' AND COLUMN_NAME = 'kategori_dataset');
SET @sql_kategori := IF(@col_exist_kategori = 0,
    'ALTER TABLE `products` ADD COLUMN `kategori_dataset` VARCHAR(50) NULL AFTER `kategori`',
    'SELECT "Column kategori_dataset already exists"');
PREPARE stmt FROM @sql_kategori; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @col_exist_tipe := (SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'products' AND COLUMN_NAME = 'tipe_dataset');
SET @sql_tipe := IF(@col_exist_tipe = 0,
    'ALTER TABLE `products` ADD COLUMN `tipe_dataset` VARCHAR(50) NULL AFTER `kategori_dataset`',
    'SELECT "Column tipe_dataset already exists"');
PREPARE stmt FROM @sql_tipe; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @col_exist_ukuran := (SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'products' AND COLUMN_NAME = 'ukuran');
SET @sql_ukuran := IF(@col_exist_ukuran = 0,
    'ALTER TABLE `products` ADD COLUMN `ukuran` VARCHAR(20) NULL AFTER `tipe_dataset`',
    'SELECT "Column ukuran already exists"');
PREPARE stmt FROM @sql_ukuran; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @col_exist_kode := (SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'products' AND COLUMN_NAME = 'kode_produk_dataset');
SET @sql_kode := IF(@col_exist_kode = 0,
    'ALTER TABLE `products` ADD COLUMN `kode_produk_dataset` INT(11) NULL AFTER `ukuran`',
    'SELECT "Column kode_produk_dataset already exists"');
PREPARE stmt FROM @sql_kode; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @col_exist_harga_ref := (SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'products' AND COLUMN_NAME = 'harga_dolar_ref');
SET @sql_harga_ref := IF(@col_exist_harga_ref = 0,
    'ALTER TABLE `products` ADD COLUMN `harga_dolar_ref` DECIMAL(8,2) NULL AFTER `harga`',
    'SELECT "Column harga_dolar_ref already exists"');
PREPARE stmt FROM @sql_harga_ref; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 2. Tambah kolom metadata pada recommendation_logs (idempoten)
SET @col_exist_sumber := (SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'recommendation_logs' AND COLUMN_NAME = 'sumber_model');
SET @sql_sumber := IF(@col_exist_sumber = 0,
    'ALTER TABLE `recommendation_logs` ADD COLUMN `sumber_model` VARCHAR(50) DEFAULT "public_dataset" AFTER `source`',
    'SELECT "Column sumber_model already exists"');
PREPARE stmt FROM @sql_sumber; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @col_exist_label_k := (SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'recommendation_logs' AND COLUMN_NAME = 'label_keramaian');
SET @sql_label_k := IF(@col_exist_label_k = 0,
    'ALTER TABLE `recommendation_logs` ADD COLUMN `label_keramaian` VARCHAR(20) NULL AFTER `sumber_model`',
    'SELECT "Column label_keramaian already exists"');
PREPARE stmt FROM @sql_label_k; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @col_exist_versi := (SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'recommendation_logs' AND COLUMN_NAME = 'versi_model');
SET @sql_versi := IF(@col_exist_versi = 0,
    'ALTER TABLE `recommendation_logs` ADD COLUMN `versi_model` VARCHAR(30) DEFAULT "2.0.0-planB" AFTER `label_keramaian`',
    'SELECT "Column versi_model already exists"');
PREPARE stmt FROM @sql_versi; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 3. Tabel Agregat Keramaian per Jam (agg_keramaian_jam)
CREATE TABLE IF NOT EXISTS `agg_keramaian_jam` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `store_id` INT(11) NOT NULL DEFAULT 0,
    `hari_minggu` TINYINT(4) NOT NULL,
    `jam` TINYINT(4) NOT NULL,
    `avg_transaksi` DECIMAL(8,2) NOT NULL DEFAULT 0.00,
    `total_transaksi` INT(11) NOT NULL DEFAULT 0,
    `total_qty` INT(11) NOT NULL DEFAULT 0,
    `label_keramaian` VARCHAR(20) NOT NULL,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_store_hari_jam` (`store_id`, `hari_minggu`, `jam`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- 4. Tabel Agregat Kategori per Segmen (agg_kategori_segmen)
CREATE TABLE IF NOT EXISTS `agg_kategori_segmen` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `segmen` VARCHAR(20) NOT NULL,
    `product_category` VARCHAR(50) NOT NULL,
    `total_penjualan` INT(11) NOT NULL DEFAULT 0,
    `proporsi` DECIMAL(6,4) NOT NULL DEFAULT 0.0000,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_segmen_kategori` (`segmen`, `product_category`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
