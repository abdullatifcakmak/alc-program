import 'dart:convert';

import 'package:alc_program/core/veritabani/veritabani.dart';
import 'package:alc_program/features/kariyer/firmalar/firma_veri.dart';
import 'package:alc_program/features/kariyer/firmalar/site_inceleme.dart';
import 'package:alc_program/features/kariyer/ilanlar/ilan_veri.dart';
import 'package:alc_program/features/kariyer/ilanlar/kaynaklar/kaynak_temeli.dart';
import 'package:alc_program/features/kariyer/ilanlar/tarama.dart';
import 'package:alc_program/features/kariyer/taslaklar/taslak_veri.dart';
import 'package:alc_program/features/kariyer/taslaklar/yazi_ureticiler.dart';
import 'package:alc_program/features/kariyer/veri/kariyer_tablolari.dart';
import 'package:alc_program/shared/alan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'yardimci.dart';

const _taslaklar = '/modul/kariyer?sekme=taslaklar';
const _ilanlar = '/modul/kariyer?sekme=ilanlar';
const _firmalar = '/modul/kariyer?sekme=firmalar';
const _ayarlar = '/modul/kariyer?sekme=ayarlar';

final _agYok = [httpIstemciProvider.overrideWithValue(MockClient((_) async => http.Response('', 404)))];

const _claudeMetni =
    'Merhaba,\n\nFlutter Geliştirici ilanınız için yazıyorum. Flutter ve NestJS ile mobil ve web projeleri geliştirdim. '
    'CV\'mi ekte bulabilirsiniz; uygun görürseniz görüşmek isterim.\n\nSaygılarımla,';

Future<KomutSonucu> _claude(String exe, List<String> args, {required String girdi, required Duration zamanAsimi}) async =>
    KomutSonucu(0, jsonEncode({'is_error': false, 'result': _claudeMetni}), '');

Future<void> _veri(Veritabani db) async {
  await IlanDeposu(db, () => sabitZaman).kaydet('linkedin', const [
    HamIlan(
      kaynakIlanId: '1',
      baslik: 'Flutter Geliştirici',
      firma: 'Acme Yazılım',
      baglanti: 'https://acme.io/ilan',
      aciklama: 'Ekibimize Flutter ve NestJS bilen, yeni mezun bir yazılım geliştirici arıyoruz. Başvuru: kariyer@acme.io',
    ),
  ]);
  final depo = FirmaDeposu(db, () => sabitZaman);
  final id = (await depo.elleEkle(ad: 'Beta Bilişim', webSitesi: 'beta.com.tr', sehir: 'Ankara')).id;
  await depo.incelemeyiYaz(
    id,
    const SiteBilgisi(epostalar: [FirmaEpostasi(adres: 'ik@beta.com.tr', tur: 'kariyer', sayfa: 'https://beta.com.tr/kariyer')]),
  );
}

Finder _alan(String etiket) =>
    find.descendant(of: find.ancestor(of: find.text(etiket), matching: find.byType(MetinAlani)), matching: find.byType(TextFormField));

/// En üstteki penceredeki yazı.
Finder _ust(String m) => find.descendant(of: find.byType(Dialog).last, matching: find.text(m));

Future<List<Taslak>> _tumu(AcikUygulama u) => TaslakDeposu(u.db, () => sabitZaman).tumu();

