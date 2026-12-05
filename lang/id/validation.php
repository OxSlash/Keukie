<?php

return [
    'required' => 'Kolom :attribute wajib diisi.',
    'string' => 'Kolom :attribute harus berupa teks.',
    'email' => 'Kolom :attribute harus berupa alamat email yang valid.',
    'unique' => ':attribute sudah digunakan.',
    'confirmed' => 'Konfirmasi :attribute tidak cocok.',
    'min' => [
        'string' => 'Kolom :attribute minimal :min karakter.',
        'numeric' => 'Kolom :attribute minimal :min.',
    ],
    'max' => [
        'string' => 'Kolom :attribute maksimal :max karakter.',
        'numeric' => 'Kolom :attribute maksimal :max.',
    ],
    'numeric' => 'Kolom :attribute harus berupa angka.',
    'in' => 'Kolom :attribute harus salah satu dari: :values.',
    'date' => 'Kolom :attribute harus berupa tanggal yang valid.',
    'sometimes' => 'Kolom :attribute tidak valid.',
    'attributes' => [
        'name' => 'nama',
        'email' => 'email',
        'password' => 'kata sandi',
        'password_confirmation' => 'konfirmasi kata sandi',
        'current_password' => 'kata sandi saat ini',
        'jenis' => 'jenis',
        'nominal' => 'nominal',
        'metode' => 'metode',
        'tanggal' => 'tanggal',
        'catatan' => 'catatan',
        'code' => 'kode',
        'verifier' => 'verifier',
    ],
];
