import 'package:alc_program/core/veritabani/veritabani.dart';
import 'package:alc_program/features/kariyer/firmalar/firma_rehberleri.dart';
import 'package:alc_program/features/kariyer/firmalar/firma_veri.dart';
import 'package:alc_program/features/kariyer/firmalar/site_inceleme.dart';
import 'package:alc_program/features/kariyer/ilanlar/ilan_veri.dart';
import 'package:alc_program/features/kariyer/ilanlar/kaynaklar/kaynak_temeli.dart';
import 'package:alc_program/features/kariyer/ilanlar/tarama.dart';
import 'package:alc_program/features/kariyer/veri/kariyer_tablolari.dart';
import 'package:alc_program/shared/alan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'yardimci.dart';

const _firmalar = '/modul/kariyer?sekme=firmalar';
const _ilanlar = '/modul/kariyer?sekme=ilanlar';

/// Testte internete çıkılmasın: her istek 404.
final _agYok = [httpIstemciProvider.overrideWithValue(MockClient((_) async => http.Response('', 404)))];

/// Üç firma: biri incelenmiş ve kariyer adresi var, biri incelenmemiş, biri yalnızca genel adresli.
Future<void> _firmalariYaz(Veritabani db) async {
  final depo = FirmaDeposu(db, () => sabitZaman);
  await depo.rehberFirmalariniKaydet('rehber_odtu', const [
    HamFirma(ad: 'Acme Yazılım A.Ş.', webSitesi: 'https://acme.io', sehir: 'İstanbul'),
    HamFirma(ad: 'Beta Bilişim', webSitesi: 'beta.com.tr', sehir: 'Ankara'),
    HamFirma(ad: 'Delta', webSitesi: 'delta.com.tr', sehir: 'Ankara'),
  ]);
  final l = {for (final f in await depo.tumu()) f.ad: f.id};
  await depo.incelemeyiYaz(
    l['Acme Yazılım A.Ş.']!,
    const SiteBilgisi(
      epostalar: [FirmaEpostasi(adres: 'ik@acme.io', tur: 'kariyer', sayfa: 'https://acme.io/kariyer')],
      teknolojiler: ['Flutter', 'NestJS'],
      yazilimFirmasi: true,
      kariyerSayfasi: 'https://acme.io/kariyer',
    ),
  );
  await depo.incelemeyiYaz(
    l['Delta']!,
    const SiteBilgisi(epostalar: [FirmaEpostasi(adres: 'info@delta.com.tr', tur: 'genel', sayfa: 'https://delta.com.tr/iletisim')]),
  );
}

Future<void> _ilanlariYaz(Veritabani db) async {
  final depo = IlanDeposu(db, () => sabitZaman.subtract(const Duration(hours: 2)));
  await depo.kaydet('remotive', const [
    HamIlan(kaynakIlanId: '1', baslik: 'Junior Flutter Developer', firma: 'Örnek Uygulama', aciklama: 'Flutter. Başvuru: jobs@acme.io'),
    HamIlan(kaynakIlanId: '2', baslik: 'Senior Go Engineer', firma: 'Gamma', aciklama: 'Go, Kubernetes.'),
  ]);
  await depo.kaydet('linkedin', const [HamIlan(kaynakIlanId: '3', baslik: 'Laravel Geliştirici', firma: 'Delta', konum: 'Ankara')]);
}

Future<void> _hepsiniYaz(Veritabani db) async {
  await _firmalariYaz(db);
  await _ilanlariYaz(db);
}

Finder _kart(String ad, String tur) =>
    find.ancestor(of: find.text(ad), matching: find.byWidgetPredicate((w) => w.runtimeType.toString() == tur));

Future<FirmaDurumu> _durum(AcikUygulama u, String ad) async =>
    FirmaDurumu.adindan((await FirmaDeposu(u.db, () => sabitZaman).tumu()).firstWhere((f) => f.ad == ad).durum);

