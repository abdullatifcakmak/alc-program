import 'package:alc_program/core/veritabani/veritabani.dart';
import 'package:alc_program/features/gorevler/gorev_ayrintisi.dart' show ilkTekrarGunu;
import 'package:alc_program/features/gorevler/gorev_durumu.dart';
import 'package:alc_program/features/gorevler/liste_diyaloglari.dart' show gorunumMetni;
import 'package:alc_program/features/gorevler/gorev_kurallari.dart';
import 'package:alc_program/features/gorevler/hizli_ekleme.dart';
import 'package:alc_program/features/gorevler/veri/gorev_deposu.dart';
import 'package:alc_program/features/gorevler/veri/gorev_tablolari.dart';
import 'package:alc_program/main.dart' show turkceyiHazirla;
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import 'yardimci.dart';

/// 2 Aralık 2026 Çarşamba, 20.00.
final _simdi = sabitZaman;

HizliGorev _coz(String s, {List<String> listeler = const [], Set<int> yoksay = const {}}) =>
    HizliEkleme.coz(s, _simdi, listeler: listeler, yoksay: yoksay);

void main() {
  setUpAll(turkceyiHazirla);

  group('hızlı ekleme', () {
    test('tarih, saat, etiket ve öncelik ayrılır; kalan başlık olur', () {
      final h = _coz('Yarın 15:00 faturayı öde #ev !yüksek');
      expect((h.baslik, h.tarih, h.saatVar, h.etiketler.join(','), h.oncelik), ('faturayı öde', DateTime(2026, 12, 3, 15), true, 'ev', Oncelik.yuksek));
      expect(h.taninanlar.map((t) => t.tur), [TaninanTuru.tarih, TaninanTuru.saat, TaninanTuru.etiket, TaninanTuru.oncelik]);
      expect(h.taninanlar.first.metin, 'Yarın');
    });

    test('gün adları: bugün aynı günse bugün; cuma ile cumartesi karışmaz; ekler', () {
      expect(_coz('Cuma günü toplantı hazırlığı').tarih, DateTime(2026, 12, 4));
      expect(_coz('Cuma günü toplantı hazırlığı').baslik, 'toplantı hazırlığı');
      expect(_coz('cumartesi annemi ara').tarih, DateTime(2026, 12, 5));
      expect(_coz('Çarşamba spor').tarih, DateTime(2026, 12, 2));
      expect(_coz('raporu pazartesiye yetiştir').tarih, DateTime(2026, 12, 7));
      expect(_coz('raporu pazartesiye yetiştir').baslik, 'raporu yetiştir');
      expect(_coz('haftaya salı dişçi').tarih, DateTime(2026, 12, 8));
    });

    test('göreli ve yazılı tarihler', () {
      expect(_coz('3 gün sonra rapor teslim').tarih, DateTime(2026, 12, 5));
      expect(_coz('2 hafta sonra kontrol').tarih, DateTime(2026, 12, 16));
      expect(_coz('öbür gün kargo').tarih, DateTime(2026, 12, 4));
      expect(_coz('25 Aralık hediye al').tarih, DateTime(2026, 12, 25));
      expect(_coz('1 ocak planı yaz').tarih, DateTime(2027, 1, 1), reason: 'geçmiş tarih gelecek yıla');
      expect(_coz('2026-12-31 yılbaşı').tarih, DateTime(2026, 12, 31));
      expect(_coz('gelecek hafta sunum').tarih, DateTime(2026, 12, 7));
      expect(_coz('haftaya rapor').tarih, DateTime(2026, 12, 9));
      expect(_coz('hafta sonu temizlik').tarih, DateTime(2026, 12, 5));
      expect(_coz('ay sonu kira').tarih, DateTime(2026, 12, 31));
      expect(_coz('bugün kitap').tarih, DateTime(2026, 12, 2));
    });

    test('nokta ile yazılan tarih ve saat ayırt edilir', () {
      final h = _coz("25.12 15:30'da dişçi");
      expect((h.tarih, h.saatVar, h.baslik), (DateTime(2026, 12, 25, 15, 30), true, 'dişçi'));
      expect(_coz('25.12.2027 vize').tarih, DateTime(2027, 12, 25));
      expect(_coz('yarın 9.15 otobüs').tarih, DateTime(2026, 12, 3, 9, 15));
    });

    test('yalnız saat: geçtiyse yarın; "saat 3" öğleden sonra; gün bölümleri', () {
      expect(_coz('toplantı saat 3').tarih, DateTime(2026, 12, 3, 15));
      expect(_coz('21:30 film').tarih, DateTime(2026, 12, 2, 21, 30));
      expect(_coz("yarın 9'da koşu").tarih, DateTime(2026, 12, 3, 9));
      expect(_coz('bu akşam çamaşır').tarih, DateTime(2026, 12, 2, 19));
      final y = _coz('yarın akşam yemek');
      expect((y.tarih, y.baslik), (DateTime(2026, 12, 3, 19), 'yemek'));
      expect(_coz('akşam yemeği hazırla').tarih, isNull, reason: 'tarih yokken gün bölümü başlıkta kalır');
    });

    test('Türkçe harfsiz yazım', () {
      final h = _coz('yarin 9:00 kosu !dusuk');
      expect((h.tarih, h.baslik, h.oncelik), (DateTime(2026, 12, 3, 9), 'kosu', Oncelik.dusuk));
      expect(_coz('carsamba yuzme').tarih, DateTime(2026, 12, 2));
    });

    test('tekrar: ilk günü kurala göre; saati geçtiyse sonraki tekrar', () {
      final s = _coz('ilaç iç her sabah');
      expect((s.tekrar, s.tarih, s.baslik), (Tekrar.gunluk, DateTime(2026, 12, 3, 9), 'ilaç iç'));
      final h = _coz('her pazartesi ve perşembe haftalık toplantı');
      expect((h.tekrar?.kod, h.tarih, h.baslik), ('hafta:1:1,4', DateTime(2026, 12, 3), 'haftalık toplantı'));
      expect(_coz('hafta içi stand-up 09:30').tarih, DateTime(2026, 12, 3, 9, 30));
      expect(_coz('hafta içi stand-up 09:30').tekrar, Tekrar.haftaici);
      expect(_coz('her 2 haftada bir rapor').tekrar?.kod, 'hafta:2');
      expect(_coz('her ay fatura').tekrar, Tekrar.aylik);
      expect(_coz('her yıl doğum günü 14 şubat').tarih, DateTime(2027, 2, 14));
    });

    test('öncelik yazımları, liste ve yok sayma', () {
      expect(_coz('!!! acil iş').oncelik, Oncelik.yuksek);
      expect(_coz('!!! acil iş').baslik, 'acil iş');
      expect(_coz('Bitir !2').oncelik, Oncelik.orta);
      expect(_coz('Merhaba! dedim').oncelik, Oncelik.yok);
      final l = _coz('@iş sunumu bitir', listeler: ['İş', 'Ev']);
      expect((l.liste, l.baslik), ('İş', 'sunumu bitir'));
      expect(_coz('@bilinmeyen not', listeler: ['İş']).baslik, '@bilinmeyen not');
      final p = _coz('pazar alışverişi');
      expect(p.tarih, DateTime(2026, 12, 6));
      final y = _coz('pazar alışverişi', yoksay: {p.taninanlar.single.baslangic});
      expect((y.tarih, y.baslik), (null, 'pazar alışverişi'));
      expect(_coz('Kitap oku').taninanlar, isEmpty);
      expect(_coz('#iş-yeri #iş-yeri temizlik').etiketler, ['iş-yeri']);
    });
  });

  group('tekrar', () {
    test('sonraki tarihler', () {
      final cuma = DateTime(2026, 12, 4, 9);
      expect(Tekrar.gunluk.sonraki(cuma), DateTime(2026, 12, 5, 9));
      expect(Tekrar.haftaici.sonraki(cuma), DateTime(2026, 12, 7, 9));
      const pztCar = Tekrar(TekrarTuru.hafta, gunler: {1, 3});
      expect(pztCar.sonraki(DateTime(2026, 12, 2)), DateTime(2026, 12, 7));
      expect(pztCar.sonraki(DateTime(2026, 12, 7)), DateTime(2026, 12, 9));
      expect(const Tekrar(TekrarTuru.hafta, aralik: 2, gunler: {1}).sonraki(DateTime(2026, 12, 7)), DateTime(2026, 12, 21));
      expect(Tekrar.haftalik.sonraki(DateTime(2026, 12, 2)), DateTime(2026, 12, 9));
      expect(Tekrar.aylik.sonraki(DateTime(2027, 1, 31)), DateTime(2027, 2, 28));
      expect(Tekrar.yillik.sonraki(DateTime(2028, 2, 29)), DateTime(2029, 2, 28));
      expect(const Tekrar(TekrarTuru.gun, aralik: 3).sonraki(DateTime(2026, 12, 30)), DateTime(2027, 1, 2));
    });

    test('kod ve ad', () {
      for (final t in [Tekrar.gunluk, Tekrar.haftaici, const Tekrar(TekrarTuru.hafta, aralik: 2, gunler: {3, 1}), Tekrar.aylik, const Tekrar(TekrarTuru.yil, aralik: 2)]) {
        expect(Tekrar.coz(t.kod), t);
      }
      expect(Tekrar.coz(''), isNull);
      expect(Tekrar.coz('saçma'), isNull);
      expect(Tekrar.gunluk.ad, 'Her gün');
      expect(const Tekrar(TekrarTuru.gun, aralik: 3).ad, 'Her 3 günde bir');
      expect(const Tekrar(TekrarTuru.hafta, aralik: 2, gunler: {1, 3}).ad, 'Her 2 haftada bir: Pzt, Çar');
      expect(Tekrar.haftaici.ad, 'Hafta içi her gün');
    });
  });

  group('depo ve görünümler', () {
    late Veritabani db;
    late GorevDeposu depo;
    late DateTime simdi;

    setUp(() {
      db = testVeritabani();
      simdi = _simdi;
      depo = GorevDeposu(db, () => simdi);
    });
    tearDown(() => db.close());

    Future<int> ekle(String baslik, {DateTime? tarih, bool saatVar = false, int oncelik = 0, int? liste, DateTime? bugun, List<String> etiket = const [], String tekrar = ''}) =>
        depo.ekle(
          GorevlerCompanion.insert(
            baslik: baslik,
            sonTarih: Value(tarih),
            saatVar: Value(saatVar),
            oncelik: Value(oncelik),
            listeId: Value(liste),
            bugunTarihi: Value(bugun),
            etiketler: Value(etiket),
            tekrar: Value(tekrar),
            olusturma: DateTime(0),
            guncelleme: DateTime(0),
          ),
        );

    GorunumIcerigi gor(List<Gorev> g, Gorunum v, {String arama = '', Map<int, List<GorevAdimi>> adimlar = const {}, Siralama s = Siralama.akilli}) =>
        GorunumHesabi.hesapla(gorevler: g, gorunum: v, simdi: simdi, arama: arama, adimlar: adimlar, siralama: s);
    List<String> basliklar(GorevGrubu g) => g.gorevler.map((x) => x.baslik).toList();

    test('Bugün, Yaklaşan, Planlanmış, Önemli, Gelen kutusu, liste ve etiket', () async {
      final is_ = await depo.listeEkle(ad: 'İş', renk: 2);
      await ekle('gecikmiş', tarih: DateTime(2026, 12, 1));
      await ekle('bugün saatli', tarih: DateTime(2026, 12, 2, 21), saatVar: true);
      await ekle('bugün', tarih: DateTime(2026, 12, 2), oncelik: 3);
      await ekle('plana alınan', bugun: DateTime(2026, 12, 2));
      await ekle('yarın', tarih: DateTime(2026, 12, 3), liste: is_);
      await ekle('salı', tarih: DateTime(2026, 12, 8), etiket: ['ev']);
      await ekle('ay sonu', tarih: DateTime(2026, 12, 30));
      await ekle('önemli tarihsiz', oncelik: 3, liste: is_);
      final biten = await ekle('biten', tarih: DateTime(2026, 12, 2));
      await depo.tamamla(biten, true);
      final g = await depo.tumGorevler();

      final bugun = gor(g, const Gorunum(GorunumTuru.bugun));
      expect(bugun.gruplar.map((x) => (x.baslik, basliklar(x).join(' | '), x.uyari)), [
        ('Gecikmiş', 'gecikmiş', true),
        ('Bugün', 'bugün saatli | bugün | plana alınan', false),
      ]);
      expect(bugun.tamamlananlar.map((x) => x.baslik), ['biten']);

      final yaklasan = gor(g, const Gorunum(GorunumTuru.yaklasan));
      expect(yaklasan.gruplar.map((x) => x.baslik), ['Gecikmiş', 'Bugün', 'Yarın', 'Salı · 8 Ara']);

      final planli = gor(g, const Gorunum(GorunumTuru.planli));
      expect(planli.gruplar.map((x) => x.baslik), ['Gecikmiş', 'Bugün', 'Yarın', 'Bu hafta', 'Bu ay']);

      expect(basliklar(gor(g, const Gorunum(GorunumTuru.onemli)).gruplar.single), ['bugün', 'önemli tarihsiz']);
      expect(basliklar(gor(g, Gorunum.liste(is_)).gruplar.single), ['yarın', 'önemli tarihsiz']);
      expect(basliklar(gor(g, const Gorunum.etiketli('EV')).gruplar.single), ['salı']);
      expect(gor(g, const Gorunum(GorunumTuru.gelenKutusu)).acikSayisi, 6);
      expect(gor(g, const Gorunum(GorunumTuru.tamamlanan)).gruplar.single.baslik, 'Bugün');
      expect(GorunumHesabi.sayi(g, const Gorunum(GorunumTuru.tumu), simdi), 8);
      expect(gorevOzeti(g.where((x) => !x.tamamlandi).toList(), simdi), '1 gecikmiş · 3 bugün');
    });

    test('sıralamalar ve arama (adımlar dahil)', () async {
      final a = await ekle('B yüksek tarihsiz', oncelik: 3);
      await ekle('a düşük yarın', tarih: DateTime(2026, 12, 3), oncelik: 1);
      await ekle('C gecikmiş', tarih: DateTime(2026, 11, 30));
      await depo.adimEkle(a, 'pasaportu bul');
      final g = await depo.tumGorevler();
      final tumu = const Gorunum(GorunumTuru.tumu);
      expect(basliklar(gor(g, tumu).gruplar.single), ['C gecikmiş', 'a düşük yarın', 'B yüksek tarihsiz']);
      expect(basliklar(gor(g, tumu, s: Siralama.oncelik).gruplar.single), ['B yüksek tarihsiz', 'a düşük yarın', 'C gecikmiş']);
      expect(basliklar(gor(g, tumu, s: Siralama.alfabe).gruplar.single), ['a düşük yarın', 'B yüksek tarihsiz', 'C gecikmiş']);
      expect(basliklar(gor(g, tumu, s: Siralama.eklenme).gruplar.single).first, 'C gecikmiş');
      final adimlar = {a: await depo.gorevinAdimlari(a)};
      expect(basliklar(gor(g, tumu, arama: 'PASAPORT', adimlar: adimlar).gruplar.single), ['B yüksek tarihsiz']);
    });

    test('tekrarlayan görev tamamlanınca sonraki oluşur; geri alınca silinir', () async {
      final id = await ekle('ilaç', tarih: DateTime(2026, 12, 1, 9), saatVar: true, tekrar: 'gun:1');
      await depo.hatirlatmaYaz(id, DateTime(2026, 12, 1, 8, 50));
      await depo.adimEkle(id, 'su iç');
      final adim = (await depo.gorevinAdimlari(id)).single;
      await depo.adimGuncelle(adim.id, tamamlandi: true);

      final yeni = await depo.tamamla(id, true);
      final s = (await depo.bul(yeni!))!;
      expect((s.sonTarih, s.hatirlatma, s.tamamlandi, s.oncekiId, s.tekrar), (DateTime(2026, 12, 2, 9), DateTime(2026, 12, 2, 8, 50), false, id, 'gun:1'));
      expect((await depo.gorevinAdimlari(yeni)).single.tamamlandi, isFalse);
      expect((await depo.bul(id))!.tamamlanma, simdi);

      await depo.tamamla(id, false);
      expect(await depo.bul(yeni), isNull);
      expect((await depo.bul(id))!.tamamlandi, isFalse);
    });

    test('tarihsiz tekrarlı görev tamamlanınca yine tarihsiz; haftalık gecikmiş görev bugünden sonraya', () async {
      final a = await ekle('su', tekrar: 'gun:1');
      expect((await depo.bul((await depo.tamamla(a, true))!))!.sonTarih, isNull);
      final b = await ekle('rapor', tarih: DateTime(2026, 11, 16), tekrar: 'hafta:1');
      expect((await depo.bul((await depo.tamamla(b, true))!))!.sonTarih, DateTime(2026, 12, 7));
    });

    test('sil ve geri al; liste silinince görevleri ve adımları gider; tamamlananları temizle', () async {
      final l = await depo.listeEkle(ad: 'Ev');
      final id = await ekle('çamaşır', liste: l);
      await depo.adimEkle(id, 'yıka');
      final silinen = (await depo.gorevSil(id))!;
      expect(await depo.bul(id), isNull);
      await depo.geriYukle(silinen);
      expect((await depo.bul(id))!.baslik, 'çamaşır');
      expect((await depo.gorevinAdimlari(id)).single.baslik, 'yıka');

      final bitti = await ekle('bitti', liste: l);
      await depo.tamamla(bitti, true);
      expect(await depo.tamamlananlariSil([id, bitti]), 1);
      expect(await depo.bul(id), isNotNull);

      await depo.listeSil(l);
      expect(await depo.tumGorevler(), isEmpty);
      expect(await db.select(db.gorevAdimlari).get(), isEmpty);
      expect(await depo.tumListeler(), isEmpty);
    });

    test('listeler sıralanır ve taşınır', () async {
      final a = await depo.listeEkle(ad: 'A');
      final b = await depo.listeEkle(ad: 'B');
      final c = await depo.listeEkle(ad: 'C');
      await depo.listeTasi(c, -1);
      expect((await depo.tumListeler()).map((l) => l.ad), ['A', 'C', 'B']);
      await depo.listeTasi(a, 1);
      expect((await depo.tumListeler()).map((l) => l.ad), ['C', 'A', 'B']);
      await depo.listeTasi(b, 1);
      expect((await depo.tumListeler()).map((l) => l.id), [c, a, b]);
    });

    test('tarih değişince hatırlatma birlikte kayar; ertele', () async {
      final id = await ekle('dişçi', tarih: DateTime(2026, 12, 10, 14), saatVar: true);
      await depo.hatirlatmaYaz(id, DateTime(2026, 12, 10, 13));
      await depo.tarihYaz(id, DateTime(2026, 12, 12, 14), saatVar: true);
      expect((await depo.bul(id))!.hatirlatma, DateTime(2026, 12, 12, 13));
      await depo.ertele(id, const Duration(minutes: 10));
      final g = (await depo.bul(id))!;
      expect((g.hatirlatma, g.hatirlatildi), (simdi.add(const Duration(minutes: 10)), false));
    });

    test('metin olarak kopyalama ve tarihsiz göreve tekrar verilince ilk gün', () async {
      final a = await ekle('Faturayı öde', tarih: DateTime(2026, 12, 3, 15), saatVar: true, etiket: ['ev']);
      await depo.adimEkle(a, 'elektrik');
      final b = await ekle('Kitap oku', bugun: DateTime(2026, 12, 2));
      await depo.tamamla(b, true);
      final g = await depo.tumGorevler();
      final metin = gorunumMetni('Tümü', gor(g, const Gorunum(GorunumTuru.tumu)), {a: await depo.gorevinAdimlari(a)}, simdi);
      expect(metin, 'Tümü\n\n☐ Faturayı öde (Yarın 15:00) #ev\n    ☐ elektrik');
      final bugun = gorunumMetni('Bugün', gor(g, const Gorunum(GorunumTuru.bugun)), const {}, simdi);
      expect(bugun, 'Bugün\n\nTamamlananlar\n☑ Kitap oku');

      expect(ilkTekrarGunu(Tekrar.gunluk, simdi), DateTime(2026, 12, 2));
      expect(ilkTekrarGunu(const Tekrar(TekrarTuru.hafta, gunler: {6}), simdi), DateTime(2026, 12, 5));
      expect(ilkTekrarGunu(Tekrar.haftaici, DateTime(2026, 12, 5, 10)), DateTime(2026, 12, 7));
    });

    test('hızlı ekleme: tanınan listeye, Bugün görünümünde bugüne, Önemli görünümünde yüksek öncelikle', () async {
      final l = await depo.listeEkle(ad: 'İş');
      final a = await depo.hizliEkle(_coz('@iş sunum', listeler: ['İş']), bugune: true);
      final g = (await depo.bul(a))!;
      expect((g.baslik, g.listeId, g.bugunTarihi), ('sunum', l, DateTime(2026, 12, 2)));
      final b = await depo.hizliEkle(_coz('vergi'), onemli: true);
      expect((await depo.bul(b))!.oncelik, Oncelik.yuksek.index);
    });
  });
}
