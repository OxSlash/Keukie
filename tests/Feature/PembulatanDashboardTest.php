<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class PembulatanDashboardTest extends TestCase
{
    use RefreshDatabase;

    private function user(string $email): User
    {
        return User::create([
            'name' => 'Pengguna Uji',
            'email' => $email,
            'password' => Hash::make('password-uji-123'),
            'password_diatur' => true,
            'email_verified_at' => now(),
        ]);
    }

    private function transaksi(User $user, string $jenis, string $metode, string $nominal): void
    {
        $user->transaksi()->create([
            'jenis' => $jenis,
            'metode' => $metode,
            'nominal' => $nominal,
            'tanggal' => '2026-12-01',
            'catatan' => 'uji pembulatan',
        ]);
    }

    private function dashboard(User $user): array
    {
        return $this->withHeader('Authorization', 'Bearer ' . $user->createToken('uji')->plainTextToken)
            ->getJson('/api/dashboard')
            ->assertStatus(200)
            ->json();
    }

    private function nilai(array $dashboard): array
    {
        return [
            'totalSaldo' => $dashboard['totalSaldo'],
            'saldoTunai' => $dashboard['saldoTunai'],
            'saldoDigital' => $dashboard['saldoDigital'],
            'totalPemasukan' => $dashboard['totalPemasukan'],
            'totalPengeluaran' => $dashboard['totalPengeluaran'],
        ];
    }

    public function test_saldo_tunai_tidak_mengandung_sisa_floating_point(): void
    {
        $a = $this->user('a@example.com');

        $this->transaksi($a, 'pemasukan', 'tunai', '1000.10');
        $this->transaksi($a, 'pengeluaran', 'tunai', '200.20');

        $this->assertSame(799.9, $this->dashboard($a)['saldoTunai']);
    }

    public function test_saldo_digital_tidak_mengandung_sisa_floating_point(): void
    {
        $a = $this->user('a@example.com');

        $this->transaksi($a, 'pemasukan', 'digital', '1234.56');
        $this->transaksi($a, 'pengeluaran', 'digital', '434.66');

        $this->assertSame(799.9, $this->dashboard($a)['saldoDigital']);
    }

    public function test_total_saldo_tidak_mengandung_sisa_floating_point(): void
    {
        $a = $this->user('a@example.com');

        $this->transaksi($a, 'pemasukan', 'tunai', '100.10');
        $this->transaksi($a, 'pengeluaran', 'tunai', '0.20');

        $this->assertSame(99.9, $this->dashboard($a)['totalSaldo']);
    }

    public function test_total_pemasukan_tidak_mengandung_sisa_floating_point(): void
    {
        $a = $this->user('a@example.com');

        $this->transaksi($a, 'pemasukan', 'tunai', '300.30');
        $this->transaksi($a, 'pemasukan', 'digital', '100.10');

        $this->assertSame(400.4, $this->dashboard($a)['totalPemasukan']);
    }

    public function test_total_pengeluaran_tidak_mengandung_sisa_floating_point(): void
    {
        $a = $this->user('a@example.com');

        $this->transaksi($a, 'pengeluaran', 'tunai', '1.10');
        $this->transaksi($a, 'pengeluaran', 'digital', '0.20');

        $this->assertSame(1.3, $this->dashboard($a)['totalPengeluaran']);
    }

    public function test_semua_nilai_dashboard_bertipe_angka(): void
    {
        $a = $this->user('a@example.com');

        $this->transaksi($a, 'pemasukan', 'tunai', '1000.10');
        $this->transaksi($a, 'pengeluaran', 'digital', '200.20');

        foreach ($this->nilai($this->dashboard($a)) as $kunci => $nilai) {
            $this->assertIsFloat($nilai, "Nilai {$kunci} bukan angka.");
        }
    }

    public function test_nominal_riwayat_terbaru_bertipe_angka(): void
    {
        $a = $this->user('a@example.com');

        $this->transaksi($a, 'pemasukan', 'tunai', '1000.10');

        $riwayat = $this->dashboard($a)['riwayatTerbaru'];

        $this->assertIsFloat($riwayat[0]['nominal']);
        $this->assertSame(1000.1, $riwayat[0]['nominal']);
    }

    public function test_json_dashboard_tidak_memuat_angka_panjang_tak_lazim(): void
    {
        $a = $this->user('a@example.com');

        $this->transaksi($a, 'pemasukan', 'tunai', '1000.10');
        $this->transaksi($a, 'pengeluaran', 'tunai', '200.20');
        $this->transaksi($a, 'pemasukan', 'digital', '1234.56');
        $this->transaksi($a, 'pengeluaran', 'digital', '434.66');

        $mentah = $this->withHeader('Authorization', 'Bearer ' . $a->createToken('uji')->plainTextToken)
            ->getJson('/api/dashboard')
            ->assertStatus(200)
            ->getContent();

        $this->assertDoesNotMatchRegularExpression('/\d+\.\d{5,}[,}]/', $mentah);
    }
}
