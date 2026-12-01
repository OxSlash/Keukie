<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class UpdatePasswordTest extends TestCase
{
    use RefreshDatabase;

    private function userDenganPassword(string $password): User
    {
        return User::create([
            'name' => 'Pengguna Uji',
            'email' => 'uji@example.com',
            'password' => Hash::make($password),
            'password_diatur' => true,
            'email_verified_at' => now(),
        ]);
    }

    private function kirimGantiPassword(User $user, string $passwordLama): \Illuminate\Testing\TestResponse
    {
        $token = $user->createToken('uji')->plainTextToken;

        return $this->withHeader('Authorization', "Bearer $token")
            ->putJson('/api/profil/password', [
                'current_password' => $passwordLama,
                'password' => 'password-baru-123',
                'password_confirmation' => 'password-baru-123',
            ]);
    }

    public function test_password_lama_salah_dijawab_422_bukan_401(): void
    {
        $user = $this->userDenganPassword('password-benar');

        $response = $this->kirimGantiPassword($user, 'password-salah');

        $response->assertStatus(422);
        $response->assertJson(['message' => 'Password lama salah']);
    }

    public function test_password_lama_benar_mengubah_password(): void
    {
        $user = $this->userDenganPassword('password-benar');

        $response = $this->kirimGantiPassword($user, 'password-benar');

        $response->assertStatus(200);
    }
}
