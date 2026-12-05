<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\App;
use Tests\TestCase;

class PesanValidasiIndonesiaTest extends TestCase
{
    use RefreshDatabase;

    public function test_locale_aplikasi_adalah_indonesia(): void
    {
        $this->assertSame('id', App::getLocale());
    }

    public function test_pesan_wajib_isi_berbahasa_indonesia(): void
    {
        $response = $this->postJson('/api/login', [
            'email' => '',
            'password' => '',
        ]);

        $response->assertStatus(422);
        $response->assertJsonPath('errors.email.0', 'Kolom email wajib diisi.');
        $response->assertJsonPath('errors.password.0', 'Kolom kata sandi wajib diisi.');
    }

    public function test_pesan_email_tidak_valid_berbahasa_indonesia(): void
    {
        $response = $this->postJson('/api/register', [
            'name' => 'Pengguna',
            'email' => 'bukan-email',
            'password' => 'rahasia-uji-123',
            'password_confirmation' => 'rahasia-uji-123',
        ]);

        $response->assertStatus(422);
        $response->assertJsonPath('errors.email.0', 'Kolom email harus berupa alamat email yang valid.');
    }

    public function test_pesan_minimal_karakter_berbahasa_indonesia(): void
    {
        $response = $this->postJson('/api/register', [
            'name' => 'Pengguna',
            'email' => 'pengguna@keukie.test',
            'password' => '123',
            'password_confirmation' => '123',
        ]);

        $response->assertStatus(422);
        $response->assertJsonPath('errors.password.0', 'Kolom kata sandi minimal 8 karakter.');
    }

    public function test_ringkasan_banyak_kesalahan_berbahasa_indonesia(): void
    {
        $response = $this->postJson('/api/login', [
            'email' => '',
            'password' => '',
        ]);

        $pesan = $response->json('message');

        $this->assertStringContainsString('dan 1 kesalahan lainnya', $pesan);
        $this->assertStringNotContainsString('more error', $pesan);
    }
}
