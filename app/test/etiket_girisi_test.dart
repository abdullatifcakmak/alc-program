import 'package:alc_program/core/tema/tema.dart';
import 'package:alc_program/shared/etiket_girisi.dart';
import 'package:alc_program/shared/sayfa.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<List<String> Function()> kur(WidgetTester t, List<String> ilk) async {
    var liste = ilk;
    await t.pumpWidget(
      MaterialApp(
        theme: uygulamaTemasi(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => EtiketGirisi(
              etiketler: liste,
              ipucu: 'Yaz',
              degisti: (l) => setState(() => liste = l),
            ),
          ),
        ),
      ),
    );
    return () => liste;
  }

  testWidgets('Enter ile eklenir, boşluklar kırpılır', (t) async {
    final liste = await kur(t, []);
    await t.enterText(find.byType(TextField), '  Flutter ');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pump();
    expect(liste(), ['Flutter']);
    expect(find.text('Flutter'), findsOneWidget);
  });

  testWidgets('virgülle birden çok eklenir; aynısı (harf farkı gözetmeden) eklenmez', (t) async {
    final liste = await kur(t, ['Dart']);
    await t.enterText(find.byType(TextField), 'dart, Go,');
    await t.pump();
    expect(liste(), ['Dart', 'Go']);
  });

  testWidgets('× ile silinir', (t) async {
    final liste = await kur(t, ['A', 'B']);
    await t.tap(find.bySemanticsLabel('A etiketini sil'));
    await t.pump();
    expect(liste(), ['B']);
  });

  test('Türkçe büyük harf', () {
    expect(trBuyukHarf('modüller'), 'MODÜLLER');
    expect(trBuyukHarf('çarşamba, ılık'), 'ÇARŞAMBA, ILIK');
    expect(trBuyukHarf('istanbul'), 'İSTANBUL');
  });
}
