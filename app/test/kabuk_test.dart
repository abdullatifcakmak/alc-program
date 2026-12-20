import 'dart:io';

import 'package:alc_program/features/kabuk/kabuk.dart';
import 'package:alc_program/shared/logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'yardimci.dart';

void main() {
  test('gösterilen sürüm pubspec.yaml ile aynı (kurulum dosyası oradan okur)', () {
    final m = RegExp(r'^version:\s*([0-9.]+)', multiLine: true).firstMatch(File('pubspec.yaml').readAsStringSync());
    expect(m?.group(1), uygulamaSurumu);
  });

  testWidgets('ana sayfa: tarih, saate göre selamlama ve modül kartı', (t) async {
    await uygulamayiAc(t);

    expect(find.text('2 ARALIK 2026, ÇARŞAMBA'), findsOneWidget);
    expect(find.text('İyi akşamlar.'), findsOneWidget);
    expect(find.text('MODÜLLER'), findsWidgets);
    // Kart ve menü satırı.
    expect(find.text('Kariyer Masası'), findsNWidgets(2));
  });

  testWidgets('modül kartına tıklanınca modül açılır ve menüde seçili görünür', (t) async {
    final u = await uygulamayiAc(t);

    // Kartlar modül sırasıyla: Kariyer Masası, Görevler.
    expect(find.text('Aç'), findsNWidgets(2));
    await t.tap(find.text('Aç').first);
    await t.pumpAndSettle();

    expect(u.konum, '/modul/kariyer');
    expect(find.text('Bugün bulunan ilan'), findsOneWidget);
    final satir = t.widget<MenuSatiri>(find.widgetWithText(MenuSatiri, 'Kariyer Masası'));
    expect(satir.secili, isTrue);

    await t.tap(find.widgetWithText(MenuSatiri, 'Görevler'));
    await t.pumpAndSettle();
    expect(u.konum, '/modul/gorevler');
    expect(t.widget<MenuSatiri>(find.widgetWithText(MenuSatiri, 'Görevler')).secili, isTrue);
  });

  testWidgets('sol menü: Ayarlar ve Ana sayfa arasında gezinme', (t) async {
    await uygulamayiAc(t);

    await t.tap(find.widgetWithText(MenuSatiri, 'Ayarlar'));
    await t.pumpAndSettle();
    expect(find.text('Renk paleti'), findsOneWidget);
    expect(t.widget<MenuSatiri>(find.widgetWithText(MenuSatiri, 'Ayarlar')).secili, isTrue);

    await t.tap(find.widgetWithText(MenuSatiri, 'Ana sayfa'));
    await t.pumpAndSettle();
    expect(find.text('İyi akşamlar.'), findsOneWidget);
  });

  testWidgets('dar pencerede menü simgelere küçülür, adlar ipucuna geçer', (t) async {
    await uygulamayiAc(t, boyut: const Size(900, 700));

    final menu = find.byType(YanMenu);
    expect(find.descendant(of: menu, matching: find.text('Ayarlar')), findsNothing);
    expect(find.descendant(of: menu, matching: find.byWidgetPredicate((w) => w is Tooltip && w.message == 'Ayarlar')), findsOneWidget);

    // Yine de çalışır.
    await t.tap(find.descendant(of: menu, matching: find.byWidgetPredicate((w) => w is Tooltip && w.message == 'Ayarlar')));
    await t.pumpAndSettle();
    expect(find.text('Renk paleti'), findsOneWidget);
  });

  testWidgets('olmayan adres "Sayfa bulunamadı" gösterir ve ana sayfaya dönülür', (t) async {
    final u = await uygulamayiAc(t, konum: '/modul/yok');
    expect(find.text('Sayfa bulunamadı'), findsOneWidget);

    await t.tap(find.text('Ana sayfaya dön'));
    await t.pumpAndSettle();
    expect(u.konum, '/');
  });
}
