import 'package:alc_program/core/saat.dart';
import 'package:alc_program/core/veritabani/veritabani.dart';
import 'package:alc_program/core/veritabani/veritabani_saglayici.dart';
import 'package:alc_program/features/kariyer/ilanlar/ilan_listesi.dart';
import 'package:alc_program/features/kariyer/ilanlar/ilan_veri.dart';
import 'package:alc_program/features/kariyer/ilanlar/kaynaklar/kaynak_temeli.dart';
import 'package:alc_program/features/kariyer/ilanlar/kaynaklar/kaynaklar.dart';
import 'package:alc_program/features/kariyer/ilanlar/tarama.dart';
import 'package:alc_program/features/kariyer/profil/profil_veri.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;

import 'yardimci.dart';

void main() {
  late Veritabani db;
  late ProviderContainer k;
  late DateTime simdi;
  late SahteKaynak a, b;

  setUp(() async {
    db = testVeritabani();
    await ornekProfiliYaz(db);
    simdi = DateTime(2026, 12, 2, 9);
    a = SahteKaynak('a', ilanlar: [ham('1', 'Flutter Developer', aciklama: 'Flutter ve NestJS'), ham('2', 'Satış Temsilcisi')]);
    b = SahteKaynak('b', aralik: const Duration(hours: 12), ilanlar: [ham('9', 'Backend Engineer', aciklama: 'Laravel. Email: jobs@acme.io')]);
    k = ProviderContainer(
      overrides: [
        veritabaniProvider.overrideWithValue(db),
        saatProvider.overrideWithValue(() => simdi),
        ilanKaynaklariProvider.overrideWithValue([a, b]),
        bekleProvider.overrideWithValue((_) async {}),
        httpIstemciProvider.overrideWithValue(MockClient((_) async => http.Response('', 404))),
      ],
    );
  });

  tearDown(() async {
    k.dispose();
    await db.close();
  });

  IlanDeposu depo() => k.read(ilanDeposuProvider);
  Future<TaramaOzeti> tara() async => (await k.read(taramaProvider.notifier).tara())!;

  test('ilk tarama bütün kaynakları tarar; ilgisiz ilan alınmaz, e-posta çıkarılır', () async {
    final o = await tara();
    expect(o.taranan, ['Sahte a', 'Sahte b']);
    expect(o.yeni, 2);
    expect(o.metin, '2 kaynak tarandı, 2 yeni ilan.');

    final ilanlar = await depo().tumu();
    expect(ilanlar.map((i) => i.baslik), unorderedEquals(['Flutter Developer', 'Backend Engineer']));
    expect(ilanlar.firstWhere((i) => i.kaynak == 'b').epostalar, ['jobs@acme.io']);
    expect(ilanlar.every((i) => i.bulunmaTarihi == simdi), isTrue);

    final d = {for (final x in await depo().kaynakDurumlariniGetir()) x.kimlik: x};
    expect((d['a']!.sonTarama, d['a']!.sonBulunan, d['a']!.sonHata), (simdi, 1, ''));
  });

  test('zamanı gelmemiş kaynak taranmaz; aralığı geçince yeniden taranır', () async {
    await tara();
    var o = await tara();
    expect(o.taranan, isEmpty);
    expect(o.bekleyen, ['Sahte a', 'Sahte b']);
    expect(o.metin, contains('zamanı gelmedi'));

    simdi = simdi.add(const Duration(hours: 4));
    o = await tara();
    expect(o.taranan, ['Sahte a']);
    expect(o.bekleyen, ['Sahte b']);
    expect(o.yeni, 0);
    expect((a.sayac, b.sayac), (2, 1));
  });

  test('kapalı kaynak taranmaz', () async {
    await depo().kaynagiAc('b', false);
    final o = await tara();
    expect(o.taranan, ['Sahte a']);
    expect(b.sayac, 0);
  });

  test('hata veren kaynak diğerlerini durdurmaz; hata yazılır ve tarama sayılır', () async {
    a.hata = const KaynakHatasi('site isteği reddetti (429)');
    final o = await tara();
    expect(o.hatalar, {'Sahte a': 'site isteği reddetti (429)'});
    expect(o.yeni, 1);
    expect(o.metin, '2 kaynak tarandı, 1 yeni ilan, 1 kaynakta sorun var.');
    final d = {for (final x in await depo().kaynakDurumlariniGetir()) x.kimlik: x};
    expect(d['a']!.sonHata, contains('429'));
    expect(d['a']!.sonTarama, simdi);

    // Beklenmeyen hata da yakalanır.
    simdi = simdi.add(const Duration(hours: 4));
    a.hata = StateError('bozuk');
    expect((await tara()).hatalar['Sahte a'], startsWith('Beklenmeyen hata'));
  });

  test('yeniden gelen ilan güncellenir; gizli işareti, bulunma tarihi ve açıklama korunur', () async {
    await tara();
    final ilk = (await depo().tumu()).firstWhere((i) => i.kaynakIlanId == '1');
    await depo().gizle(ilk.id);

    simdi = simdi.add(const Duration(hours: 4));
    a.ilanlar = [ham('1', 'Flutter Developer (güncel)')];
    final o = await tara();
    expect(o.yeni, 0);
    final son = (await depo().tumu()).firstWhere((i) => i.kaynakIlanId == '1');
    expect(son.baslik, 'Flutter Developer (güncel)');
    expect(son.gizli, isTrue);
    expect(son.bulunmaTarihi, ilk.bulunmaTarihi);
    expect(son.aciklama, 'Flutter ve NestJS');
  });

  test('açıklaması kayıtlı ilanlar kaynağa "bilinen" diye verilir', () async {
    a.ilanlar = [ham('1', 'Flutter Developer', aciklama: 'Flutter'), ham('3', 'Mobile Developer')];
    await tara();
    simdi = simdi.add(const Duration(hours: 4));
    await tara();
    expect(a.sonBaglam!.bilinenIdler, {'1'});
    expect(a.sonBaglam!.aramaKelimeleri, ['Full Stack Developer', 'Backend Developer']);
  });

  test('hedef rol yoksa arama en güçlü becerilerle yapılır', () async {
    await (db.update(db.kariyerProfili)).write(const KariyerProfiliCompanion(hedefRoller: Value([])));
    await tara();
    expect(a.sonBaglam!.aramaKelimeleri, ['Flutter Developer', 'NestJS Developer', 'Laravel Developer']);
  });

  test('tarama sürerken ikinci tarama başlamaz', () async {
    final ilk = k.read(taramaProvider.notifier).tara();
    expect(k.read(taramaProvider).calisiyor, isTrue);
    expect(await k.read(taramaProvider.notifier).tara(), isNull);
    await ilk;
    expect(k.read(taramaProvider).calisiyor, isFalse);
    expect(a.sayac, 1);
  });

  test('elle eklenen ilan: aynı bağlantı ikinci kez eklenmez', () async {
    final h = ham('x', 'Flutter Geliştirici', aciklama: 'Başvuru: ik@firma.com.tr');
    final r1 = await depo().elleEkle(HamIlan(kaynakIlanId: '', baslik: h.baslik, aciklama: h.aciklama, baglanti: 'https://kariyer.net/ilan/5'));
    final r2 = await depo().elleEkle(const HamIlan(kaynakIlanId: '', baslik: 'Başka', baglanti: 'https://kariyer.net/ilan/5'));
    expect(r1.yeni, isTrue);
    expect((r2.yeni, r2.id), (false, r1.id));
    final i = (await depo().bul(r1.id))!;
    expect(i.kaynak, elleKaynak);
    expect(i.epostalar, ['ik@firma.com.tr']);

    // Bağlantısız ilan da eklenebilir.
    final r3 = await depo().elleEkle(const HamIlan(kaynakIlanId: '', baslik: 'Bağlantısız'));
    expect(r3.yeni, isTrue);
  });

  test('puanlı liste, süzgeç ve yeni ilan özeti', () async {
    // Riverpod dinlenmeyen sağlayıcıyı duraklatır: ekran gibi dinlenir.
    k.listen(suzulmusIlanlarProvider, (_, _) {});
    k.listen(yeniIlanOzetiProvider, (_, _) {});
    await tara();
    await k.read(ilanlarProvider.future);
    await k.read(becerilerProvider.future);
    await k.read(profilProvider.future);
    await k.read(sonBakisProvider.future);

    final l = k.read(suzulmusIlanlarProvider).value!;
    expect(l, hasLength(2));
    expect(l.first.sonuc.puan, greaterThanOrEqualTo(l.last.sonuc.puan));
    expect(k.read(yeniIlanOzetiProvider), '2 yeni ilan');

    k.read(ilanSuzgeciProvider.notifier).degistir((s) => s.copyWith(arama: 'laravel'));
    expect(k.read(suzulmusIlanlarProvider).value!.map((p) => p.ilan.baslik), ['Backend Engineer']);
    k.read(ilanSuzgeciProvider.notifier).temizle();

    k.read(ilanSuzgeciProvider.notifier).degistir((s) => s.copyWith(epostalilar: true));
    expect(k.read(suzulmusIlanlarProvider).value!.map((p) => p.ilan.baslik), ['Backend Engineer']);
    k.read(ilanSuzgeciProvider.notifier).degistir((s) => s.copyWith(epostalilar: false, kaynak: () => 'a'));
    expect(k.read(suzulmusIlanlarProvider).value!.map((p) => p.ilan.baslik), ['Flutter Developer']);

    await k.read(sonBakisProvider.notifier).simdiBakildi(simdi);
    expect(k.read(yeniIlanOzetiProvider), isNull);
  });
}
