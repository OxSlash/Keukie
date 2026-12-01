# Keukie

Aplikasi pencatatan keuangan pribadi. Backend Laravel, aplikasi Flutter di folder `keukie_app/`.

## Menjalankan backend

```
composer install
cp .env.example .env
php artisan key:generate
php artisan migrate
php artisan serve
```

Buka `.env` lalu isi bagian yang dibutuhkan:

- `DB_*` untuk koneksi database
- `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, `GOOGLE_REDIRECT_URI` untuk login Google
- `MAIL_*` untuk pengiriman email verifikasi

Rute API ada di `routes/api.php`, dengan prefix `/api`.

## Menjalankan aplikasi

Lihat `keukie_app/README.md`.

## Uji

```
php artisan test
```

```
cd keukie_app
flutter test
```
