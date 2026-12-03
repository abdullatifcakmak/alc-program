import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:alc_program/core/saat.dart';
import 'package:alc_program/core/veritabani/veritabani.dart';
import 'package:alc_program/core/veritabani/veritabani_saglayici.dart';
import 'package:alc_program/features/kariyer/basvurular/basvuru_veri.dart';
import 'package:alc_program/features/kariyer/basvurular/gonderim.dart';
import 'package:alc_program/features/kariyer/basvurular/gonderim_ayarlari.dart';
import 'package:alc_program/features/kariyer/basvurular/mail_gonderici.dart';
import 'package:alc_program/features/kariyer/ilanlar/ilan_veri.dart';
import 'package:alc_program/features/kariyer/ilanlar/kaynaklar/kaynak_temeli.dart';
import 'package:alc_program/features/kariyer/taslaklar/taslak_veri.dart';
import 'package:alc_program/features/kariyer/taslaklar/yazi_ayarlari.dart';
import 'package:alc_program/main.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'yardimci.dart';

/// Hep aynı sayıyı veren rastgele: bekleme süresi bilinsin.
class _SabitRastgele implements Random {
  _SabitRastgele(this.deger);
  final int deger;
  @override
  int nextInt(int max) => min(deger, max - 1);
  @override
  bool nextBool() => false;
  @override
  double nextDouble() => 0;
}

Basvuru _basvuru({
  int id = 1,
  String tur = 'ilan',
  String yontem = 'eposta',
  String alici = 'ik@acme.io',
  String pozisyon = 'Flutter Geliştirici',
  String firmaAdi = 'Acme Yazılım',
  int? firmaId,
  int? ilanId,
  String durum = 'gonderildi',
  required DateTime tarih,
  DateTime? hatirlatmaTarihi,
  DateTime? hatirlatmaGonderildi,
  String govde = '',
}) => Basvuru(
  id: id,
  tur: tur,
  yontem: yontem,
  ilanId: ilanId,
  firmaId: firmaId,
  pozisyon: pozisyon,
  firmaAdi: firmaAdi,
  baglanti: '',
  alici: alici,
  konu: 'Başvuru: $pozisyon – Deniz Yılmaz',
  govde: govde,
  ek: '',
  mesajKimligi: '',
  durum: durum,
  notlar: '',
  tarih: tarih,
  durumTarihi: tarih,
  hatirlatmaTarihi: hatirlatmaTarihi,
  hatirlatmaGonderildi: hatirlatmaGonderildi,
);

