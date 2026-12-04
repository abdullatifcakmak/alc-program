import 'package:alc_program/core/saat.dart';
import 'package:alc_program/core/veritabani/veritabani.dart';
import 'package:alc_program/core/veritabani/veritabani_saglayici.dart';
import 'package:alc_program/features/kariyer/basvurular/basvuru_veri.dart';
import 'package:alc_program/features/kariyer/basvurular/gelen_kutusu.dart';
import 'package:alc_program/features/kariyer/basvurular/gelen_kutusu_bilesenleri.dart';
import 'package:alc_program/features/kariyer/basvurular/gonderim_ayarlari.dart';
import 'package:alc_program/features/kariyer/taslaklar/yazi_ayarlari.dart';
import 'package:alc_program/features/kariyer/veri/kariyer_tablolari.dart';
import 'package:alc_program/main.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'yardimci.dart';

Basvuru _b({
  int id = 1,
  String yontem = 'eposta',
  String alici = 'ik@acme.io',
  String konu = 'Başvuru: Flutter Geliştirici – Deniz Yılmaz',
  required DateTime tarih,
}) => Basvuru(
  id: id,
  tur: 'ilan',
  yontem: yontem,
  pozisyon: 'Flutter Geliştirici',
  firmaAdi: 'Acme',
  baglanti: '',
  alici: alici,
  konu: konu,
  govde: '',
  ek: '',
  mesajKimligi: '',
  durum: 'gonderildi',
  notlar: '',
  tarih: tarih,
  durumTarihi: tarih,
);

GelenMail _m(String kimden, {String konu = 'Merhaba', required DateTime tarih, int uid = 1, String kimlik = ''}) =>
    GelenMail(uid: uid, kimden: kimden, konu: konu, tarih: tarih, mesajKimligi: kimlik);

