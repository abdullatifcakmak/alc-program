import 'package:alc_program/core/veritabani/veritabani.dart';
import 'package:alc_program/features/kariyer/profil/profil_veri.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import 'yardimci.dart';

void main() {
  late Veritabani db;
  late ProfilDeposu depo;

  setUp(() async {
    db = testVeritabani();
    depo = ProfilDeposu(db);
    await ornekProfiliYaz(db);
  });
  tearDown(() => db.close());

  test('ilk kurulumda boş bir profil açılır; kişisel bilgi yazılmaz', () async {
    final bos = testVeritabani();
    addTearDown(bos.close);
    final d = ProfilDeposu(bos);
    final p = await d.profil().first;
    expect(p, isNotNull);
    expect((p!.adSoyad, p.eposta, p.telefon, p.cvTr), ('', '', '', ''));
    expect(p.calismaSekilleri, ['yerinde', 'hibrit', 'uzaktan']);
    expect(p.sehirDegistirmeyeAcik, isTrue);
    expect(await d.beceriler().first, isEmpty);
    expect(await d.projeler().first, isEmpty);
  });

  test('profilin bir alanı kaydedilince diğerleri değişmez', () async {
    await depo.profiliKaydet(const KariyerProfiliCompanion(cvTr: Value(r'D:\cv.pdf')));
    final p = (await depo.profil().first)!;
    expect(p.cvTr, r'D:\cv.pdf');
    expect(p.adSoyad, 'Deniz Yılmaz');
    expect(p.hedefRoller, isNotEmpty);
  });

  test('profil satırı silinmişse kaydetme yeniden oluşturur', () async {
    await db.delete(db.kariyerProfili).go();
    expect(await depo.profil().first, isNull);

    await depo.profiliKaydet(const KariyerProfiliCompanion(adSoyad: Value('Deneme')));
    final p = (await depo.profil().first)!;
    expect(p.adSoyad, 'Deneme');
    expect(p.sehirDegistirmeyeAcik, isTrue);
  });

  test('yeni beceri listenin sonuna eklenir; düzenleme ve silme', () async {
    final once = await depo.beceriler().first;
    await depo.beceriKaydet(ad: '  Go  ', seviye: 1, esAnlamlilar: ['Golang']);
    final sonra = await depo.beceriler().first;
    expect(sonra.last.ad, 'Go');
    expect(sonra.last.sira, once.last.sira + 1);
    expect(sonra.last.esAnlamlilar, ['Golang']);

    await depo.beceriKaydet(id: sonra.last.id, ad: 'Go', seviye: 2, esAnlamlilar: const []);
    final duzenlenen = (await depo.beceriler().first).last;
    expect(duzenlenen.seviye, 2);
    expect(duzenlenen.esAnlamlilar, isEmpty);

    await depo.beceriSil(duzenlenen.id);
    expect((await depo.beceriler().first).length, once.length);
  });

  test('aynı adlı beceri büyük/küçük harf farkı gözetmeden bulunur', () async {
    expect(await depo.beceriVarMi('flutter'), isTrue);
    expect(await depo.beceriVarMi(' FLUTTER '), isTrue);
    expect(await depo.beceriVarMi('Elixir'), isFalse);
    final flutter = (await depo.beceriler().first).firstWhere((b) => b.ad == 'Flutter');
    // Kendisini düzenlerken çakışma sayılmaz.
    expect(await depo.beceriVarMi('Flutter', haricId: flutter.id), isFalse);
  });

  test('proje ekleme ve silme', () async {
    await depo.projeKaydet(
      ad: 'ALC Software',
      baglanti: 'https://alcsoftware.com.tr',
      teknolojiler: ['Flutter', 'Dart'],
      anlatimTr: 'Masaüstü programı.',
      anlatimEn: 'Desktop app.',
    );
    final p = (await depo.projeler().first).last;
    expect(p.ad, 'ALC Software');
    expect(p.teknolojiler, ['Flutter', 'Dart']);
    await depo.projeSil(p.id);
    expect((await depo.projeler().first).map((p) => p.ad), isNot(contains('ALC Software')));
  });

  test('ayarlar anahtar-değer olarak yazılıp okunur', () async {
    expect(await db.ayarOku('palet'), isNull);
    await db.ayarYaz('palet', 'gece');
    await db.ayarYaz('palet', 'murdum');
    expect(await db.ayarOku('palet'), 'murdum');
  });

  test('metin listesi dönüştürücüsü bozuk veride boş liste verir', () {
    const d = MetinListesi();
    expect(d.fromSql(d.toSql(['a', 'b'])), ['a', 'b']);
    expect(d.fromSql('bozuk'), isEmpty);
  });

  test('ayniProfil listeleri içerikleriyle karşılaştırır', () async {
    final a = (await depo.profil().first)!;
    final b = a.copyWith(hedefRoller: [...a.hedefRoller]);
    expect(identical(a.hedefRoller, b.hedefRoller), isFalse);
    expect(ayniProfil(a, b), isTrue);
    expect(ayniProfil(a, a.copyWith(hedefRoller: ['Başka'])), isFalse);
  });
}