void main() {
  setUpAll(turkceyiHazirla);

  group('kurallar', () {
    final simdi = sabitZaman; // 2 Aralık 2026 20.00

    test('bugün giden mailler: e-postayla başvurular ve hatırlatmalar; linkten ve dünküler sayılmaz', () {
      final l = [
        _basvuru(id: 1, tarih: DateTime(2026, 12, 2, 9)),
        _basvuru(id: 2, tarih: DateTime(2026, 12, 2, 0, 0)),
        _basvuru(id: 3, tarih: DateTime(2026, 12, 1, 23, 59)),
        _basvuru(id: 4, yontem: 'link', tarih: DateTime(2026, 12, 2, 10)),
        _basvuru(id: 5, tarih: DateTime(2026, 11, 20), hatirlatmaGonderildi: DateTime(2026, 12, 2, 8)),
      ];
      expect(BasvuruKurallari.bugunGonderilen(l, simdi), 3);
    });

    test('aynı adrese aynı pozisyon: büyük-küçük harf ve boşluk fark etmez; linkten başvuru sayılmaz', () {
      final l = [_basvuru(tarih: simdi, alici: 'IK@Acme.io', pozisyon: 'Flutter  Geliştirici')];
      expect(BasvuruKurallari.ayniBasvuru(l, 'ik@acme.io', 'flutter geliştirici'), isNotNull);
      expect(BasvuruKurallari.ayniBasvuru(l, 'ik@acme.io', 'Backend Developer'), isNull);
      expect(BasvuruKurallari.ayniBasvuru(l, 'hr@acme.io', 'Flutter Geliştirici'), isNull);
      expect(BasvuruKurallari.ayniBasvuru([_basvuru(tarih: simdi, yontem: 'link')], 'ik@acme.io', 'Flutter Geliştirici'), isNull);
    });

    test('aynı firmaya açık başvuru 90 gün içinde engellenir; firma kimliği ya da adıyla', () {
      final yakin = _basvuru(tur: 'acikBasvuru', firmaId: 7, firmaAdi: 'Beta Bilişim A.Ş.', tarih: simdi.subtract(const Duration(days: 30)));
      final uzak = _basvuru(tur: 'acikBasvuru', firmaId: 8, firmaAdi: 'Gama', tarih: simdi.subtract(const Duration(days: 91)));
      final ilan = _basvuru(firmaId: 9, firmaAdi: 'Delta', tarih: simdi);
      final l = [yakin, uzak, ilan];
      expect(BasvuruKurallari.yakinAcikBasvuru(l, firmaId: 7, firmaAdi: 'x', simdi: simdi), yakin);
      expect(BasvuruKurallari.yakinAcikBasvuru(l, firmaAdi: 'Beta Bilişim', simdi: simdi), yakin);
      expect(BasvuruKurallari.yakinAcikBasvuru(l, firmaId: 8, firmaAdi: 'Gama', simdi: simdi), isNull);
      expect(BasvuruKurallari.yakinAcikBasvuru(l, firmaId: 9, firmaAdi: 'Delta', simdi: simdi), isNull);
    });

    test('hatırlatma zamanı: e-postayla, cevapsız, tarihi gelmiş, henüz hatırlatılmamış', () {
      final gecen = simdi.subtract(const Duration(days: 1));
      final b = _basvuru(tarih: simdi.subtract(const Duration(days: 8)), hatirlatmaTarihi: gecen);
      expect(BasvuruKurallari.hatirlatmaZamani(b, simdi), isTrue);
      expect(BasvuruKurallari.hatirlatmaZamani(b.copyWith(hatirlatmaTarihi: Value(simdi.add(const Duration(days: 1)))), simdi), isFalse);
      expect(BasvuruKurallari.hatirlatmaZamani(b.copyWith(hatirlatmaTarihi: const Value(null)), simdi), isFalse);
      expect(BasvuruKurallari.hatirlatmaZamani(b.copyWith(durum: 'gorusme'), simdi), isFalse);
      expect(BasvuruKurallari.hatirlatmaZamani(b.copyWith(yontem: 'link'), simdi), isFalse);
      expect(BasvuruKurallari.hatirlatmaZamani(b.copyWith(hatirlatmaGonderildi: Value(gecen)), simdi), isFalse);
    });

    test('hatırlatma metni: Türkçe ve İngilizce, ilan ve açık başvuru', () {
      final b = _basvuru(tarih: DateTime(2026, 11, 25));
      final tr = hatirlatmaMetni(b, 'tr');
      expect(tr, startsWith('Merhaba,'));
      expect(tr, contains('25 Kasım tarihinde Flutter Geliştirici pozisyonu için'));
      expect(tr, endsWith('Saygılarımla,'));
      final en = hatirlatmaMetni(b, 'en');
      expect(en, contains('I applied for the Flutter Geliştirici position on November 25'));
      expect(en, endsWith('Best regards,'));
      expect(hatirlatmaMetni(b.copyWith(tur: 'acikBasvuru'), 'tr'), contains('Acme Yazılım için açık başvurumu'));
    });
  });

  test('Gmail göndericisi: ek dosyası yoksa bağlanmadan hata verir', () async {
    final yok = '${Directory.systemTemp.path}${Platform.pathSeparator}olmayan-cv-${DateTime.now().microsecondsSinceEpoch}.pdf';
    await expectLater(
      const GmailGonderici().gonder(
        GidenMail(gonderen: testGmail, gonderenAdi: '', alici: 'ik@acme.io', konu: 'x', metin: 'y', ek: yok),
        sifre: 's',
      ),
      throwsA(isA<GonderimHatasi>().having((e) => e.mesaj, 'mesaj', contains('Ek bulunamadı'))),
    );
  });

  group('gönderim sırası', () {
    late Veritabani db;
    late ProviderContainer k;
    late BellekAnahtarDeposu anahtarlar;
    late SahteGonderici gonderici;
    late List<Duration> beklemeler;
    late bool cvVar;
    Completer<void>? kapi;
    var simdi = sabitZaman;

    setUp(() async {
      db = testVeritabani();
      await ornekProfiliYaz(db);
      anahtarlar = BellekAnahtarDeposu();
      gonderici = SahteGonderici();
      beklemeler = [];
      cvVar = true;
      kapi = null;
      simdi = sabitZaman;
      k = ProviderContainer(
        overrides: [
          veritabaniProvider.overrideWithValue(db),
          saatProvider.overrideWithValue(() => simdi),
          anahtarDeposuProvider.overrideWithValue(anahtarlar),
          mailGondericiProvider.overrideWithValue(gonderici),
          beklemeProvider.overrideWithValue((d) async {
            beklemeler.add(d);
            // Kapı verilmişse mailler arası bekleme o açılana dek sürer.
            await kapi?.future;
          }),
          rastgeleProvider.overrideWithValue(_SabitRastgele(30)),
          dosyaVarMiProvider.overrideWithValue((_) => cvVar),
        ],
      );
      k.listen(gonderimKuyruguProvider, (_, _) {});
      k.listen(gonderimAyarlariProvider, (_, _) {});
      k.listen(basvurularProvider, (_, _) {});
      k.listen(taslaklarProvider, (_, _) {});
      addTearDown(() async {
        k.dispose();
        await db.close();
      });
    });

    GonderimKuyrugu kuyruk() => k.read(gonderimKuyruguProvider.notifier);
    TaslakDeposu taslaklar() => TaslakDeposu(db, () => simdi);
    BasvuruDeposu basvurular() => BasvuruDeposu(db, () => simdi);

    Future<void> bitir() async {
      for (var i = 0; i < 400 && !k.read(gonderimKuyruguProvider).bos; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      expect(k.read(gonderimKuyruguProvider).bos, isTrue);
    }

    Future<int> taslak({
      String tur = 'ilan',
      String alici = 'ik@acme.io',
      String pozisyon = 'Flutter Geliştirici',
      String firmaAdi = 'Acme Yazılım',
      int? ilanId,
      int? firmaId,
      String cvDili = 'tr',
    }) => taslaklar().ekle(
      KariyerTaslaklariCompanion.insert(
        tur: tur,
        ilanId: Value(ilanId),
        firmaId: Value(firmaId),
        pozisyon: Value(pozisyon),
        firmaAdi: Value(firmaAdi),
        alici: Value(alici),
        konu: Value('Başvuru: $pozisyon – Deniz Yılmaz'),
        govde: const Value('Merhaba,\n\nFlutter ile mobil uygulamalar geliştiriyorum ve ekibinize katılmak isterim.\n\nSaygılarımla,'),
        cvDili: Value(cvDili),
        olusturma: DateTime(0),
        guncelleme: DateTime(0),
      ),
    );

    Future<void> ayarla({int? sinir}) async {
      await gonderimiAyarla(db, anahtarlar, sinir: sinir);
      k.invalidate(gonderimAyarlariProvider);
      await k.read(gonderimAyarlariProvider.future);
    }

    test('Gmail ayarlanmadan gönderilmez', () async {
      final id = await taslak();
      expect(await kuyruk().ekle(id), contains('Gmail adresini ve uygulama şifresini'));
      expect(gonderici.giden, isEmpty);
    });

    test('uygulama şifresindeki boşluklar atılır; şifre veritabanına yazılmaz', () async {
      await k.read(gonderimAyarlariProvider.notifier).kaydet(
        eposta: ' $testGmail ',
        ad: '',
        imza: '',
        gunlukSinir: 15,
        sifre: 'abcd efgh ijkl mnop',
      );
      final a = await k.read(gonderimAyarlariProvider.future);
      expect((a.eposta, a.sifreVar, a.hazir), (testGmail, true, true));
      expect(anahtarlar.degerler[gmailSifresi], 'abcdefghijklmnop');
      final ayarlar = await db.select(db.ayarlar).get();
      expect(ayarlar.any((x) => x.deger.contains('abcd')), isFalse);
    });

    test('iki taslak sırayla gider: ilki hemen, ikincisi 1–3 dakika bekleyip; başvuru kaydı düşer, taslak silinir', () async {
      await ayarla();
      final a = await taslak();
      final b = await taslak(alici: 'hr@beta.com.tr', pozisyon: 'Backend Developer', firmaAdi: 'Beta');
      expect(await kuyruk().ekle(a), isNull);
      expect(await kuyruk().ekle(b), isNull);
      await bitir();

      expect(gonderici.giden.map((m) => m.alici), ['ik@acme.io', 'hr@beta.com.tr']);
      expect(beklemeler, [const Duration(seconds: 90)]);
      final m = gonderici.giden.first;
      expect((m.gonderen, m.gonderenAdi, m.ek), (testGmail, 'Deniz Yılmaz', r'C:\cv\deniz-tr.pdf'));
      expect(m.metin, endsWith('Saygılarımla,\n\nDeniz Yılmaz\nhttps://github.com/ornek'));
      expect(gonderici.sifreler.first, 'abcdefghijklmnop');

      expect(await taslaklar().tumu(), isEmpty);
      final l = await basvurular().tumu();
      expect(l, hasLength(2));
      final ilk = l.firstWhere((x) => x.alici == 'ik@acme.io');
      expect((ilk.yontem, ilk.durum, ilk.ek), ('eposta', 'gonderildi', 'deniz-tr.pdf'));
      expect(ilk.govde, m.metin);
      expect(ilk.hatirlatmaTarihi, sabitZaman.add(const Duration(days: 7)));
      expect(k.read(gonderimKuyruguProvider).mesaj, contains('gönderildi'));
    });

    test('günlük sınır: sıradakiler de sayılır; dolunca yenisi sıraya girmez', () async {
      await ayarla(sinir: 1);
      final a = await taslak();
      final b = await taslak(alici: 'hr@beta.com.tr', pozisyon: 'Backend Developer');
      expect(await kuyruk().ekle(a), isNull);
      expect(await kuyruk().ekle(b), contains('Bugünkü gönderim sınırı doldu (1/1)'));
      await bitir();
      expect(await kuyruk().denetle(b), contains('sınırı doldu'));
      // Ertesi gün yeniden gönderilebilir.
      simdi = sabitZaman.add(const Duration(days: 1));
      expect(await kuyruk().denetle(b), isNull);
    });

    test('aynı adrese aynı pozisyon ve aynı ilana ikinci kez gönderilmez', () async {
      await ayarla();
      await IlanDeposu(db, () => simdi).kaydet('linkedin', const [HamIlan(kaynakIlanId: '1', baslik: 'Flutter Geliştirici')]);
      final ilanId = (await IlanDeposu(db, () => simdi).tumu()).single.id;
      final a = await taslak(ilanId: ilanId);
      await kuyruk().ekle(a);
      await bitir();
      final b = await taslak();
      expect(await kuyruk().denetle(b), contains('Bu adrese bu pozisyon için'));
      final c = await taslak(ilanId: ilanId, alici: 'baska@acme.io');
      expect(await kuyruk().denetle(c), contains('Bu ilana'));
    });

    test('aynı firmaya 90 gün dolmadan ikinci açık başvuru gönderilmez', () async {
      await ayarla();
      final a = await taslak(tur: 'acikBasvuru', firmaId: 3, pozisyon: 'Full Stack Developer');
      await kuyruk().ekle(a);
      await bitir();
      final b = await taslak(tur: 'acikBasvuru', firmaId: 3, alici: 'info@acme.io', pozisyon: 'Developer');
      expect(await kuyruk().denetle(b), contains('90 gün'));
      simdi = sabitZaman.add(const Duration(days: 91));
      expect(await kuyruk().denetle(b), isNull);
    });

    test('CV dosyası yoksa gönderilmez; "Ek yok" seçilirse eksiz gider', () async {
      await ayarla();
      cvVar = false;
      final a = await taslak();
      expect(await kuyruk().denetle(a), contains(r'CV dosyası bulunamadı: C:\cv\deniz-tr.pdf'));
      final b = await taslak(cvDili: '', alici: 'hr@beta.com.tr');
      expect(await kuyruk().ekle(b), isNull);
      await bitir();
      expect(gonderici.giden.single.ek, '');
      expect((await basvurular().tumu()).single.ek, '');
    });

    test('alıcısız ya da adresi bozuk taslak gönderilmez', () async {
      await ayarla();
      expect(await kuyruk().denetle(await taslak(alici: '')), contains('Alıcı yok'));
      expect(await kuyruk().denetle(await taslak(alici: 'ik@acme')), contains('geçerli değil'));
    });

    test('Gmail girişi reddedilirse sıra boşalır, taslaklar yerinde kalır', () async {
      await ayarla();
      gonderici.hata = const GonderimHatasi('Gmail girişi reddedildi', hesapHatasi: true);
      final a = await taslak();
      final b = await taslak(alici: 'hr@beta.com.tr', pozisyon: 'Backend Developer');
      await kuyruk().ekle(a);
      await kuyruk().ekle(b);
      await bitir();
      final d = k.read(gonderimKuyruguProvider);
      expect((d.hata, d.mesaj), (true, 'Gmail girişi reddedildi'));
      expect(await taslaklar().tumu(), hasLength(2));
      expect(await basvurular().tumu(), isEmpty);
    });

    test('sıradan çıkarılan ve durdurulan taslak gönderilmez', () async {
      await ayarla();
      final a = await taslak();
      final b = await taslak(alici: 'hr@beta.com.tr', pozisyon: 'Backend Developer');
      final c = await taslak(alici: 'ik@gama.io', pozisyon: 'Mobile Developer');
      kapi = Completer();
      await kuyruk().ekle(a);
      await kuyruk().ekle(b);
      await kuyruk().ekle(c);
      // İlki gitti; ikincisi beklemede.
      expect(k.read(gonderimKuyruguProvider).sira, [b, c]);
      kuyruk().cikar(b);
      kapi!.complete();
      await bitir();
      expect(gonderici.giden.map((m) => m.alici), ['ik@acme.io', 'ik@gama.io']);
      expect((await taslaklar().tumu()).single.id, b);

      kapi = Completer();
      await kuyruk().ekle(b);
      expect(k.read(gonderimKuyruguProvider).sira, [b]);
      kuyruk().durdur();
      kapi!.complete();
      await bitir();
      expect(gonderici.giden, hasLength(2));
      expect(k.read(gonderimKuyruguProvider).mesaj, contains('durduruldu'));
      expect((await taslaklar().tumu()).single.id, b);
    });

    test('hatırlatma: taslak "Re:" ile, eksiz; gönderilince başvuruya işlenir ve sınıra sayılır', () async {
      await ayarla();
      final bid = await basvurular().ekle(
        KariyerBasvurulariCompanion.insert(
          tur: 'ilan',
          yontem: 'eposta',
          pozisyon: const Value('Flutter Geliştirici'),
          firmaAdi: const Value('Acme Yazılım'),
          alici: const Value('ik@acme.io'),
          konu: const Value('Başvuru: Flutter Geliştirici – Deniz Yılmaz'),
          govde: const Value('Merhaba,\n\nFlutter Geliştirici ilanınız için yazıyorum. CV\'mi ekte bulabilirsiniz.\n\nSaygılarımla,'),
          tarih: sabitZaman.subtract(const Duration(days: 8)),
          durumTarihi: sabitZaman.subtract(const Duration(days: 8)),
          hatirlatmaTarihi: Value(sabitZaman.subtract(const Duration(days: 1))),
        ),
      );
      final (tid, mesaj) = await kuyruk().hatirlatmaTaslagi(bid);
      expect(mesaj, 'Hatırlatma taslağı hazırlandı.');
      final t = (await taslaklar().bul(tid!))!;
      expect((t.tur, t.konu, t.cvDili, t.dil, t.basvuruId), ('hatirlatma', 'Re: Başvuru: Flutter Geliştirici – Deniz Yılmaz', '', 'tr', bid));
      expect(t.govde, contains('pozisyonu için başvurumu iletmiştim'));
      expect((await kuyruk().hatirlatmaTaslagi(bid)).$1, tid);

      expect(await kuyruk().ekle(tid), isNull);
      await bitir();
      expect(gonderici.giden.single.konu, 'Re: Başvuru: Flutter Geliştirici – Deniz Yılmaz');
      expect(gonderici.giden.single.ek, '');
      final b = (await basvurular().tumu()).single;
      expect(b.hatirlatmaGonderildi, sabitZaman);
      expect(BasvuruKurallari.bugunGonderilen([b], sabitZaman), 1);
      expect(await taslaklar().tumu(), isEmpty);
      expect((await kuyruk().hatirlatmaTaslagi(bid)).$2, contains('zaten gönderildi'));
    });

    test('"Başvurdum": linkten başvuru kaydedilir, taslağın metni saklanır, ikinci kez kaydedilmez', () async {
      await IlanDeposu(db, () => simdi).kaydet('linkedin', const [
        HamIlan(kaynakIlanId: '1', baslik: 'Flutter Geliştirici', firma: 'Acme Yazılım', baglanti: 'https://acme.io/ilan'),
      ]);
      final ilanId = (await IlanDeposu(db, () => simdi).tumu()).single.id;
      final tid = await taslak(ilanId: ilanId, alici: '');
      final ilan = await IlanDeposu(db, () => simdi).bul(ilanId);
      final (id, mesaj) = await kuyruk().linktenBasvuruKaydet(ilan: ilan);
      expect(mesaj, contains('ön yazı'));
      final b = (await basvurular().bul(id!))!;
      expect((b.yontem, b.ilanId, b.baglanti, b.firmaAdi, b.hatirlatmaTarihi), ('link', ilanId, 'https://acme.io/ilan', 'Acme Yazılım', null));
      expect(b.govde, contains('Flutter ile mobil'));
      expect(await taslaklar().bul(tid), isNull);
      expect((await kuyruk().linktenBasvuruKaydet(ilan: ilan)).$1, isNull);
    });

    test('kendine deneme maili gönderen adrese, eksiz gider', () async {
      expect(await kuyruk().denemeGonder(), contains('Önce'));
      await ayarla();
      expect(await kuyruk().denemeGonder(), isNull);
      final m = gonderici.giden.single;
      expect((m.alici, m.gonderen, m.ek), (testGmail, testGmail, ''));
      gonderici.hata = const GonderimHatasi('Gmail girişi reddedildi', hesapHatasi: true);
      expect(await kuyruk().denemeGonder(), 'Gmail girişi reddedildi');
    });

    test('elle yazılan imza ve gönderen adı profilinkinin yerine geçer', () async {
      await ayarla();
      await k.read(gonderimAyarlariProvider.notifier).kaydet(eposta: testGmail, ad: 'D. Yılmaz', imza: 'D. Yılmaz\n0555', gunlukSinir: 15);
      await kuyruk().ekle(await taslak());
      await bitir();
      final m = gonderici.giden.single;
      expect(m.gonderenAdi, 'D. Yılmaz');
      expect(m.metin, endsWith('Saygılarımla,\n\nD. Yılmaz\n0555'));
    });
  });
}
