import 'package:flutter/material.dart';

class SpandukVerifikasi extends StatelessWidget {
  const SpandukVerifikasi({
    super.key,
    required this.email,
    this.sedangMengirim = false,
    this.onKirimUlang,
  });

  final String? email;
  final bool sedangMengirim;
  final Future<void> Function()? onKirimUlang;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x66FFC107)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: Color(0xFFFFC107),
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Email belum diverifikasi',
                  style: TextStyle(
                    color: Color(0xFFFFC107),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email == null
                      ? 'Cek kotak masuk dan folder spam Anda.'
                      : 'Cek kotak masuk dan folder spam $email.',
                  style: const TextStyle(
                    color: Color(0xFFAAAAAA),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: sedangMengirim ? null : onKirimUlang,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: sedangMengirim
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF00FFCC),
                          ),
                        )
                      : const Text(
                          'Kirim ulang email verifikasi',
                          style: TextStyle(
                            color: Color(0xFF00FFCC),
                            fontSize: 12,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
