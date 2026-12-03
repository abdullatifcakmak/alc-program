import 'package:alc_program/core/veritabani/veritabani.dart';
import 'package:alc_program/features/kariyer/firmalar/firma_rehberleri.dart';
import 'package:alc_program/features/kariyer/ilanlar/ilan_veri.dart';
import 'package:alc_program/features/kariyer/ilanlar/kaynaklar/kaynak_temeli.dart';
import 'package:alc_program/features/kariyer/ilanlar/kaynaklar/kaynaklar.dart';
import 'package:alc_program/features/kariyer/ilanlar/tarama.dart';
import 'package:alc_program/shared/alan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'yardimci.dart';

const _ilanlar = '/modul/kariyer?sekme=ilanlar';

/// Üç örnek ilan: biri profile çok uygun, biri orta, biri yerinde ve uzak.
Future<void> _ilanlariYaz(Veritabani db) async {
  final depo = IlanDeposu(db, () => sabitZaman.subtract(const Duration(hours: 2)));
  await depo.kaydet('remotive', const [
    HamIlan(
      kaynakIlanId: '1',
      baslik: 'Junior Flutter Developer',
      firma: 'Örnek Uygulama',
      konum: 'Worldwide',
      calismaSekli: 'uzaktan',
      baglanti: 'https://remotive.com/1',
      aciklama: 'Flutter, NestJS ve PostgreSQL. Başvuru: jobs@acme.io',
    ),
    HamIlan(
      kaynakIlanId: '2',
      baslik: 'Senior Go Engineer',
      firma: 'Gamma',
      calismaSekli: 'uzaktan',
      baglanti: 'https://remotive.com/2',
      aciklama: 'Go, Kubernetes, Kafka. 6+ years of experience.',
    ),
  ]);
  await depo.kaydet('linkedin', const [
    HamIlan(
      kaynakIlanId: '3',
      baslik: 'Laravel Geliştirici',
      firma: 'Delta',
      konum: 'Ankara',
      calismaSekli: 'yerinde',
      baglanti: 'https://www.linkedin.com/jobs/view/3/',
    ),
  ]);
}

Finder _kart(String baslik) => find.ancestor(of: find.text(baslik), matching: find.byWidgetPredicate((w) => w.runtimeType.toString() == 'IlanKarti'));

Future<List<Ilan>> _tumu(AcikUygulama u) => IlanDeposu(u.db, () => sabitZaman).tumu();