void main() {
  setUpAll(turkceyiHazirla);
  final gonderim = sabitZaman.subtract(const Duration(days: 3));
  final sonra = sabitZaman.subtract(const Duration(days: 1));

  group('eşleştirme', () {
    test('konu kökü: Re, Ynt, Fwd önekleri ve büyük-küçük harf atılır', () {
      expect(CevapEslestirici.konuKoku('Re: YNT: Başvuru: Flutter  Geliştirici'), 'başvuru: flutter geliştirici');
      expect(CevapEslestirici.konuKoku('AW: Fwd: Application: Backend'), 'application: backend');
      expect(CevapEslestirici.konuKoku('Başvuru: X'), 'başvuru: x');
    });

    test('başvurulan adresten gelen mail o başvuruya bağlanır', () {
      final l = [_b(tarih: gonderim), _b(id: 2, alici: 'hr@beta.com.tr', tarih: gonderim)];
      final e = CevapEslestirici.eslestir(l, _m('IK@acme.io', tarih: sonra), kendiAdresim: testGmail);
      expect((e?.$1.id, e?.$2), (1, CevapEslesmesi.adres));
    });

    test('aynı firmanın başka adresinden (alt alan adı dahil) gelen mail bağlanır; ücretsiz servisler hariç', () {
      final l = [_b(tarih: gonderim), _b(id: 2, alici: 'kariyer@firma.com.tr', tarih: gonderim)];
      expect(CevapEslestirici.eslestir(l, _m('ayse@acme.io', tarih: sonra), kendiAdresim: testGmail)?.$2, CevapEslesmesi.alanAdi);
      expect(CevapEslestirici.eslestir(l, _m('ik@mail.firma.com.tr', tarih: sonra), kendiAdresim: testGmail)?.$1.id, 2);
      final gmail = [_b(alici: 'firma.ik@gmail.com', tarih: gonderim)];
      expect(CevapEslestirici.eslestir(gmail, _m('baska@gmail.com', tarih: sonra), kendiAdresim: testGmail), isNull);
    });

    test('aynı firmaya iki başvuru varsa konusu uyan seçilir, yoksa en yenisi', () {
      final l = [
        _b(id: 1, konu: 'Başvuru: Flutter Geliştirici – Deniz Yılmaz', tarih: gonderim),
        _b(id: 2, alici: 'hr@acme.io', konu: 'Başvuru: Backend – Deniz Yılmaz', tarih: gonderim.add(const Duration(hours: 1))),
      ];
      expect(
        CevapEslestirici.eslestir(l, _m('ayse@acme.io', konu: 'Re: Başvuru: Flutter Geliştirici – Deniz Yılmaz', tarih: sonra), kendiAdresim: testGmail)?.$1.id,
        1,
      );
      expect(CevapEslestirici.eslestir(l, _m('ayse@acme.io', konu: 'Görüşme', tarih: sonra), kendiAdresim: testGmail)?.$1.id, 2);
    });

    test('başka adresten gelen "Re: <konu>" konuyla bağlanır; öneki olmayan aynı konu bağlanmaz', () {
      final l = [_b(tarih: gonderim)];
      expect(
        CevapEslestirici.eslestir(l, _m('ik.ekibi@gmail.com', konu: 'Ynt: Başvuru: Flutter Geliştirici – Deniz Yılmaz', tarih: sonra), kendiAdresim: testGmail)?.$2,
        CevapEslesmesi.konu,
      );
      expect(
        CevapEslestirici.eslestir(l, _m('ik.ekibi@gmail.com', konu: 'Başvuru: Flutter Geliştirici – Deniz Yılmaz', tarih: sonra), kendiAdresim: testGmail),
        isNull,
      );
    });

    test('kendi adresim, sistem adresleri, başvurudan önceki mail ve linkten başvuru bağlanmaz', () {
      final l = [_b(tarih: gonderim), _b(id: 2, yontem: 'link', alici: '', tarih: gonderim)];
      expect(CevapEslestirici.eslestir(l, _m(testGmail, konu: 'Re: Başvuru: Flutter Geliştirici – Deniz Yılmaz', tarih: sonra), kendiAdresim: testGmail), isNull);
      expect(CevapEslestirici.eslestir(l, _m('mailer-daemon@googlemail.com', tarih: sonra), kendiAdresim: testGmail), isNull);
      expect(CevapEslestirici.eslestir(l, _m('noreply@acme.io', tarih: sonra), kendiAdresim: testGmail), isNull);
      expect(CevapEslestirici.eslestir(l, _m('ik@acme.io', tarih: gonderim.subtract(const Duration(days: 1))), kendiAdresim: testGmail), isNull);
    });

    test('Gmail bağlantısı hesabı seçer ve mail kimliğiyle arar; kimliksizde bağlantı yok', () {
      expect(
        gmailAdresi('deniz@example.com', '<abc.123@mail.acme.io>'),
        'https://mail.google.com/mail/?authuser=deniz%40example.com#search/rfc822msgid%3Aabc.123%40mail.acme.io',
      );
      expect(gmailAdresi('deniz@example.com', 'uid:5:1'), isNull);
    });

    test('ana sayfa özeti: yeni cevap ve yeni ilan', () {
      expect(kariyerOzeti(0, null), isNull);
      expect(kariyerOzeti(2, null), '2 yeni cevap');
      expect(kariyerOzeti(1, '12 yeni ilan'), '1 yeni cevap · 12 yeni ilan');
    });
  });

  group('izleyici', () {
    late Veritabani db;
    late ProviderContainer k;
    late BellekAnahtarDeposu anahtarlar;
    late SahteGelenKutusu kutu;

    setUp(() async {
      db = testVeritabani();
      await ornekProfiliYaz(db);
      anahtarlar = BellekAnahtarDeposu();
      kutu = SahteGelenKutusu();
      k = ProviderContainer(
        overrides: [
          veritabaniProvider.overrideWithValue(db),
          saatProvider.overrideWithValue(() => sabitZaman),
          anahtarDeposuProvider.overrideWithValue(anahtarlar),
          gelenKutusuProvider.overrideWithValue(kutu),
        ],
      );
      k.listen(gelenKutusuIzleyiciProvider, (_, _) {});
      k.listen(gonderimAyarlariProvider, (_, _) {});
      addTearDown(() async {
        k.dispose();
        await db.close();
      });
    });

    GelenKutusuIzleyici izleyici() => k.read(gelenKutusuIzleyiciProvider.notifier);
    BasvuruDeposu basvurular() => BasvuruDeposu(db, () => sabitZaman);

    Future<void> ayarla() async {
      await gonderimiAyarla(db, anahtarlar);
      k.invalidate(gonderimAyarlariProvider);
      await k.read(gonderimAyarlariProvider.future);
    }

    Future<int> basvuru({String alici = 'ik@acme.io', DateTime? tarih, String durum = 'gonderildi', String yontem = 'eposta'}) =>
        basvurular().ekle(
          KariyerBasvurulariCompanion.insert(
            tur: 'ilan',
            yontem: yontem,
            pozisyon: const Value('Flutter Geliştirici'),
            alici: Value(alici),
            konu: const Value('Başvuru: Flutter Geliştirici – Deniz Yılmaz'),
            durum: Value(durum),
            tarih: tarih ?? gonderim,
            durumTarihi: tarih ?? gonderim,
          ),
        );

    test('Gmail ayarlı değilse elle kontrol nedenini söyler, otomatik kontrol sessizce geçer', () async {
      expect(await izleyici().kontrolEt(otomatik: true), isNull);
      expect(k.read(gelenKutusuIzleyiciProvider).hata, isEmpty);
      expect(await izleyici().kontrolEt(), isNull);
      expect(k.read(gelenKutusuIzleyiciProvider).hata, contains('Gmail adresini'));
      expect(kutu.istekler, isEmpty);
    });

    test('son 90 günde e-postayla başvuru yoksa gelen kutusu açılmaz', () async {
      await ayarla();
      await basvuru(yontem: 'link', alici: '');
      await basvuru(tarih: sabitZaman.subtract(const Duration(days: 100)));
      expect(await izleyici().kontrolEt(), 0);
      expect(kutu.istekler, isEmpty);
      expect(k.read(gelenKutusuIzleyiciProvider).sonKontrol, sabitZaman);
    });

    test('cevap bulunur: kaydedilir, başvuru "Cevap geldi" olur; ikinci kontrolde tekrar kaydedilmez, kaldığı yerden devam eder', () async {
      await ayarla();
      final id = await basvuru();
      kutu.mailler = [
        _m('ayse@acme.io', konu: 'Re: Başvuru', tarih: sonra, uid: 41, kimlik: '<a1@acme.io>'),
        _m('bulten@haber.com', tarih: sonra, uid: 42),
      ];
      expect(await izleyici().kontrolEt(), 1);
      expect(kutu.istekler.single.since, DateTime(2026, 11, 29));
      expect(kutu.istekler.single.sonUid, isNull);

      final c = (await CevapDeposu(db).tumu()).single;
      expect((c.basvuruId, c.kimden, c.eslesme, c.goruldu, c.durumuDegistirdi, c.mesajKimligi), (id, 'ayse@acme.io', 'alanAdi', false, true, '<a1@acme.io>'));
      final b = (await basvurular().bul(id))!;
      expect((b.durum, b.durumTarihi), ('cevapGeldi', sonra));
      expect(k.read(gelenKutusuIzleyiciProvider).sonBulunan, 1);

      expect(await izleyici().kontrolEt(), 0);
      expect((kutu.istekler.last.uidGecerliligi, kutu.istekler.last.sonUid), (7, 42));
      expect(await CevapDeposu(db).tumu(), hasLength(1));
    });

    test('elle değiştirilmiş durum korunur; cevap yine kaydedilir', () async {
      await ayarla();
      final id = await basvuru(durum: 'gorusme');
      kutu.mailler = [_m('ik@acme.io', tarih: sonra, uid: 3, kimlik: '<x@acme.io>')];
      expect(await izleyici().kontrolEt(), 1);
      expect((await basvurular().bul(id))!.durum, 'gorusme');
      expect((await CevapDeposu(db).tumu()).single.durumuDegistirdi, isFalse);
    });

    test('yanlış eşleşme ayrılınca durum "Gönderildi"ye döner', () async {
      await ayarla();
      final id = await basvuru();
      kutu.mailler = [_m('ik@acme.io', tarih: sonra, uid: 3, kimlik: '<x@acme.io>')];
      await izleyici().kontrolEt();
      await izleyici().yanlisEslesme((await CevapDeposu(db).tumu()).single);
      expect(await CevapDeposu(db).tumu(), isEmpty);
      final b = (await basvurular().bul(id))!;
      expect((b.durum, b.durumTarihi), ('gonderildi', gonderim));
    });

    test('başvuru silinince cevapları da silinir', () async {
      await ayarla();
      final id = await basvuru();
      kutu.mailler = [_m('ik@acme.io', tarih: sonra, uid: 3, kimlik: '<x@acme.io>')];
      await izleyici().kontrolEt();
      await basvurular().sil(id);
      expect(await CevapDeposu(db).tumu(), isEmpty);
    });

    test('Gmail hatası durumda gösterilir; izleme kapalıysa otomatik kontrol yapılmaz', () async {
      await ayarla();
      await basvuru();
      kutu.hata = const GelenKutusuHatasi('Gmail girişi reddedildi');
      expect(await izleyici().kontrolEt(), isNull);
      expect(k.read(gelenKutusuIzleyiciProvider).hata, 'Gmail girişi reddedildi');

      await k.read(gonderimAyarlariProvider.notifier).gelenKutusunuIzle(false);
      kutu.istekler.clear();
      expect(await izleyici().kontrolEt(otomatik: true), isNull);
      expect(kutu.istekler, isEmpty);
      kutu.hata = null;
      expect(await izleyici().kontrolEt(), 0);
      expect(kutu.istekler, hasLength(1));
    });
  });
}
