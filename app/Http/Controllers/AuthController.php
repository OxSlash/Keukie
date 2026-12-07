<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Log;
use Illuminate\Auth\Events\Verified;
use Illuminate\Foundation\Auth\EmailVerificationRequest;

class AuthController extends Controller
{
    public function register(Request $request)
    {
        $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|string|email|unique:users',
            'password' => 'required|string|min:8|confirmed',
        ]);

        $user = User::create([
            'name' => $request->name,
            'email' => $request->email,
            'password' => Hash::make($request->password),
        ]);

        $this->kirimVerifikasi($user);

        return response()->json([
            'message' => 'Register berhasil, silahkan verifikasi email anda',
        ], 201);
    }

    public function login(Request $request)
    {
        $request->validate([
            'email' => 'required|string|email',
            'password' => 'required|string',
        ]);

        if (!Auth::attempt($request->only('email', 'password'))) {
            return response()->json([
                'message' => 'Email atau Password salah',
            ], 401);
        }

        $user = User::findOrFail(Auth::id());

        if (!$user->hasVerifiedEmail()) {
            return response()->json([
                'message' => 'Email belum diverifikasi',
            ], 403);
        }

        $token = $user->createToken('keukie')->plainTextToken;

        return response()->json([
            'message' => 'Login Berhasil',
            'token' => $token,
        ], 200);
    }

    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'message' => 'Logout berhasil',
        ], 200);
    }

    public function verifyEmail(Request $request, int $id, string $hash)
    {
        $user = User::find($id);

        if (!$user) {
            return $this->balasanVerifikasi(
                $request,
                false,
                'Email tidak ditemukan',
                'Akun dengan alamat ini tidak ada. Pastikan Anda membuka link dari email yang benar.',
                404,
            );
        }

        if (!hash_equals((string) $hash, sha1($user->getEmailForVerification()))) {
            return $this->balasanVerifikasi(
                $request,
                false,
                'Link tidak valid',
                'Link verifikasi ini tidak cocok dengan akun Anda. Minta link baru dari aplikasi.',
                400,
            );
        }

        if ($user->hasVerifiedEmail()) {
            return $this->balasanVerifikasi(
                $request,
                true,
                'Email sudah diverifikasi',
                'Akun Anda sudah aktif sebelumnya. Silakan kembali ke aplikasi dan masuk.',
                200,
            );
        }

        $user->markEmailAsVerified();
        event(new Verified($user));

        return $this->balasanVerifikasi(
            $request,
            true,
            'Email berhasil diverifikasi',
            'Akun Anda sudah aktif. Silakan kembali ke aplikasi Keukie dan masuk.',
            200,
        );
    }

    private function balasanVerifikasi(
        Request $request,
        bool $berhasil,
        string $judul,
        string $pesan,
        int $status,
    ) {
        if ($request->expectsJson()) {
            return response()->json(['message' => $judul], $status);
        }

        return response()->view('verifikasi', [
            'berhasil' => $berhasil,
            'judul' => $judul,
            'pesan' => $pesan,
            'petunjuk' => 'Halaman ini boleh ditutup.',
        ], $status);
    }

    public function resendVerification(Request $request)
    {
        if ($request->user()->hasVerifiedEmail()) {
            return response()->json([
                'message' => 'Email sudah diverifikasi',
            ], 200);
        }

        if (!$this->kirimVerifikasi($request->user())) {
            return response()->json([
                'message' => 'Email verifikasi gagal dikirim, silakan coba lagi nanti',
            ], 503);
        }

        return response()->json([
            'message' => 'Link verifikasi telah dikirim ulang',
        ], 200);
    }

    public function resendVerificationPublik(Request $request)
    {
        $request->validate([
            'email' => 'required|string|email',
        ]);

        $pesan = 'Jika email terdaftar dan belum diverifikasi, link verifikasi telah dikirim.';

        $user = User::where('email', $request->email)->first();

        if ($user && !$user->hasVerifiedEmail()) {
            $this->kirimVerifikasi($user);
        }

        return response()->json(['message' => $pesan], 200);
    }

    private function kirimVerifikasi(User $user): bool
    {
        try {
            $user->sendEmailVerificationNotification();

            return true;
        } catch (\Throwable $e) {
            Log::error('Gagal mengirim email verifikasi', [
                'user_id' => $user->id,
                'error' => $e->getMessage(),
            ]);

            return false;
        }
    }
}