void main() {
  testWidgets('ilan yokken boş durum ve "Şimdi tara" görünür', (t) async {
    await uygulamayiAc(t, konum: _ilanlar);
    expect(find.text('Henüz ilan yok'), findsOneWidget);
    expect(find.text('Şimdi tara'), findsOneWidget);
  });

  testWidgets('ilanlar puana göre sıralı; puan, neden, kaynak ve "Yeni" görünür', (t) async {
    await uygulamayiAc(t, konum: _ilanlar, hazirla: _ilanlariYaz);

    expect(find.text('3 ilan'), findsOneWidget);
    final ust = t.getTopLeft(find.text('Junior Flutter Developer')).dy;
    final alt = t.getTopLeft(find.text('Senior Go Engineer')).dy;
    expect(ust, lessThan(alt));
    expect(find.descendant(of: _kart('Junior Flutter Developer'), matching: find.textContaining('Flutter, NestJS, PostgreSQL eşleşti')), findsOneWidget);
    expect(find.descendant(of: _kart('Junior Flutter Developer'), matching: find.text('E-posta var')), findsOneWidget);
    expect(find.descendant(of: _kart('Laravel Geliştirici'), matching: find.text('LinkedIn')), findsOneWidget);
    expect(find.text('Yeni'), findsNWidgets(3));
  });

  testWidgets('süzgeçler: arama, çalışma şekli, kaynak ve temizle', (t) async {
    await uygulamayiAc(t, konum: _ilanlar, hazirla: _ilanlariYaz);

    await t.enterText(find.byType(TextField).first, 'kafka');
    await t.pumpAndSettle();
    expect(find.text('1 ilan'), findsOneWidget);
    expect(find.text('Senior Go Engineer'), findsOneWidget);

    await t.tap(find.text('Süzgeci temizle'));
    await t.pumpAndSettle();
    expect(find.text('3 ilan'), findsOneWidget);

    await t.tap(find.widgetWithText(SecimCipi, 'Yerinde'));
    await t.pumpAndSettle();
    expect(find.text('1 ilan'), findsOneWidget);
    expect(find.text('Laravel Geliştirici'), findsOneWidget);
    await t.tap(find.text('Süzgeci temizle'));
    await t.pumpAndSettle();

    await t.tap(find.text('Kaynak: '));
    await t.pumpAndSettle();
    await t.tap(find.text('Remotive').last);
    await t.pumpAndSettle();
    expect(find.text('2 ilan'), findsOneWidget);
    expect(find.text('Laravel Geliştirici'), findsNothing);
  });

  testWidgets('gizlenen ilan listeden çıkar, "Geri al" ve "Gizlenenler" ile görünür', (t) async {
    final u = await uygulamayiAc(t, konum: _ilanlar, hazirla: _ilanlariYaz);

    await t.tap(find.descendant(of: _kart('Senior Go Engineer'), matching: find.byTooltip('Gizle (uygun değil)')));
    await t.pumpAndSettle();
    expect(find.text('Senior Go Engineer'), findsNothing);
    expect(find.text('2 ilan'), findsOneWidget);
    expect((await _tumu(u)).firstWhere((i) => i.kaynakIlanId == '2').gizli, isTrue);

    await t.tap(find.widgetWithText(SecimCipi, 'Gizlenenler'));
    await t.pumpAndSettle();
    expect(find.text('1 ilan'), findsOneWidget);
    expect(find.text('Senior Go Engineer'), findsOneWidget);

    await t.tap(find.widgetWithText(SecimCipi, 'Gizlenenler'));
    await t.pumpAndSettle();
    await t.tap(find.descendant(of: _kart('Laravel Geliştirici'), matching: find.byTooltip('Gizle (uygun değil)')));
    await t.pumpAndSettle();
    await t.tap(find.text('Geri al'));
    await t.pumpAndSettle();
    expect(find.text('Laravel Geliştirici'), findsOneWidget);
    expect((await _tumu(u)).firstWhere((i) => i.kaynakIlanId == '3').gizli, isFalse);
  });

  testWidgets('ilan ayrıntısı: metin, e-posta, eksik beceriler ve "Kaynağında aç"', (t) async {
    final u = await uygulamayiAc(t, konum: _ilanlar, hazirla: _ilanlariYaz);

    await t.tap(find.text('Junior Flutter Developer'));
    await t.pumpAndSettle();
    final diyalog = find.byType(Dialog);
    expect(find.descendant(of: diyalog, matching: find.text('jobs@acme.io')), findsOneWidget);
    expect(find.descendant(of: diyalog, matching: find.text('İLAN METNİ')), findsOneWidget);
    await t.tap(find.descendant(of: diyalog, matching: find.text('Kaynağında aç')));
    await t.pumpAndSettle();
    expect(u.masaustu.acilanlar, ['https://remotive.com/1']);
    await t.tap(find.text('Kapat'));
    await t.pumpAndSettle();

    await t.tap(find.text('Senior Go Engineer'));
    await t.pumpAndSettle();
    expect(find.descendant(of: diyalog, matching: find.text('Kubernetes')), findsOneWidget);
    expect(find.descendant(of: diyalog, matching: find.text('Linkten başvur')), findsOneWidget);
  });

  testWidgets('İlan ekle: pozisyon zorunlu; eklenen ilan listede, ikinci kez eklenmez', (t) async {
    final u = await uygulamayiAc(t, konum: _ilanlar);

    Finder alan(String etiket) =>
        find.descendant(of: find.ancestor(of: find.text(etiket), matching: find.byType(MetinAlani)), matching: find.byType(TextFormField));

    Future<void> ekle() async {
      await t.tap(find.text('İlan ekle'));
      await t.pumpAndSettle();
      await t.enterText(alan('Bağlantı'), 'kariyer.net/is-ilani/flutter-123');
      await t.enterText(alan('İlan metni'), 'Flutter bilen geliştirici. CV: ik@firma.com.tr');
      await t.tap(find.text('Ekle'));
      await t.pumpAndSettle();
    }

    await ekle();
    expect(find.text('Bu alan boş bırakılamaz.'), findsOneWidget);
    await t.enterText(alan('Pozisyon'), 'Flutter Geliştirici');
    await t.tap(find.text('Ekle'));
    await t.pumpAndSettle();
    expect(find.text('İlan eklendi.'), findsOneWidget);
    expect(find.text('Flutter Geliştirici'), findsOneWidget);
    expect(find.text('Elle eklendi'), findsOneWidget);

    final i = (await _tumu(u)).single;
    expect((i.kaynak, i.baglanti), (elleKaynak, 'https://kariyer.net/is-ilani/flutter-123'));
    expect(i.epostalar, ['ik@firma.com.tr']);

    await ekle();
    await t.enterText(alan('Pozisyon'), 'Aynı ilan');
    await t.tap(find.text('Ekle'));
    await t.pumpAndSettle();
    expect(find.text('Bu bağlantıdaki ilan zaten listede.'), findsOneWidget);
    expect(await _tumu(u), hasLength(1));
  });

  testWidgets('Yenile kaynakları tarar, sonucu söyler ve yeni ilanı listeler', (t) async {
    final kaynak = SahteKaynak('sahte', ilanlar: [ham('5', 'Flutter Mobile Developer', aciklama: 'Flutter')]);
    await uygulamayiAc(
      t,
      konum: _ilanlar,
      ek: [ilanKaynaklariProvider.overrideWithValue([kaynak]), bekleProvider.overrideWithValue((_) async {})],
    );

    await t.tap(find.text('Yenile'));
    await t.pumpAndSettle();
    expect(find.text('1 kaynak tarandı, 1 yeni ilan.'), findsWidgets);
    expect(find.text('Flutter Mobile Developer'), findsOneWidget);

    await t.tap(find.text('Yenile'));
    await t.pumpAndSettle();
    expect(find.textContaining('zamanı gelmedi'), findsWidgets);
    expect(kaynak.sayac, 1);
  });

  testWidgets('Ayarlar\'da kaynak kapatılır ve durumu görünür', (t) async {
    final u = await uygulamayiAc(t, konum: '/modul/kariyer?sekme=ayarlar', boyut: const Size(1440, 2000));

    expect(find.text('İlan kaynakları'), findsOneWidget);
    expect(find.text('LinkedIn'), findsOneWidget);
    expect(find.text('Henüz taranmadı'), findsNWidgets(tumKaynaklar.length + tumRehberler.length));

    await t.tap(find.bySemanticsLabel('LinkedIn kaynağı'));
    await t.pumpAndSettle();
    final d = await IlanDeposu(u.db, () => sabitZaman).kaynakDurumlariniGetir();
    expect(d.single.kimlik, 'linkedin');
    expect(d.single.acik, isFalse);
  });

  testWidgets('ana sayfadaki modül kartı yeni ilan sayısını söyler; İlanlar açılınca sıfırlanır', (t) async {
    final u = await uygulamayiAc(t, hazirla: _ilanlariYaz);
    expect(find.text('3 yeni ilan'), findsOneWidget);

    await u.git(t, _ilanlar);
    await u.git(t, '/');
    expect(find.text('3 yeni ilan'), findsNothing);
  });
}
