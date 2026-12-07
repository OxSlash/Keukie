<!doctype html>
<html lang="id">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Unduh Keukie</title>
<style>
*{box-sizing:border-box}
body{background:#0a0a0a;color:#fff;font-family:system-ui,-apple-system,"Segoe UI",sans-serif;margin:0;padding:32px 20px;display:flex;justify-content:center}
.wadah{width:100%;max-width:560px}
.kepala{text-align:center;margin-bottom:32px}
.logo{width:96px;height:96px;margin:0 auto 16px;border-radius:24px;background:#0a0a0a;border:1px solid #00b38855;display:flex;align-items:center;justify-content:center}
.logo svg{width:76px;height:76px}
h1{font-size:28px;margin:0 0 6px;color:#00ffcc}
.kepala p{color:#888;margin:0;font-size:15px}
.kartu{background:#111;border:1px solid #00b38844;border-radius:16px;padding:20px;margin-bottom:16px}
.kartu h2{font-size:17px;margin:0 0 4px;color:#fff}
.kartu .ket{color:#888;font-size:13px;margin:0 0 14px}
.tombol{display:block;background:#00ffcc;color:#000;text-align:center;text-decoration:none;font-weight:700;padding:14px;border-radius:10px;font-size:15px}
.tombol:hover{background:#00e5b8}
.tombol.mati{background:#222;color:#666;cursor:not-allowed}
.baris{display:flex;justify-content:space-between;font-size:13px;color:#888;margin-top:10px}
.catatan{background:#151515;border-left:3px solid #00b388;border-radius:8px;padding:12px 14px;font-size:13px;color:#aaa;line-height:1.6;margin-top:12px}
.catatan b{color:#ddd}
ol{margin:8px 0 0;padding-left:18px}
ol li{margin-bottom:6px}
.kaki{text-align:center;color:#555;font-size:12px;margin-top:28px}
</style>
</head>
<body>
<div class="wadah">

  <div class="kepala">
    <div class="logo">
      <svg viewBox="0 0 1024 1024" role="img" aria-label="Keukie">
        <circle cx="512" cy="512" r="322" fill="#00ffcc"/>
        <circle cx="512" cy="512" r="272" fill="none" stroke="#00b388" stroke-width="18"/>
        <g fill="none" stroke="#0a0a0a" stroke-width="92" stroke-linecap="round" stroke-linejoin="round">
          <path d="M436 376V648"/>
          <path d="M450 512L608 376"/>
          <path d="M450 512L608 648"/>
        </g>
      </svg>
    </div>
    <h1>Keukie</h1>
    <p>Catat pemasukan dan pengeluaran</p>
  </div>

  <div class="kartu">
    <h2>Android</h2>
    <p class="ket">Untuk HP dan tablet Android 7.0 ke atas</p>
    @if (is_file(public_path('unduhan/keukie.apk')))
      <a class="tombol" href="/unduhan/keukie.apk" download>Unduh keukie.apk</a>
      <div class="baris"><span>Ukuran {{ number_format(filesize(public_path('unduhan/keukie.apk')) / 1048576, 0, ',', '.') }} MB</span><span>Versi 1.0.0</span></div>
    @else
      <span class="tombol mati">Belum tersedia</span>
      <div class="baris"><span>Sedang disiapkan</span><span>Versi 1.0.0</span></div>
    @endif
    <div class="catatan">
      <b>Cara memasang:</b>
      <ol>
        <li>Buka file yang sudah diunduh</li>
        <li>Kalau muncul peringatan, pilih <b>Tetap pasang</b></li>
        <li>Izinkan pemasangan dari sumber ini</li>
      </ol>
    </div>
  </div>

  <div class="kartu">
    <h2>Windows</h2>
    <p class="ket">Untuk Windows 10 dan 11, 64-bit</p>
    @if (is_file(public_path('unduhan/keukie-setup.exe')))
      <a class="tombol" href="/unduhan/keukie-setup.exe" download>Unduh keukie-setup.exe</a>
      <div class="baris"><span>Ukuran {{ number_format(filesize(public_path('unduhan/keukie-setup.exe')) / 1048576, 0, ',', '.') }} MB</span><span>Versi 1.0.0</span></div>
    @else
      <span class="tombol mati">Belum tersedia</span>
      <div class="baris"><span>Sedang disiapkan</span><span>Versi 1.0.0</span></div>
    @endif
    <div class="catatan">
      <b>Kalau Windows memperingatkan:</b>
      <ol>
        <li>Klik <b>More info</b> lalu <b>Run anyway</b></li>
        <li>Peringatan muncul karena file belum ditandatangani secara komersial</li>
        <li>Setelah terpasang, aplikasi ada di Start Menu</li>
      </ol>
    </div>
  </div>

  <p class="kaki">Keukie 1.0.0 &middot; <a href="/privasi" style="color:#00b388;text-decoration:none">Kebijakan Privasi</a></p>

</div>
</body>
</html>
