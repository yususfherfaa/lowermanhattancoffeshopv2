<?php

use CodeIgniter\Test\CIUnitTestCase;

/** @internal */
final class QrisDemoViewTest extends CIUnitTestCase
{
    protected function setUp(): void
    {
        parent::setUp();

        // Helper setting() membaca tabel settings. Pada grup database 'tests'
        // (SQLite in-memory, prefix db_) tabel itu belum ada, jadi dibuat kosong
        // agar tes tampilan tidak bergantung pada database aplikasi.
        db_connect()->query('CREATE TABLE IF NOT EXISTS db_settings (nama TEXT, value TEXT)');
    }

    public function testDemoModeRendersTheDemoImageAndWarning(): void
    {
        $html = view('customer/payment_qris', [
            'nama_toko' => 'Lower Manhattan Coffee Shop',
            'alamat_lengkap' => '',
            'nmid' => null,
            'qris' => 'uploads/qris-demo-lowermanhattan.png',
            'qris_mode' => 'demo',
            'is_demo' => true,
            'order' => [
                'id_order' => 'TEST000001',
                'id_meja' => 'MEJA001',
                'total' => 10000,
            ],
            'order_token' => '',
        ]);

        $this->assertStringContainsString('uploads/qris-demo-lowermanhattan.png', $html);
        $this->assertStringContainsString('MODE DEMO - bukan pembayaran sungguhan', $html);
        $this->assertStringNotContainsString('Scan kode QR di atas dan bayarkan', $html);
    }
}