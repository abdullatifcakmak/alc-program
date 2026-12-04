import 'package:alc_program/core/veritabani/veritabani.dart';
import 'package:alc_program/features/kariyer/basvurular/basvuru_veri.dart';
import 'package:alc_program/features/kariyer/basvurular/gelen_kutusu.dart';
import 'package:alc_program/features/kariyer/basvurular/gonderim_ayarlari.dart';
import 'package:alc_program/features/kariyer/kariyer_ekrani.dart';
import 'package:alc_program/features/kariyer/ilanlar/ilan_veri.dart';
import 'package:alc_program/features/kariyer/ilanlar/kaynaklar/kaynak_temeli.dart';
import 'package:alc_program/features/kariyer/ilanlar/tarama.dart';
import 'package:alc_program/features/kariyer/taslaklar/taslak_veri.dart';
import 'package:alc_program/shared/alan.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'yardimci.dart';

const _ozet = '/modul/kariyer';
const _ilanlar = '/modul/kariyer?sekme=ilanlar';
const _taslaklar = '/modul/kariyer?sekme=taslaklar';
const _basvurular = '/modul/kariyer?sekme=basvurular';
const _ayarlar = '/modul/kariyer?sekme=ayarlar';

final _agYok = [httpIstemciProvider.overrideWithValue(MockClient((_) async => http.Response('', 404)))];
const _uzun = Size(1440, 1600);

Finder _alan(String etiket) =>
    find.descendant(of: find.ancestor(of: find.text(etiket), matching: find.byType(MetinAlani)), matching: find.byType(TextFormField));

/// En üstteki penceredeki yazı.
Finder _ust(String m) => find.descendant(of: find.byType(Dialog).last, matching: find.text(m));

Future<void> _ilan(Veritabani db) => IlanDeposu(db, () => sabitZaman).kaydet('linkedin', const [
  HamIlan(
    kaynakIlanId: '1',
    baslik: 'Flutter Geliştirici',
    firma: 'Acme Yazılım',
    baglanti: 'https://acme.io/ilan',
    aciklama: 'Ekibimize Flutter ve NestJS bilen, yeni mezun bir yazılım geliştirici arıyoruz.',
  ),
]);

Future<int> _taslak(Veritabani db, {String alici = 'ik@acme.io'}) async {
  final ilanId = (await IlanDeposu(db, () => sabitZaman).tumu()).single.id;
  return TaslakDeposu(db, () => sabitZaman).ekle(
    KariyerTaslaklariCompanion.insert(
      tur: 'ilan',
      ilanId: Value(ilanId),
      pozisyon: const Value('Flutter Geliştirici'),
      firmaAdi: const Value('Acme Yazılım'),
      alici: Value(alici),
      konu: const Value('Başvuru: Flutter Geliştirici – Deniz Yılmaz'),
      govde: const Value('Merhaba,\n\nFlutter ile mobil uygulamalar geliştiriyorum; ekibinize katılmak isterim.\n\nSaygılarımla,'),
      ureten: const Value('sablon'),
      olusturma: DateTime(0),
      guncelleme: DateTime(0),
    ),
  );
}

/// Sekiz gün önce gönderilmiş, cevap gelmemiş başvuru ve linkten yapılmış bir başvuru.
Future<void> _basvuruVerisi(Veritabani db) async {
  final once = sabitZaman.subtract(const Duration(days: 8));
  final depo = BasvuruDeposu(db, () => sabitZaman);
  await depo.ekle(
    KariyerBasvurulariCompanion.insert(
      tur: 'ilan',
      yontem: 'eposta',
      pozisyon: const Value('Backend Developer'),
      firmaAdi: const Value('Beta Bilişim'),
      alici: const Value('ik@beta.com.tr'),
      konu: const Value('Başvuru: Backend Developer – Deniz Yılmaz'),
      govde: const Value('Merhaba,\n\nBackend Developer ilanınız için yazıyorum. CV\'mi ekte bulabilirsiniz.\n\nSaygılarımla,'),
      ek: const Value('deniz-tr.pdf'),
      tarih: once,
      durumTarihi: once,
      hatirlatmaTarihi: Value(once.add(const Duration(days: 7))),
    ),
  );
  await depo.ekle(
    KariyerBasvurulariCompanion.insert(
      tur: 'ilan',
      yontem: 'link',
      pozisyon: const Value('Mobile Developer'),
      firmaAdi: const Value('Gama'),
      tarih: sabitZaman.subtract(const Duration(days: 2)),
      durumTarihi: sabitZaman.subtract(const Duration(days: 2)),
    ),
  );
}

