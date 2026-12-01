<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Auth\Notifications\VerifyEmail;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Notification;
use Tests\TestCase;

class ResendVerifikasiPublikTest extends TestCase
{
    use RefreshDatabase;

    private function userBelumVerifikasi(): User
    {
        return User::create([
            'name' => 'Pengguna Uji',
            'email' => 'belum@example.com',
            'password' => Hash::make('password-123'),
            'password_diatur' => true,
            'email_verified_at' => null,
        ]);
    }

    public function test_email_terdaftar_belum_verifikasi_mengirim_ulang_tanpa_token(): void
    {
        Notification::fake();
        $user = $this->userBelumVerifikasi();

        $response = $this->postJson('/api/email/resend-publik', [
            'email' => 'belum@example.com',
        ]);

        $response->assertStatus(200);
        Notification::assertSentTo($user, VerifyEmail::class);
    }

    public function test_email_tidak_terdaftar_tetap_200_tanpa_membocorkan_status(): void
    {
        Notification::fake();

        $response = $this->postJson('/api/email/resend-publik', [
            'email' => 'tidak-ada@example.com',
        ]);

        $response->assertStatus(200);
        Notification::assertNothingSent();
    }

    public function test_balasan_email_terdaftar_dan_tidak_terdaftar_sama(): void
    {
        Notification::fake();
        $this->userBelumVerifikasi();

        $terdaftar = $this->postJson('/api/email/resend-publik', [
            'email' => 'belum@example.com',
        ])->json('message');

        $tidakTerdaftar = $this->postJson('/api/email/resend-publik', [
            'email' => 'tidak-ada@example.com',
        ])->json('message');

        $this->assertSame($terdaftar, $tidakTerdaftar);
    }

    public function test_email_sudah_verifikasi_tidak_mengirim_ulang(): void
    {
        Notification::fake();
        $user = User::create([
            'name' => 'Sudah Verifikasi',
            'email' => 'sudah@example.com',
            'password' => Hash::make('password-123'),
            'password_diatur' => true,
        ]);
        $user->forceFill(['email_verified_at' => now()])->save();

        $response = $this->postJson('/api/email/resend-publik', [
            'email' => 'sudah@example.com',
        ]);

        $response->assertStatus(200);
        Notification::assertNotSentTo($user, VerifyEmail::class);
    }

    public function test_email_tidak_valid_ditolak_422(): void
    {
        $response = $this->postJson('/api/email/resend-publik', [
            'email' => 'bukan-email',
        ]);

        $response->assertStatus(422);
    }

    public function test_limiter_membatasi_permintaan_berulang(): void
    {
        Notification::fake();
        $this->userBelumVerifikasi();

        for ($i = 0; $i < 3; $i++) {
            $this->postJson('/api/email/resend-publik', [
                'email' => 'belum@example.com',
            ])->assertStatus(200);
        }

        $this->postJson('/api/email/resend-publik', [
            'email' => 'belum@example.com',
        ])->assertStatus(429);
    }
}
