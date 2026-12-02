import 'package:alc_program/core/saat.dart';
import 'package:alc_program/core/veritabani/veritabani.dart';
import 'package:alc_program/core/veritabani/veritabani_saglayici.dart';
import 'package:alc_program/core/yonlendirme/router.dart';
import 'package:alc_program/main.dart';
import 'package:alc_program/shared/masaustu.dart';
import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

/// Bellekte, akışları hemen kapanan veritabanı (widget testlerinde bekleyen zamanlayıcı kalmasın).
Veritabani testVeritabani() =>
    Veritabani(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));

/// Testlerdeki uydurma profil (gerçek kişi değil). Program ilk açılışta boş profille başlar.
Future<void> ornekProfiliYaz(Veritabani db) async {
  await db.into(db.kariyerProfili).insertOnConflictUpdate(
    const KariyerProfiliCompanion(
      id: Value(1),
      adSoyad: Value('Deniz Yılmaz'),
      unvan: Value('Full Stack Developer'),
      eposta: Value('deniz@ornek.com'),
      github: Value('https://github.com/ornek'),
      hedefRoller: Value(['Full Stack Developer', 'Backend Developer']),
      calismaSekilleri: Value(['yerinde', 'hibrit', 'uzaktan']),
      ozetTr: Value('Örnek tanıtım.'),
      ozetEn: Value('Sample summary.'),
      cvTr: Value(r'C:\cv\deniz-tr.pdf'),
      cvEn: Value(r'C:\cv\deniz-en.pdf'),
    ),
  );
  const beceriler = <(String, int, List<String>)>[
    ('Flutter', 3, []),
    ('NestJS', 3, ['Nest.js']),
    ('Laravel', 3, []),
    ('PostgreSQL', 3, ['Postgres']),
    ('Java', 1, []),
  ];
  for (final (i, (ad, seviye, es)) in beceriler.indexed) {
    await db.into(db.kariyerBecerileri).insert(
      KariyerBecerileriCompanion.insert(ad: ad, seviye: Value(seviye), esAnlamlilar: Value(es), sira: Value(i)),
    );
  }
  for (final (i, ad) in ['Örnek Proje', 'İkinci Proje'].indexed) {
    await db.into(db.kariyerProjeleri).insert(
      KariyerProjeleriCompanion.insert(
        ad: ad,
        teknolojiler: const Value(['Flutter']),
        anlatimTr: Value('$ad anlatımı.'),
        anlatimEn: Value('$ad description.'),
        sira: Value(i),
      ),
    );
  }
}

/// Dosya pencereleri ve dosya açma yerine: ne seçileceği önceden verilir, açılanlar kaydedilir.
class SahteMasaustu implements Masaustu {
  String? kaydetmeYeri;
  String? secilecekDosya;
  final acilanlar = <String>[];
  final sorulanUzantilar = <List<String>>[];

  @override
  Future<String?> kaydetmeYeriSor({required String oneriAd, required String turAdi, required List<String> uzantilar}) async =>
      kaydetmeYeri;

  @override
  Future<String?> dosyaSec({required String turAdi, required List<String> uzantilar}) async {
    sorulanUzantilar.add(uzantilar);
    return secilecekDosya;
  }

  @override
  Future<bool> ac(String yolVeyaAdres) async {
    acilanlar.add(yolVeyaAdres);
    return true;
  }
}

/// 2 Aralık 2026 Çarşamba, 20.00.
final sabitZaman = DateTime(2026, 12, 2, 20);

class AcikUygulama {
  AcikUygulama(this.kapsayici, this.db, this.masaustu);
  final ProviderContainer kapsayici;
  final Veritabani db;
  final SahteMasaustu masaustu;

  /// Açık sayfanın adresi (sorgu dahil).
  String get konum => kapsayici.read(routerProvider).routerDelegate.currentConfiguration.uri.toString();

  Future<void> git(WidgetTester t, String konum) async {
    kapsayici.read(routerProvider).go(konum);
    await t.pumpAndSettle();
  }
}

/// Uygulamayı bellekteki veritabanıyla açar ve [konum]'a gider.
Future<AcikUygulama> uygulamayiAc(
  WidgetTester t, {
  String konum = '/',
  Size boyut = const Size(1440, 960),
  List<Override> ek = const [],
}) async {
  await turkceyiHazirla();
  t.view.physicalSize = boyut;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);

  final db = testVeritabani();
  addTearDown(db.close);
  await ornekProfiliYaz(db);
  final masaustu = SahteMasaustu();
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        veritabaniProvider.overrideWithValue(db),
        masaustuProvider.overrideWithValue(masaustu),
        saatProvider.overrideWithValue(() => sabitZaman),
        ...ek,
      ],
      child: const AlcUygulamasi(),
    ),
  );
  await t.pumpAndSettle();
  final kapsayici = ProviderScope.containerOf(t.element(find.byType(AlcUygulamasi)));
  final acik = AcikUygulama(kapsayici, db, masaustu);
  if (konum != '/') await acik.git(t, konum);
  return acik;
}