void main() {
  testWidgets('Ayarlar → Gönderim: Gmail hesabı girilir, şifre korumalı depoya yazılır, deneme maili gider', (t) async {
    final anahtarlar = BellekAnahtarDeposu();
    final g = SahteGonderici();
    await uygulamayiAc(t, konum: _ayarlar, ek: _agYok, anahtarlar: anahtarlar, gonderici: g, boyut: const Size(1440, 3200));

    expect(find.text('Gönderim'), findsOneWidget);
    expect(find.text('Girilmedi'), findsOneWidget);
    expect(find.text('15 mail · bugün 0 gönderildi'), findsOneWidget);
    expect(find.text('Deniz Yılmaz\nhttps://github.com/ornek\n(Profil\'deki bilgilerden)'), findsOneWidget);

    await t.tap(find.text('Düzenle'));
    await t.pumpAndSettle();
    await t.tap(find.text('Kaydet'));
    await t.pumpAndSettle();
    expect(find.text('E-posta adresi gerekli.'), findsOneWidget);
    expect(find.text('Uygulama şifresi gerekli.'), findsOneWidget);

    await t.enterText(_alan('Gmail adresi'), testGmail);
    await t.enterText(_alan('Uygulama şifresi'), 'abcd efgh ijkl mnop');
    await t.enterText(_alan('Günlük sınır'), '10');
    await t.tap(find.text('Kaydet'));
    await t.pumpAndSettle();

    expect(find.text('Gönderim ayarları kaydedildi.'), findsOneWidget);
    expect(find.text(testGmail), findsOneWidget);
    expect(find.text('Kayıtlı (Windows\'un korumalı deposunda)'), findsOneWidget);
    expect(find.text('10 mail · bugün 0 gönderildi'), findsOneWidget);
    expect(anahtarlar.degerler[gmailSifresi], 'abcdefghijklmnop');

    await t.tap(find.text('Kendine deneme maili gönder'));
    await t.pumpAndSettle();
    expect(g.giden.single.alici, testGmail);
    expect(find.text('Deneme maili gönderildi; gelen kutunu kontrol et.'), findsOneWidget);
  });

  testWidgets('taslak onaylanınca gönderilir; taslak kalkar, Başvurularım\'da görünür', (t) async {
    final anahtarlar = BellekAnahtarDeposu();
    final g = SahteGonderici();
    final u = await uygulamayiAc(
      t,
      konum: _taslaklar,
      ek: _agYok,
      anahtarlar: anahtarlar,
      gonderici: g,
      boyut: _uzun,
      hazirla: (db) async {
        await gonderimiAyarla(db, anahtarlar);
        await _ilan(db);
        await _taslak(db);
      },
    );

    await t.tap(find.text('Başvuru: Flutter Geliştirici – Deniz Yılmaz'));
    await t.pumpAndSettle();
    await t.tap(find.text('Gönder'));
    await t.pumpAndSettle();

    expect(find.text('Mail gönderilsin mi?'), findsOneWidget);
    expect(_ust('Deniz Yılmaz <$testGmail>'), findsOneWidget);
    expect(_ust('ik@acme.io'), findsOneWidget);
    expect(_ust('deniz-tr.pdf'), findsOneWidget);
    expect(find.textContaining('Bugün 0/15'), findsOneWidget);
    await t.tap(_ust('Gönder'));
    await t.pumpAndSettle();

    expect(g.giden.single.konu, 'Başvuru: Flutter Geliştirici – Deniz Yılmaz');
    expect(find.text('Henüz taslak yok'), findsOneWidget);
    expect(find.text('"Başvuru: Flutter Geliştirici – Deniz Yılmaz" gönderildi.'), findsOneWidget);

    await u.git(t, _basvurular);
    expect(find.text('Flutter Geliştirici'), findsOneWidget);
    expect(find.text('Gönderildi'), findsOneWidget);
    expect(find.text('deniz-tr.pdf'), findsOneWidget);

    await u.git(t, _ilanlar);
    expect(find.text('Başvuruldu · Gönderildi'), findsOneWidget);
  });

  testWidgets('Gmail ayarlanmamışsa gönderilmez, nedeni söylenir', (t) async {
    final g = SahteGonderici();
    await uygulamayiAc(
      t,
      konum: _taslaklar,
      ek: _agYok,
      gonderici: g,
      boyut: _uzun,
      hazirla: (db) async {
        await _ilan(db);
        await _taslak(db);
      },
    );
    await t.tap(find.text('Başvuru: Flutter Geliştirici – Deniz Yılmaz'));
    await t.pumpAndSettle();
    expect(find.textContaining('Göndermek için önce Ayarlar → Gönderim'), findsOneWidget);
    await t.tap(find.text('Gönder'));
    await t.pumpAndSettle();
    expect(find.text('Gönderilemez'), findsOneWidget);
    expect(find.descendant(of: find.byType(Dialog).last, matching: find.textContaining('Gmail adresini ve uygulama şifresini gir')), findsOneWidget);
    expect(g.giden, isEmpty);
  });

  testWidgets('alıcısız taslakta "Başvurdum": linkten başvuru kaydedilir, taslak kalkar', (t) async {
    final u = await uygulamayiAc(
      t,
      konum: _taslaklar,
      ek: _agYok,
      boyut: _uzun,
      hazirla: (db) async {
        await _ilan(db);
        await _taslak(db, alici: '');
      },
    );
    await t.tap(find.text('Başvuru: Flutter Geliştirici – Deniz Yılmaz'));
    await t.pumpAndSettle();
    expect(find.text('Gönder'), findsNothing);
    await t.tap(find.text('Başvurdum'));
    await t.pumpAndSettle();
    await t.tap(_ust('Başvurdum'));
    await t.pumpAndSettle();

    expect(find.text('Başvuru kaydedildi; taslağın metni ön yazı olarak saklandı.'), findsOneWidget);
    expect(find.text('Henüz taslak yok'), findsOneWidget);
    final b = (await BasvuruDeposu(u.db, () => sabitZaman).tumu()).single;
    expect((b.yontem, b.baglanti), ('link', 'https://acme.io/ilan'));
  });

  testWidgets('ilan ayrıntısında "Başvurdum": ilan başvuruldu olarak işaretlenir', (t) async {
    await uygulamayiAc(t, konum: _ilanlar, ek: _agYok, boyut: _uzun, hazirla: _ilan);
    await t.tap(find.text('Flutter Geliştirici'));
    await t.pumpAndSettle();
    await t.tap(find.text('Başvurdum'));
    await t.pumpAndSettle();
    await t.tap(_ust('Başvurdum'));
    await t.pumpAndSettle();

    expect(find.text('Başvuruyu aç'), findsOneWidget);
    expect(find.text('Taslak hazırla'), findsNothing);
    expect(find.textContaining('Başvuruldu: 2 Aralık 2026 · linkten'), findsOneWidget);
    await t.tap(find.text('Başvuruyu aç'));
    await t.pumpAndSettle();
    expect(_ust('Linkten başvuruldu · 2 Aralık 2026 20:00'), findsOneWidget);
  });

  testWidgets('Başvurularım: süzgeç, durum değişikliği, not', (t) async {
    final u = await uygulamayiAc(t, konum: _basvurular, ek: _agYok, boyut: _uzun, hazirla: _basvuruVerisi);

    expect(find.text('Tümü (2)'), findsOneWidget);
    expect(find.text('Hatırlatma zamanı (1)'), findsOneWidget);
    expect(find.text('Hatırlatma zamanı'), findsOneWidget);
    expect(find.text('Linkten'), findsOneWidget);

    await t.tap(find.text('Backend Developer'));
    await t.pumpAndSettle();
    expect(find.textContaining('cevap gelmedi: kısa bir hatırlatma maili'), findsOneWidget);
    await t.tap(_ust('Görüşme'));
    await t.pumpAndSettle();
    expect(find.text('Cevap geldiği için hatırlatma önerilmez.'), findsOneWidget);
    await t.enterText(_alan('Not'), 'Teknik görüşme 10 Aralık.');
    await t.pump();
    await t.tap(find.text('Notu kaydet'));
    await t.pumpAndSettle();
    await t.tap(_ust('Kapat'));
    await t.pumpAndSettle();

    final b = (await BasvuruDeposu(u.db, () => sabitZaman).tumu()).firstWhere((b) => b.pozisyon == 'Backend Developer');
    expect((b.durum, b.notlar, b.durumTarihi), ('gorusme', 'Teknik görüşme 10 Aralık.', sabitZaman));

    expect(find.text('Hatırlatma zamanı (1)'), findsNothing);
    await t.tap(find.text('Görüşme (1)'));
    await t.pumpAndSettle();
    expect(find.text('Backend Developer'), findsOneWidget);
    expect(find.text('Mobile Developer'), findsNothing);
    expect(find.text('Not var'), findsOneWidget);
  });

  testWidgets('cevap gelmeyen başvuruya hatırlatma taslağı hazırlanır', (t) async {
    final u = await uygulamayiAc(t, konum: _basvurular, ek: _agYok, boyut: _uzun, hazirla: _basvuruVerisi);
    await t.tap(find.text('Backend Developer'));
    await t.pumpAndSettle();
    await t.tap(find.text('Hatırlatma taslağı'));
    await t.pumpAndSettle();

    expect(find.text('Hatırlatma taslağı hazırlandı.'), findsOneWidget);
    expect(_ust('Hatırlatma taslağı'), findsOneWidget);
    expect(find.text('Re: Başvuru: Backend Developer – Deniz Yılmaz'), findsOneWidget);
    expect(_ust('Yeniden yaz'), findsNothing);
    final s = (await TaslakDeposu(u.db, () => sabitZaman).tumu()).single;
    expect((s.tur, s.alici, s.cvDili), ('hatirlatma', 'ik@beta.com.tr', ''));
    await t.tap(_ust('Kapat'));
    await t.pumpAndSettle();
    expect(find.text('Hatırlatma taslağını aç'), findsOneWidget);
  });

  testWidgets('Özet: sayılar, uyarılar, hatırlatmalar ve bugünün ilanları; sayaç sekmeye götürür', (t) async {
    final u = await uygulamayiAc(
      t,
      konum: _ozet,
      ek: _agYok,
      boyut: _uzun,
      hazirla: (db) async {
        await _ilan(db);
        await _taslak(db);
        await _basvuruVerisi(db);
      },
    );

    expect(find.text('Bugün bulunan ilan'), findsOneWidget);
    expect(find.text('0/15'), findsOneWidget);
    expect(find.textContaining('Gönderim ayarlanmadı'), findsOneWidget);
    expect(find.text('Hatırlatma zamanı gelenler'), findsOneWidget);
    expect(find.text('Backend Developer'), findsOneWidget);
    expect(find.text('Bugünün en uygun ilanları'), findsOneWidget);
    expect(find.text('Flutter Geliştirici'), findsOneWidget);
    expect(find.text('Onay bekleyen taslaklar'), findsOneWidget);
    expect(find.text('Başvuru: Flutter Geliştirici – Deniz Yılmaz'), findsOneWidget);

    await t.tap(find.text('Onay bekleyen taslak'));
    await t.pumpAndSettle();
    expect(u.konum, _taslaklar);
  });

  /// Backend Developer başvurusuna (ilk kayıt) görülmemiş bir cevap.
  Future<void> cevapli(Veritabani db) async {
    await _basvuruVerisi(db);
    final b = (await BasvuruDeposu(db, () => sabitZaman).tumu()).firstWhere((b) => b.pozisyon == 'Backend Developer');
    await CevapDeposu(db).ekle(
      KariyerCevaplariCompanion.insert(
        basvuruId: b.id,
        kimden: 'ayse@beta.com.tr',
        kimdenAdi: const Value('Ayşe Kaya'),
        konu: const Value('Re: Başvuru: Backend Developer – Deniz Yılmaz'),
        tarih: sabitZaman.subtract(const Duration(hours: 3)),
        mesajKimligi: '<c1@beta.com.tr>',
        eslesme: 'alanAdi',
        bulunma: sabitZaman,
      ),
    );
  }

  Finder sekmeRozeti(String m) => find.descendant(of: find.byType(KariyerSekmeCubugu), matching: find.text(m));

  testWidgets('gelen cevap: sekmede rozet, kartta "Yeni cevap", ayrıntıda cevap; açılınca görülmüş olur', (t) async {
    final u = await uygulamayiAc(t, konum: _basvurular, ek: _agYok, boyut: _uzun, hazirla: cevapli);

    expect(sekmeRozeti('1'), findsOneWidget);
    expect(find.text('Yeni cevap (1)'), findsOneWidget);
    expect(find.text('Yeni cevap'), findsOneWidget);

    await t.tap(find.text('Backend Developer'));
    await t.pumpAndSettle();
    expect(find.text('GELEN CEVAPLAR'), findsOneWidget);
    expect(_ust('Re: Başvuru: Backend Developer – Deniz Yılmaz'), findsOneWidget);
    expect(find.textContaining('Ayşe Kaya <ayse@beta.com.tr>'), findsOneWidget);
    expect(find.textContaining('Aynı firmanın adresinden'), findsOneWidget);
    await t.tap(_ust('Kapat'));
    await t.pumpAndSettle();

    expect(sekmeRozeti('1'), findsNothing);
    expect(find.text('1 cevap'), findsOneWidget);
    expect((await CevapDeposu(u.db).tumu()).single.goruldu, isTrue);
  });

  testWidgets('"Şimdi kontrol et": gelen kutusu okunur, cevap başvuruya bağlanır', (t) async {
    final anahtarlar = BellekAnahtarDeposu();
    final kutu = SahteGelenKutusu()
      ..mailler = [
        GelenMail(uid: 9, kimden: 'ik@beta.com.tr', konu: 'Görüşme daveti', tarih: sabitZaman.subtract(const Duration(hours: 1)), mesajKimligi: '<g@beta.com.tr>'),
      ];
    await uygulamayiAc(
      t,
      konum: _basvurular,
      ek: _agYok,
      boyut: _uzun,
      anahtarlar: anahtarlar,
      gelenKutusu: kutu,
      hazirla: (db) async {
        await gonderimiAyarla(db, anahtarlar);
        await _basvuruVerisi(db);
      },
    );
    expect(find.text('Gelen kutusu henüz kontrol edilmedi.'), findsOneWidget);
    await t.tap(find.text('Şimdi kontrol et'));
    await t.pumpAndSettle();

    expect(find.text('1 yeni cevap bulundu.'), findsOneWidget);
    expect(find.textContaining('kontrol edildi · 1 yeni cevap'), findsOneWidget);
    expect(find.text('Cevap geldi'), findsOneWidget);
    expect(sekmeRozeti('1'), findsOneWidget);
  });

  testWidgets('yeni cevap Özet\'te ve ana sayfa kartında görünür', (t) async {
    final u = await uygulamayiAc(t, konum: _ozet, ek: _agYok, boyut: _uzun, hazirla: cevapli);
    expect(find.text('Yeni cevaplar'), findsOneWidget);
    expect(find.text('Backend Developer · Beta Bilişim'), findsOneWidget);
    await u.git(t, '/');
    expect(find.text('1 yeni cevap'), findsOneWidget);
  });

  testWidgets('Ayarlar: gelen kutusu izleme kapatılır', (t) async {
    final anahtarlar = BellekAnahtarDeposu();
    final u = await uygulamayiAc(
      t,
      konum: _ayarlar,
      ek: _agYok,
      anahtarlar: anahtarlar,
      boyut: const Size(1440, 3200),
      hazirla: (db) => gonderimiAyarla(db, anahtarlar),
    );
    final anahtar = find.descendant(
      of: find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'Gelen kutusunu izle'),
      matching: find.byType(Switch),
    );
    expect(t.widget<Switch>(anahtar).value, isTrue);
    await t.tap(anahtar);
    await t.pumpAndSettle();
    expect(t.widget<Switch>(anahtar).value, isFalse);
    expect(await u.db.ayarOku('kariyer.gonderim.gelen_kutusunu_izle'), '0');
    expect(find.textContaining('otomatik kontrol kapalı'), findsNothing);
  });
}
