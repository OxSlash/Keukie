<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Notification;
use Tests\TestCase;

class KirimUlangVerifikasiTest extends TestCase
{
    use RefreshDatabase;

    private function user(string $email): User
    {
        return User::create([
            'name' => 'Pengguna Uji',
            'email' => $email,
            'password' => Hash::make('password-uji-123'),
            'password_diatur' => true,
        ]);
    }

    public function test_kirim_ulang_berhasil_dijawab_200(): void
    {
        $user = $this->user('a@example.com');

        $this->withHeader('Authorization', 'Bearer ' . $user->createToken('uji')->plainTextToken)
            ->postJson('/api/email/resend')
            ->assertStatus(200)
            ->assertJsonPath('message', 'Link verifikasi telah dikirim ulang');
    }

    public function test_kirim_ulang_gagal_dijawab_503_bukan_200(): void
    {
        $user = $this->user('a@example.com');

        Notification::shouldReceive('send')->andThrow(new \RuntimeException('SMTP mati'));

        $this->withHeader('Authorization', 'Bearer ' . $user->createToken('uji')->plainTextToken)
            ->postJson('/api/email/resend')
            ->assertStatus(503)
            ->assertJsonPath('message', 'Email verifikasi gagal dikirim, silakan coba lagi nanti');
    }

    public function test_email_sudah_verifikasi_tidak_mengirim_ulang(): void
    {
        $user = $this->user('a@example.com');
        $user->forceFill(['email_verified_at' => now()])->save();

        $this->withHeader('Authorization', 'Bearer ' . $user->createToken('uji')->plainTextToken)
            ->postJson('/api/email/resend')
            ->assertStatus(200)
            ->assertJsonPath('message', 'Email sudah diverifikasi');
    }
}
