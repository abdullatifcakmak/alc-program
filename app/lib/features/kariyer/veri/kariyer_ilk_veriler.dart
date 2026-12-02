import 'package:drift/drift.dart';

import '../../../core/veritabani/veritabani.dart';

/// Veritabanı ilk kurulduğunda boş bir profil satırı açılır; bilgiler Profil ekranından girilir.
/// Kişisel bilgi koda yazılmaz (depo herkese açık).
Future<void> kariyerIlkVerileriniYaz(Veritabani db) async {
  await db.into(db.kariyerProfili).insert(
    const KariyerProfiliCompanion(
      calismaSekilleri: Value(['yerinde', 'hibrit', 'uzaktan']),
      sehirDegistirmeyeAcik: Value(true),
    ),
  );
}
