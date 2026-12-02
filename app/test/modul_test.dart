import 'package:alc_program/core/moduller/alc_modulu.dart';
import 'package:alc_program/core/moduller/moduller.dart';
import 'package:alc_program/features/kabuk/kabuk.dart';
import 'package:alc_program/features/kariyer/kariyer_modulu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'yardimci.dart';

final _ozet = Provider<String?>((ref) => '3 yeni kayıt');

/// Sözleşmenin yeterli olduğunu göstermek için yalnızca bir nesneyle eklenen deneme modülü.
final _denemeModulu = AlcModulu(
  kimlik: 'deneme',
  ad: 'Deneme Modülü',
  aciklama: 'Sözleşme testi.',
  simge: LucideIcons.flaskConical,
  anaEkran: (_) => const Center(child: Text('Deneme ekranı')),
  ayarEkrani: (_) => const Text('Deneme ayarları içeriği'),
  ozet: _ozet,
);

void main() {
  testWidgets('listeye eklenen modül kartta, menüde ve kendi adresinde görünür', (t) async {
    final u = await uygulamayiAc(
      t,
      ek: [modullerProvider.overrideWithValue([kariyerModulu, _denemeModulu])],
    );

    expect(find.text('Deneme Modülü'), findsNWidgets(2));
    // Özet rozeti yalnızca özeti olan modülde.
    expect(find.text('3 yeni kayıt'), findsOneWidget);

    await t.tap(find.widgetWithText(MenuSatiri, 'Deneme Modülü'));
    await t.pumpAndSettle();
    expect(u.konum, '/modul/deneme');
    expect(find.text('Deneme ekranı'), findsOneWidget);
  });

  testWidgets('ayar ekranı olan modüller genel Ayarlar\'da listelenir ve açılır', (t) async {
    final u = await uygulamayiAc(
      t,
      konum: '/ayarlar',
      ek: [modullerProvider.overrideWithValue([kariyerModulu, _denemeModulu])],
    );

    expect(find.text('Kariyer Masası ayarları'), findsOneWidget);
    await t.tap(find.text('Deneme Modülü ayarları'));
    await t.pumpAndSettle();

    expect(u.konum, '/modul/deneme/ayarlar');
    expect(find.text('Deneme ayarları içeriği'), findsOneWidget);
    // Modülün ayar sayfasındayken menüde modül seçili görünür.
    expect(t.widget<MenuSatiri>(find.widgetWithText(MenuSatiri, 'Deneme Modülü')).secili, isTrue);
  });

  testWidgets('ayar ekranı olmayan modülün ayar adresi bulunamadı gösterir', (t) async {
    final ayarsiz = AlcModulu(
      kimlik: 'ayarsiz',
      ad: 'Ayarsız',
      aciklama: '',
      simge: LucideIcons.box,
      anaEkran: (_) => const SizedBox(),
    );
    await uygulamayiAc(t, konum: '/modul/ayarsiz/ayarlar', ek: [modullerProvider.overrideWithValue([ayarsiz])]);
    expect(find.text('Sayfa bulunamadı'), findsOneWidget);
  });

  test('modül adresleri kimlikten kurulur', () {
    expect(kariyerModulu.yol, '/modul/kariyer');
    expect(kariyerModulu.ayarYolu, '/modul/kariyer/ayarlar');
  });
}
