# Keukie

Aplikasi pencatatan keuangan pribadi. Flutter untuk Android dan Windows, dengan backend Laravel di repo yang sama.

## Menjalankan

Backend harus berjalan lebih dulu. Dari root repo:

```
composer install
cp .env.example .env
php artisan key:generate
php artisan migrate
php artisan serve
```

Lalu jalankan aplikasi. Alamat server dibaca dari `PUBLIC_URL`; tanpa itu, aplikasi memakai `http://10.0.2.2:8000` di Android dan `http://127.0.0.1:8000` di Windows.

```
flutter run -d windows --dart-define=PUBLIC_URL=http://127.0.0.1:8000
```

```
flutter run -d android --dart-define=PUBLIC_URL=http://10.0.2.2:8000
```

## Build

```
flutter build windows --release --dart-define=PUBLIC_URL=https://alamat-server
```

```
flutter build appbundle --release --dart-define=PUBLIC_URL=https://alamat-server
```

`PUBLIC_URL` wajib HTTPS untuk build rilis Android.

## Uji

```
flutter test
```
