<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\URL;
use Tests\TestCase;

class HalamanVerifikasiTest extends TestCase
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

    private function linkKedaluwarsa(User $user): string
    {
        return URL::temporarySignedRoute(
            'verification.verify',
            now()->subHour(),
            ['id' => $user->id, 'hash' => sha1($user->getEmailForVerification())],
        );
    }

    private function linkSah(User $user): string
    {
        return URL::temporarySignedRoute(
            'verification.verify',
            now()->addHour(),
            ['id' => $user->id, 'hash' => sha1($user->getEmailForVerification())],
        );
    }

    public function test_link_kedaluwarsa_menampilkan_halaman_bukan_json(): void
    {
        $user = $this->user('a@example.com');

        $response = $this->get($this->linkKedaluwarsa($user), ['Accept' => 'text/html']);

        $response->assertStatus(403);
        $response->assertHeader('Content-Type', 'text/html; charset=UTF-8');
        $response->assertSee('Link sudah kedaluwarsa', false);
        $response->assertDontSee('Invalid signature', false);
    }

    public function test_link_kedaluwarsa_tetap_json_bila_diminta_json(): void
    {
        $user = $this->user('a@example.com');

        $response = $this->getJson($this->linkKedaluwarsa($user));

        $response->assertStatus(403);
        $response->assertHeader('Content-Type', 'application/json');
    }

    public function test_link_sah_menampilkan_halaman_berhasil(): void
    {
        $user = $this->user('a@example.com');

        $response = $this->get($this->linkSah($user), ['Accept' => 'text/html']);

        $response->assertStatus(200);
        $response->assertSee('Email berhasil diverifikasi', false);
    }

    public function test_alamat_tidak_dikenal_menampilkan_halaman_bukan_json(): void
    {
        $response = $this->get('/alamat-yang-tidak-ada', ['Accept' => 'text/html']);

        $response->assertStatus(404);
        $response->assertHeader('Content-Type', 'text/html; charset=UTF-8');
        $response->assertSee('Link tidak ditemukan', false);
    }

    public function test_api_404_tetap_json_walau_tanpa_header_accept(): void
    {
        $response = $this->get('/api/transaksi/999999');

        $response->assertStatus(401);
        $response->assertHeader('Content-Type', 'application/json');
    }

    public function test_api_404_tetap_json_tanpa_header_accept(): void
    {
        $response = $this->get('/api/alamat-yang-tidak-ada');

        $response->assertStatus(404);
        $response->assertHeader('Content-Type', 'application/json');
    }

    public function test_api_404_dengan_accept_json_tetap_json(): void
    {
        $response = $this->getJson('/api/alamat-yang-tidak-ada');

        $response->assertStatus(404);
        $response->assertHeader('Content-Type', 'application/json');
    }
}
