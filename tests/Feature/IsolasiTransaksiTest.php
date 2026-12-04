<?php

namespace Tests\Feature;

use App\Models\Transaksi;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class IsolasiTransaksiTest extends TestCase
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

    private function token(User $user): string
    {
        return $user->createToken('uji')->plainTextToken;
    }

    private function transaksi(User $user, string $catatan): Transaksi
    {
        return $user->transaksi()->create([
            'jenis' => 'pemasukan',
            'nominal' => 1000,
            'metode' => 'tunai',
            'tanggal' => '2026-12-01',
            'catatan' => $catatan,
        ]);
    }

    public function test_index_hanya_mengembalikan_transaksi_milik_sendiri(): void
    {
        $a = $this->user('a@example.com');
        $b = $this->user('b@example.com');

        $this->transaksi($a, 'milik A');
        $this->transaksi($b, 'milik B');

        $response = $this->withHeader('Authorization', 'Bearer ' . $this->token($a))
            ->getJson('/api/transaksi');

        $response->assertStatus(200);
        $response->assertJsonCount(1);
        $response->assertJsonPath('0.catatan', 'milik A');
    }

    public function test_show_transaksi_milik_user_lain_dijawab_404(): void
    {
        $a = $this->user('a@example.com');
        $b = $this->user('b@example.com');

        $milikB = $this->transaksi($b, 'milik B');

        $response = $this->withHeader('Authorization', 'Bearer ' . $this->token($a))
            ->getJson('/api/transaksi/' . $milikB->id);

        $response->assertStatus(404);
    }

    public function test_update_transaksi_milik_user_lain_dijawab_404_dan_tidak_mengubah_data(): void
    {
        $a = $this->user('a@example.com');
        $b = $this->user('b@example.com');

        $milikB = $this->transaksi($b, 'milik B');

        $response = $this->withHeader('Authorization', 'Bearer ' . $this->token($a))
            ->putJson('/api/transaksi/' . $milikB->id, [
                'nominal' => 999999,
                'catatan' => 'diubah A',
            ]);

        $response->assertStatus(404);
        $this->assertDatabaseHas('transaksi', [
            'id' => $milikB->id,
            'catatan' => 'milik B',
        ]);
    }

    public function test_destroy_transaksi_milik_user_lain_dijawab_404_dan_data_tetap_ada(): void
    {
        $a = $this->user('a@example.com');
        $b = $this->user('b@example.com');

        $milikB = $this->transaksi($b, 'milik B');

        $response = $this->withHeader('Authorization', 'Bearer ' . $this->token($a))
            ->deleteJson('/api/transaksi/' . $milikB->id);

        $response->assertStatus(404);
        $this->assertDatabaseHas('transaksi', ['id' => $milikB->id]);
    }

    public function test_dashboard_tidak_menghitung_transaksi_user_lain(): void
    {
        $a = $this->user('a@example.com');
        $b = $this->user('b@example.com');

        $this->transaksi($a, 'milik A');
        $this->transaksi($b, 'milik B');
        $this->transaksi($b, 'milik B lagi');

        $response = $this->withHeader('Authorization', 'Bearer ' . $this->token($a))
            ->getJson('/api/dashboard');

        $response->assertStatus(200);
        $response->assertJsonPath('totalPemasukan', 1000);
    }

    public function test_tanpa_token_dijawab_401(): void
    {
        $response = $this->getJson('/api/transaksi');

        $response->assertStatus(401);
    }
}