void main() {
  testWidgets('firma yokken boş durum ve "Şimdi tara" görünür', (t) async {
    await uygulamayiAc(t, konum: _firmalar, ek: _agYok);
    expect(find.text('Henüz firma yok'), findsOneWidget);
    expect(find.text('Şimdi tara'), findsOneWidget);
  });

  testWidgets('firmalar puana göre sıralı; e-posta, ilan sayısı ve incelenen sayısı görünür', (t) async {
    await uygulamayiAc(t, konum: _firmalar, ek: _agYok, hazirla: _hepsiniYaz);

    expect(find.text('3 firma'), findsOneWidget);
    expect(find.text('· 2/3 firmanın sitesi incelendi'), findsOneWidget);
    expect(t.getTopLeft(find.text('Acme Yazılım A.Ş.')).dy, lessThan(t.getTopLeft(find.text('Beta Bilişim')).dy));
    expect(find.descendant(of: _kart('Acme Yazılım A.Ş.', 'FirmaKarti'), matching: find.text('ik@acme.io')), findsOneWidget);
    expect(find.descendant(of: _kart('Acme Yazılım A.Ş.', 'FirmaKarti'), matching: find.textContaining('kariyer e-postası bulundu')), findsOneWidget);
    expect(find.descendant(of: _kart('Delta', 'FirmaKarti'), matching: find.text('1 ilan')), findsOneWidget);
    expect(find.descendant(of: _kart('Beta Bilişim', 'FirmaKarti'), matching: find.textContaining('site henüz incelenmedi')), findsOneWidget);
  });

  testWidgets('İlgileniyorum işaretlenir; geçilen firma listeden çıkar, "Geri al" ve "Geçildi" süzgeciyle görünür', (t) async {
    final u = await uygulamayiAc(t, konum: _firmalar, ek: _agYok, hazirla: _hepsiniYaz);

    await t.tap(find.descendant(of: _kart('Acme Yazılım A.Ş.', 'FirmaKarti'), matching: find.byTooltip('İlgileniyorum')));
    await t.pumpAndSettle();
    expect(await _durum(u, 'Acme Yazılım A.Ş.'), FirmaDurumu.ilgileniyorum);
    expect(find.descendant(of: _kart('Acme Yazılım A.Ş.', 'FirmaKarti'), matching: find.byTooltip('İlgilenmiyorum')), findsOneWidget);

    await t.tap(find.descendant(of: _kart('Beta Bilişim', 'FirmaKarti'), matching: find.byTooltip('Geç')));
    await t.pumpAndSettle();
    expect(find.text('Beta Bilişim'), findsNothing);
    expect(find.text('"Beta Bilişim" geçildi.'), findsOneWidget);
    await t.tap(find.text('Geri al'));
    await t.pumpAndSettle();
    expect(find.text('Beta Bilişim'), findsOneWidget);
    expect(await _durum(u, 'Beta Bilişim'), FirmaDurumu.yeni);

    await t.tap(find.descendant(of: _kart('Beta Bilişim', 'FirmaKarti'), matching: find.byTooltip('Geç')));
    await t.pumpAndSettle();
    await t.tap(find.text('Geçilenler hariç'));
    await t.pumpAndSettle();
    await t.tap(find.text('Geçildi').last);
    await t.pumpAndSettle();
    expect(find.text('1 firma'), findsOneWidget);
    expect(find.text('Beta Bilişim'), findsOneWidget);
  });

  testWidgets('süzgeçler: arama, e-postası olan, şehir', (t) async {
    await uygulamayiAc(t, konum: _firmalar, ek: _agYok, hazirla: _hepsiniYaz);

    await t.enterText(find.byType(TextField).first, 'nestjs');
    await t.pumpAndSettle();
    expect(find.text('1 firma'), findsOneWidget);
    await t.tap(find.text('Süzgeci temizle'));
    await t.pumpAndSettle();

    await t.tap(find.text('E-postası olan'));
    await t.pumpAndSettle();
    expect(find.text('2 firma'), findsOneWidget);
    expect(find.text('Beta Bilişim'), findsNothing);
  });

  testWidgets('firma ayrıntısı: puanın nedeni, e-postanın bulunduğu sayfa, kariyer sayfası', (t) async {
    final u = await uygulamayiAc(t, konum: _firmalar, ek: _agYok, hazirla: _hepsiniYaz);

    await t.tap(find.text('Acme Yazılım A.Ş.'));
    await t.pumpAndSettle();
    final diyalog = find.byType(Dialog);
    expect(find.descendant(of: diyalog, matching: find.text('ik@acme.io')), findsOneWidget);
    expect(find.descendant(of: diyalog, matching: find.text(EpostaTuru.kariyer.ad)), findsOneWidget);
    await t.tap(find.descendant(of: diyalog, matching: find.text('Bulunduğu sayfa')));
    await t.pumpAndSettle();
    expect(u.masaustu.acilanlar, ['https://acme.io/kariyer']);
    await t.tap(find.text('Kapat'));
    await t.pumpAndSettle();

    await t.tap(find.text('Delta'));
    await t.pumpAndSettle();
    expect(find.descendant(of: find.byType(Dialog), matching: find.text(EpostaTuru.genel.ad)), findsOneWidget);
  });

  testWidgets('Firma ekle: ad zorunlu; eklenen firma listede, ikinci kez eklenmez', (t) async {
    await uygulamayiAc(t, konum: _firmalar, ek: _agYok);

    Finder alan(String etiket) =>
        find.descendant(of: find.ancestor(of: find.text(etiket), matching: find.byType(MetinAlani)), matching: find.byType(TextFormField));

    Future<void> ekle(String ad) async {
      await t.tap(find.text('Firma ekle'));
      await t.pumpAndSettle();
      await t.enterText(alan('Firma adı'), ad);
      await t.enterText(alan('Şehir'), 'İzmir');
      await t.tap(find.text('Ekle'));
      await t.pumpAndSettle();
    }

    await ekle('');
    expect(find.text('Bu alan boş bırakılamaz.'), findsOneWidget);
    await t.tap(find.text('Vazgeç'));
    await t.pumpAndSettle();

    await ekle('Kod Atölyesi');
    expect(find.text('Firma eklendi.'), findsOneWidget);
    expect(find.text('Kod Atölyesi'), findsOneWidget);
    expect(find.text('1 firma'), findsOneWidget);

    await ekle('KOD ATÖLYESİ LTD. ŞTİ.');
    expect(find.text('Bu firma zaten listede.'), findsOneWidget);
    expect(find.text('1 firma'), findsOneWidget);
  });

  testWidgets('ilanda e-posta yoksa firmanın adresi, o da yoksa "Linkten başvur"; süzgeç ikisini de sayar', (t) async {
    await uygulamayiAc(t, konum: _ilanlar, ek: _agYok, hazirla: _hepsiniYaz);

    expect(find.descendant(of: _kart('Junior Flutter Developer', 'IlanKarti'), matching: find.text('E-posta var')), findsOneWidget);
    expect(find.descendant(of: _kart('Laravel Geliştirici', 'IlanKarti'), matching: find.text('Firmanın genel adresi')), findsOneWidget);
    expect(find.descendant(of: _kart('Senior Go Engineer', 'IlanKarti'), matching: find.text('Linkten başvur')), findsOneWidget);

    await t.tap(find.text('E-postası olan'));
    await t.pumpAndSettle();
    expect(find.text('2 ilan'), findsOneWidget);
    expect(find.text('Senior Go Engineer'), findsNothing);

    await t.tap(find.text('Laravel Geliştirici'));
    await t.pumpAndSettle();
    final diyalog = find.byType(Dialog);
    expect(find.descendant(of: diyalog, matching: find.text('info@delta.com.tr')), findsOneWidget);
    expect(find.descendant(of: diyalog, matching: find.text('Firmanın sitesinde · genel adres (son çare)')), findsOneWidget);
  });

  testWidgets('Ayarlar\'da firma rehberleri listelenir ve kapatılır', (t) async {
    final u = await uygulamayiAc(t, konum: '/modul/kariyer?sekme=ayarlar', ek: _agYok, boyut: const Size(1440, 3000));

    expect(find.text('Firma rehberleri'), findsOneWidget);
    for (final r in tumRehberler) {
      expect(find.text(r.ad), findsOneWidget);
    }
    await t.ensureVisible(find.bySemanticsLabel('ODTÜ Teknokent kaynağı'));
    await t.tap(find.bySemanticsLabel('ODTÜ Teknokent kaynağı'));
    await t.pumpAndSettle();
    final d = await IlanDeposu(u.db, () => sabitZaman).kaynakDurumlariniGetir();
    expect((d.single.kimlik, d.single.acik), ('rehber_odtu', false));
  });
}
