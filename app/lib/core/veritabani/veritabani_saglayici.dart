import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'veritabani.dart';

/// Veritabanı dosyasının yolu; main() bilgisayardaki dosyayı verir.
/// Boşsa (testlerde) veritabanı bellekte açılır.
final veritabaniYoluProvider = Provider<String?>((ref) => null);

/// Açık veritabanı. Yedekten geri yüklenince geçersiz kılınır ve dosyadan yeniden açılır;
/// ona bağlı her şey (palet, profil) kendiliğinden yenilenir.
final veritabaniProvider = Provider<Veritabani>((ref) {
  final yol = ref.watch(veritabaniYoluProvider);
  final db = yol == null ? Veritabani.bellekte() : Veritabani.dosyadan(File(yol));
  ref.onDispose(() => db.close().catchError((_) {}));
  return db;
});
