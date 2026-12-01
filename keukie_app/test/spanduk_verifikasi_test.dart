import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:keukie_app/widgets/spanduk_verifikasi.dart';

void main() {
  testWidgets('spanduk menampilkan judul dan alamat email', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SpandukVerifikasi(email: 'uji@example.com'),
        ),
      ),
    );

    expect(find.text('Email belum diverifikasi'), findsOneWidget);
    expect(find.textContaining('uji@example.com'), findsOneWidget);
  });

  testWidgets('spanduk tanpa email memakai petunjuk umum', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SpandukVerifikasi(email: null)),
      ),
    );

    expect(find.text('Cek kotak masuk dan folder spam Anda.'), findsOneWidget);
  });

  testWidgets('tombol kirim ulang memanggil aksi', (tester) async {
    var dipanggil = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SpandukVerifikasi(
            email: 'uji@example.com',
            onKirimUlang: () async {
              dipanggil++;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Kirim ulang email verifikasi'));
    await tester.pump();

    expect(dipanggil, 1);
  });

  testWidgets('tombol tidak bisa ditekan saat sedang mengirim', (tester) async {
    var dipanggil = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SpandukVerifikasi(
            email: 'uji@example.com',
            sedangMengirim: true,
            onKirimUlang: () async {
              dipanggil++;
            },
          ),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Kirim ulang email verifikasi'), findsNothing);
    expect(dipanggil, 0);
  });
}
