<?php

namespace Tests\Feature;

use Tests\TestCase;

class TamuTanpaTokenTest extends TestCase
{
    public function test_tamu_tanpa_header_accept_mendapat_401_bukan_500(): void
    {
        $response = $this->get('/api/user');

        $response->assertStatus(401);
    }

    public function test_tamu_dengan_header_accept_json_mendapat_401(): void
    {
        $response = $this->getJson('/api/user');

        $response->assertStatus(401);
    }

    public function test_respons_401_berupa_json(): void
    {
        $response = $this->get('/api/user');

        $response->assertHeader('Content-Type', 'application/json');
        $response->assertJson(['message' => 'Unauthenticated.']);
    }

    public function test_tamu_tanpa_token_ditolak_di_semua_route_terlindungi(): void
    {
        $this->get('/api/dashboard')->assertStatus(401);
        $this->get('/api/transaksi')->assertStatus(401);
        $this->get('/api/user')->assertStatus(401);
        $this->put('/api/profil')->assertStatus(401);
        $this->post('/api/transaksi')->assertStatus(401);
    }
}
