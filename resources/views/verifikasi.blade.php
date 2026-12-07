<!doctype html>
<html lang="id">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{{ $judul }} - Keukie</title>
<style>
*{box-sizing:border-box}
body{background:#0a0a0a;color:#fff;font-family:system-ui,-apple-system,"Segoe UI",sans-serif;margin:0;min-height:100vh;display:flex;align-items:center;justify-content:center;padding:32px 20px}
.wadah{width:100%;max-width:420px;text-align:center}
.ikon{width:88px;height:88px;margin:0 auto 24px;border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:44px;line-height:1;background:{{ $berhasil ? '#00ffcc22' : '#ff525222' }};border:2px solid {{ $berhasil ? '#00ffcc' : '#ff5252' }};color:{{ $berhasil ? '#00ffcc' : '#ff5252' }}}
h1{font-size:22px;margin:0 0 10px;color:{{ $berhasil ? '#00ffcc' : '#ff5252' }}}
p{color:#999;font-size:15px;line-height:1.6;margin:0}
.petunjuk{margin-top:28px;padding-top:20px;border-top:1px solid #1e1e1e;color:#666;font-size:13px;line-height:1.6}
</style>
</head>
<body>
<div class="wadah">
  <div class="ikon">{{ $berhasil ? '✓' : '!' }}</div>
  <h1>{{ $judul }}</h1>
  <p>{{ $pesan }}</p>
  <p class="petunjuk">{{ $petunjuk }}</p>
</div>
</body>
</html>
