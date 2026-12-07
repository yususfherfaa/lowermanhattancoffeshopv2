-- ====================================================================
-- 99_rollback_planB.sql
-- Pembatalan Seluruh Perubahan Struktur dan Data Plan B
-- ====================================================================

DROP TABLE IF EXISTS `agg_kategori_segmen`;
DROP TABLE IF EXISTS `agg_keramaian_jam`;

DELETE FROM `products` WHERE `id_produk` LIKE 'PRDM%';

ALTER TABLE `products`
    DROP COLUMN IF EXISTS `kategori_dataset`,
    DROP COLUMN IF EXISTS `tipe_dataset`,
    DROP COLUMN IF EXISTS `ukuran`,
    DROP COLUMN IF EXISTS `kode_produk_dataset`,
    DROP COLUMN IF EXISTS `harga_dolar_ref`;

ALTER TABLE `recommendation_logs`
    DROP COLUMN IF EXISTS `sumber_model`,
    DROP COLUMN IF EXISTS `label_keramaian`,
    DROP COLUMN IF EXISTS `versi_model`;
