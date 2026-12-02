import 'package:alc_program/core/tema/palet_secimi.dart';
import 'package:alc_program/core/tema/renkler.dart';
import 'package:alc_program/core/veritabani/veritabani_saglayici.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'yardimci.dart';

void main() {
  tearDown(() => Renk.palet = petrolPaleti);

  test('paletler alcsoftware.com.tr temel.css değerleriyle aynı', () {
    expect(petrolPaleti.zemin, const Color(0xFF0D2B2F));
    expect(petrolPaleti.yuzey, const Color(0xFF123A3F));
    expect(petrolPaleti.vurgu, const Color(0xFFC3B5FF));
    expect(petrolPaleti.ikinci, const Color(0xFF9FD3C7));
    expect(petrolPaleti.yazi, const Color(0xFFF1ECE2));
    expect(murdumPaleti.zemin, const Color(0xFF24121F));
    expect(murdumPaleti.vurgu, const Color(0xFFB9E3A8));
    expect(gecePaleti.zemin, const Color(0xFF0F1A33));
    expect(gecePaleti.vurgu, const Color(0xFFFFB59A));
    // rgba(…, 0.13) → 0x21 saydamlık.
    expect((petrolPaleti.cizgi.a * 255).round(), 0x21);
  });

  test('bilinmeyen palet adı petrole düşer', () {
    expect(PaletAdi.adindan('murdum'), PaletAdi.murdum);
    expect(PaletAdi.adindan(null), PaletAdi.petrol);
    expect(PaletAdi.adindan('mor'), PaletAdi.petrol);
  });

  test('palet veritabanından okunur', () async {
    final db = testVeritabani();
    addTearDown(db.close);
    await db.ayarYaz(PaletSecimi.ayarAnahtari, 'gece');
    final k = ProviderContainer(overrides: [veritabaniProvider.overrideWithValue(db)]);
    addTearDown(k.dispose);

    await k.read(paletProvider.notifier).yukle();
    expect(k.read(paletProvider), PaletAdi.gece);
  });

  testWidgets('Ayarlar\'da palet seçilince renkler değişir ve seçim saklanır', (t) async {
    final u = await uygulamayiAc(t, konum: '/ayarlar');
    expect(Renk.palet, same(petrolPaleti));

    await t.tap(find.text('Mürdüm'));
    await t.pumpAndSettle();

    expect(u.kapsayici.read(paletProvider), PaletAdi.murdum);
    expect(Renk.palet, same(murdumPaleti));
    expect(await u.db.ayarOku(PaletSecimi.ayarAnahtari), 'murdum');
  });
}