void main() {
  testWidgets('taslak yokken boş durum görünür', (t) async {
    await uygulamayiAc(t, konum: _taslaklar, ek: _agYok);
    expect(find.text('Henüz taslak yok'), findsOneWidget);
    expect(find.text('İlanlara git'), findsOneWidget);
  });

  testWidgets('ilandan taslak hazırlanır, düzenlenir, listede görünür ve silinir', (t) async {
    final u = await uygulamayiAc(t, konum: _ilanlar, ek: _agYok, hazirla: _veri, boyut: const Size(1440, 1400));

    await t.tap(find.text('Flutter Geliştirici'));
    await t.pumpAndSettle();
    await t.tap(find.text('Taslak hazırla'));
    await t.pumpAndSettle();

    // Claude Code ve Gemini yok: şablon yazdı; taslak açıldı.
    expect(find.textContaining('Taslak Akıllı şablon ile yazıldı.'), findsOneWidget);
    expect(find.text('Başvuru taslağı'), findsOneWidget);
    expect(find.text('Başvuru: Flutter Geliştirici – Deniz Yılmaz'), findsOneWidget);
    expect(_ust('kariyer@acme.io'), findsOneWidget);
    expect(_ust('Bulunduğu yer: İlan metninde'), findsOneWidget);
    expect(find.textContaining('Akıllı şablon ile yazıldı'), findsWidgets);
    expect(find.text('Deniz Yılmaz\nhttps://github.com/ornek'), findsOneWidget);
    expect(find.text('deniz-tr.pdf'), findsOneWidget);

    await t.enterText(_alan('Metin'), 'Merhaba,\n\nKısa ve elle yazılmış bir metin.\n\nSaygılarımla,');
    await t.pump();
    expect(find.text('8 kelime'), findsOneWidget);
    await t.tap(find.text('Kaydet'));
    await t.pumpAndSettle();
    expect(find.text('Taslak kaydedildi.'), findsOneWidget);
    expect((await _tumu(u)).single.elleDegisti, isTrue);

    // Kaydet taslağı kapattı; ilan ayrıntısı açık.
    await t.tap(_ust('Kapat'));
    await t.pumpAndSettle();
    await u.git(t, _taslaklar);
    expect(find.text('1 taslak'), findsOneWidget);
    expect(find.text('Başvuru: Flutter Geliştirici – Deniz Yılmaz'), findsOneWidget);
    expect(find.text('Düzenlendi'), findsOneWidget);
    expect(find.text('kariyer@acme.io'), findsOneWidget);

    await t.tap(find.text('Başvuru: Flutter Geliştirici – Deniz Yılmaz'));
    await t.pumpAndSettle();
    await t.tap(find.text('Sil'));
    await t.pumpAndSettle();
    await t.tap(find.text('Sil').last);
    await t.pumpAndSettle();
    expect(await _tumu(u), isEmpty);
    expect(find.text('Henüz taslak yok'), findsOneWidget);
  });

  testWidgets('ilan ayrıntısında var olan taslak "Taslağı aç" olur', (t) async {
    await uygulamayiAc(t, konum: _ilanlar, ek: _agYok, hazirla: _veri, boyut: const Size(1440, 1400));
    await t.tap(find.text('Flutter Geliştirici'));
    await t.pumpAndSettle();
    await t.tap(find.text('Taslak hazırla'));
    await t.pumpAndSettle();
    await t.tap(_ust('Kapat'));
    await t.pumpAndSettle();
    expect(find.text('Taslağı aç'), findsOneWidget);
  });

  testWidgets('yeniden yaz: elle değişiklik varsa sorulur; Claude ile yazılır', (t) async {
    final u = await uygulamayiAc(t, konum: _ilanlar, ek: _agYok, hazirla: _veri, boyut: const Size(1440, 1400), komut: _claude);
    await t.tap(find.text('Flutter Geliştirici'));
    await t.pumpAndSettle();
    await t.tap(find.text('Taslak hazırla'));
    await t.pumpAndSettle();

    await t.enterText(_alan('Metin'), 'Elle değişti.');
    await t.pump();
    await t.tap(find.byTooltip('Yeniden yaz'));
    await t.pumpAndSettle();
    await t.tap(find.text('Claude (Claude Code) ile').last);
    await t.pumpAndSettle();
    expect(find.text('Metin yeniden yazılsın mı?'), findsOneWidget);
    await t.tap(find.text('Yeniden yaz').last);
    await t.pumpAndSettle();

    // claudeYolu null: Claude Code bulunamadı, metin değişmedi.
    expect(find.textContaining('Metin değişmedi.'), findsOneWidget);
    expect((await _tumu(u)).single.ureten, 'sablon');
  });

  testWidgets('Claude Code bulunursa taslağı o yazar', (t) async {
    final u = await uygulamayiAc(
      t,
      konum: _ilanlar,
      ek: _agYok,
      hazirla: _veri,
      boyut: const Size(1440, 1400),
      claudeYolu: r'C:\claude.exe',
      komut: _claude,
    );
    await t.tap(find.text('Flutter Geliştirici'));
    await t.pumpAndSettle();
    await t.tap(find.text('Taslak hazırla'));
    await t.pumpAndSettle();
    expect(find.text('Taslak Claude (Claude Code) ile yazıldı.'), findsOneWidget);
    expect((await _tumu(u)).single.govde, _claudeMetni);
  });

  testWidgets('ilgilenilen firmaya açık başvuru taslağı', (t) async {
    final u = await uygulamayiAc(t, konum: _firmalar, ek: _agYok, hazirla: _veri, boyut: const Size(1440, 1400));
    await t.tap(find.text('Beta Bilişim'));
    await t.pumpAndSettle();
    expect(find.text('Açık başvuru taslağı'), findsNothing);
    await t.tap(find.text('İlgileniyorum'));
    await t.pumpAndSettle();
    await t.tap(find.text('Açık başvuru taslağı'));
    await t.pumpAndSettle();

    expect(find.text('Açık başvuru: Full Stack Developer – Deniz Yılmaz'), findsOneWidget);
    expect(_ust('ik@beta.com.tr'), findsOneWidget);
    final s = (await _tumu(u)).single;
    expect((s.tur, s.firmaAdi), (TaslakTuru.acikBasvuru.name, 'Beta Bilişim'));
  });

  testWidgets('Ayarlar: mail yazımı sırası, Claude Code durumu, şablon denemesi', (t) async {
    await uygulamayiAc(t, konum: _ayarlar, ek: _agYok, boyut: const Size(1440, 3200));

    expect(find.text('Mail yazımı'), findsOneWidget);
    expect(find.textContaining('Bu bilgisayarda bulunamadı'), findsOneWidget);
    expect(find.textContaining('Anahtar yok'), findsOneWidget);
    final claudeUst = t.getTopLeft(find.text('Claude (Claude Code)')).dy;
    expect(claudeUst, lessThan(t.getTopLeft(find.text('Gemini')).dy));

    await t.tap(find.byTooltip('Sırada aşağı al'));
    await t.pumpAndSettle();
    expect(t.getTopLeft(find.text('Claude (Claude Code)')).dy, greaterThan(t.getTopLeft(find.text('Gemini')).dy));

    await t.tap(find.text('Dene').last);
    await t.pumpAndSettle();
    expect(find.text('Akıllı şablon denemesi'), findsOneWidget);
    expect(find.textContaining('Çalışıyor'), findsOneWidget);
    expect(find.textContaining('Merhaba,'), findsOneWidget);
  });

  testWidgets('sabah taslakları: Taslaklar\'da kural ve "Şimdi hazırla"', (t) async {
    final u = await uygulamayiAc(t, konum: _taslaklar, ek: _agYok, hazirla: _veri, boyut: const Size(1440, 1400));
    expect(find.textContaining("Her sabah 08.00'den sonra Taslaklar 10 taslağa tamamlanır"), findsOneWidget);

    await t.tap(find.text('Şimdi hazırla'));
    await t.pumpAndSettle();
    expect(find.text('1 taslak yazıldı.'), findsOneWidget);
    expect((await _tumu(u)).single.alici, 'kariyer@acme.io');
    expect(find.textContaining(': 1 taslak yazıldı'), findsOneWidget);
  });

  testWidgets('Ayarlar: sabah taslakları kapatılır, sayı ve puan seçilir', (t) async {
    final u = await uygulamayiAc(t, konum: _ayarlar, ek: _agYok, boyut: const Size(1440, 3200));
    expect(find.text('Sabah taslakları'), findsOneWidget);

    final anahtar = find.descendant(
      of: find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'Sabah taslakları'),
      matching: find.byType(Switch),
    );
    await t.tap(anahtar);
    await t.pumpAndSettle();
    expect(await u.db.ayarOku('kariyer.sabah.acik'), '0');

    await t.tap(find.byTooltip('Taslak sayısı'));
    await t.pumpAndSettle();
    await t.tap(find.text('15').last);
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('En az puan'));
    await t.pumpAndSettle();
    await t.tap(find.text('75+').last);
    await t.pumpAndSettle();
    expect((await u.db.ayarOku('kariyer.sabah.sayi'), await u.db.ayarOku('kariyer.sabah.en_az_puan')), ('15', '75'));
  });
}
