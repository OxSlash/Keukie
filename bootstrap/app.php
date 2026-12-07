<?php

use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Request;
use Symfony\Component\HttpKernel\Exception\HttpExceptionInterface;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__ . '/../routes/web.php',
        api: __DIR__ . '/../routes/api.php',
        commands: __DIR__ . '/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        $middleware->trustProxies(at: env('TRUSTED_PROXIES') ?: null);
        $middleware->redirectGuestsTo(fn () => null);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        $exceptions->shouldRenderJsonWhen(fn ($request) => true);

        $exceptions->render(function (HttpExceptionInterface $e, Request $request) {
            if ($request->expectsJson()) {
                return null;
            }

            if (!$request->is('api/email/verify/*') && $request->is('api/*')) {
                return null;
            }

            if (!in_array($e->getStatusCode(), [400, 403, 404], true)) {
                return null;
            }

            $halaman = match ($e->getStatusCode()) {
                400 => [
                    false,
                    'Link tidak valid',
                    'Link verifikasi ini tidak bisa dipakai. Minta link baru dari aplikasi.',
                ],
                403 => [
                    false,
                    'Link sudah kedaluwarsa',
                    'Link verifikasi ini sudah lewat masa berlakunya. Minta link baru dari aplikasi Keukie.',
                ],
                default => [
                    false,
                    'Link tidak ditemukan',
                    'Alamat ini tidak dikenali. Pastikan Anda membuka link dari email yang benar.',
                ],
            };

            return response()->view('verifikasi', [
                'berhasil' => $halaman[0],
                'judul' => $halaman[1],
                'pesan' => $halaman[2],
                'petunjuk' => 'Halaman ini boleh ditutup.',
            ], $e->getStatusCode(), ['Content-Type' => 'text/html; charset=UTF-8']);
        });
    })->create();