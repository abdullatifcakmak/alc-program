import 'package:alc_program/core/veritabani/veritabani.dart';
import 'package:alc_program/features/gorevler/hatirlatici.dart';
import 'package:alc_program/features/gorevler/veri/gorev_tablolari.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'yardimci.dart';

/// sabitZaman: 2 Aralık 2026 Çarşamba 20.00.
Future<int> _gorev(
  Veritabani db,
  String baslik, {
  DateTime? tarih,
  bool saatVar = false,
  int? liste,
  DateTime? hatirlatma,
  bool tamam = false,
  int oncelik = 0,
  String tekrar = '',
}) => db.into(db.gorevler).insert(
  GorevlerCompanion.insert(
    baslik: baslik,
    sonTarih: Value(tarih),
    saatVar: Value(saatVar),
    listeId: Value(liste),
    hatirlatma: Value(hatirlatma),
    tamamlandi: Value(tamam),
    tamamlanma: Value(tamam ? DateTime(2026, 12, 2, 10) : null),
    oncelik: Value(oncelik),
    tekrar: Value(tekrar),
    olusturma: DateTime(2026, 12, 1),
    guncelleme: DateTime(2026, 12, 1),
  ),
);

Future<Gorev> _bul(Veritabani db, String baslik) => (db.select(db.gorevler)..where((g) => g.baslik.equals(baslik))).getSingle();

Finder _hizliEkleme() => find.byWidgetPredicate((w) => w is TextField && (w.decoration?.hintText ?? '').startsWith('Görev ekle'));

Future<void> _yazVeEkle(WidgetTester t, String s) async {
  await t.enterText(_hizliEkleme(), s);
  await t.pump();
  await t.testTextInput.receiveAction(TextInputAction.done);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('modül ana sayfada ve menüde; özet gecikmiş ve bugünü sayar', (t) async {
    await uygulamayiAc(
      t,
      hazirla: (db) async {
        await _gorev(db, 'dün kalan', tarih: DateTime(2026, 12, 1));
        await _gorev(db, 'bugün', tarih: DateTime(2026, 12, 2));
        await _gorev(db, 'biten', tarih: DateTime(2026, 12, 2), tamam: true);
      },
    );
    expect(find.text('Görevler'), findsNWidgets(2));
    expect(find.text('1 gecikmiş · 1 bugün'), findsOneWidget);
  });

  testWidgets('Bugün: hızlı ekleme, tanınan parçalar ve Bugün\'e planlama', (t) async {
    final u = await uygulamayiAc(t, konum: '/modul/gorevler');
    expect(find.text('Bugün için görev yok'), findsOneWidget);

    await t.enterText(_hizliEkleme(), 'Yarın 15:00 faturayı öde #ev !yüksek');
    await t.pump();
    expect(find.text('Yarın 15:00'), findsOneWidget);
    expect(find.text('#ev'), findsOneWidget);
    expect(find.text('Öncelik: Yüksek'), findsOneWidget);
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();

    final f = await _bul(u.db, 'faturayı öde');
    expect((f.sonTarih, f.saatVar, f.etiketler.join(','), f.oncelik, f.bugunTarihi), (DateTime(2026, 12, 3, 15), true, 'ev', 3, null));
    expect(find.text('faturayı öde'), findsNothing, reason: 'yarınki görev Bugün\'de görünmez');

    await _yazVeEkle(t, 'Kitap oku');
    expect((await _bul(u.db, 'Kitap oku')).bugunTarihi, DateTime(2026, 12, 2));
    expect(find.text('Kitap oku'), findsOneWidget);
    expect(find.text('0 / 1 tamamlandı'), findsOneWidget);

    // Yaklaşan'da yarının grubunda.
    await t.tap(find.text('Yaklaşan'));
    await t.pumpAndSettle();
    expect(u.konum, '/modul/gorevler?gorunum=yaklasan');
    expect(find.text('YARIN'), findsOneWidget);
    expect(find.text('faturayı öde'), findsOneWidget);
  });

  testWidgets('tanınan parça × ile yazı olarak kalır', (t) async {
    final u = await uygulamayiAc(t, konum: '/modul/gorevler?gorunum=tumu');
    await t.enterText(_hizliEkleme(), 'pazar alışverişi');
    await t.pumpAndSettle();
    expect(find.text('Paz'), findsNothing);
    await t.tap(find.byTooltip('“pazar” yazı olarak kalsın'));
    await t.pump();
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    final g = await _bul(u.db, 'pazar alışverişi');
    expect(g.sonTarih, isNull);
  });

  testWidgets('tamamla ve geri al; tamamlananlar açılır', (t) async {
    final u = await uygulamayiAc(
      t,
      konum: '/modul/gorevler?gorunum=tumu',
      hazirla: (db) async {
        await _gorev(db, 'çamaşır');
        await _gorev(db, 'ilaç', tarih: DateTime(2026, 12, 2, 9), saatVar: true, tekrar: 'gun:1');
      },
    );
    await t.tap(find.bySemanticsLabel('çamaşır: tamamla'));
    await t.pumpAndSettle();
    expect(find.text('“çamaşır” tamamlandı'), findsOneWidget);
    expect((await _bul(u.db, 'çamaşır')).tamamlandi, isTrue);
    expect(find.text('çamaşır'), findsNothing);

    await t.tap(find.text('Geri al'));
    await t.pumpAndSettle();
    expect((await _bul(u.db, 'çamaşır')).tamamlandi, isFalse);

    // Tekrarlı görev: sonraki tekrar yazılır.
    await t.tap(find.bySemanticsLabel('ilaç: tamamla'));
    await t.pumpAndSettle();
    expect(find.text('“ilaç” tamamlandı · sonraki: Yarın 09:00'), findsOneWidget);
    final ilaclar = await (u.db.select(u.db.gorevler)..where((g) => g.baslik.equals('ilaç'))).get();
    expect(ilaclar.map((g) => (g.tamamlandi, g.sonTarih)), [(true, DateTime(2026, 12, 2, 9)), (false, DateTime(2026, 12, 3, 9))]);

    // Tümü'nde tamamlananlar ayrı gösterilmez; Tamamlananlar görünümünde tarihe göre.
    await t.tap(find.text('Tamamlananlar'));
    await t.pumpAndSettle();
    expect(find.text('BUGÜN'), findsOneWidget);
    expect(find.text('ilaç'), findsOneWidget);
  });

  testWidgets('liste oluştur, içine görev ekle, düzenle ve sil', (t) async {
    final u = await uygulamayiAc(t, konum: '/modul/gorevler');
    await t.tap(find.byTooltip('Yeni liste'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField).first, 'İş');
    await t.tap(find.bySemanticsLabel('Simge is'));
    await t.tap(find.text('Oluştur'));
    await t.pumpAndSettle();

    final liste = await u.db.select(u.db.gorevListeleri).getSingle();
    expect((liste.ad, liste.simge), ('İş', 'is'));
    expect(u.konum, '/modul/gorevler?liste=${liste.id}');

    await _yazVeEkle(t, 'sunumu bitir');
    expect((await _bul(u.db, 'sunumu bitir')).listeId, liste.id);
    // Başka listeden @ ile.
    await t.tap(find.text('Gelen kutusu'));
    await t.pumpAndSettle();
    await _yazVeEkle(t, '@iş raporu yaz');
    expect((await _bul(u.db, 'raporu yaz')).listeId, liste.id);
    expect(find.text('raporu yaz'), findsNothing, reason: 'Gelen kutusu yalnız listesizleri gösterir');

    // Listeyi sil: görevleriyle gider, Bugün'e dönülür.
    await t.tap(find.text('İş'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Diğer işlemler'));
    await t.pumpAndSettle();
    await t.tap(find.text('Listeyi sil').last);
    await t.pumpAndSettle();
    expect(find.text('Listedeki 2 görev de (tamamlananlar dahil) silinir. Bu işlem geri alınamaz.'), findsOneWidget);
    await t.tap(find.text('Listeyi sil').last);
    await t.pumpAndSettle();
    expect(await u.db.select(u.db.gorevler).get(), isEmpty);
    expect(u.konum, '/modul/gorevler?gorunum=bugun');
  });

  testWidgets('ayrıntı paneli: adım, öncelik, Bugün; sil ve geri al', (t) async {
    final u = await uygulamayiAc(
      t,
      konum: '/modul/gorevler?gorunum=tumu',
      hazirla: (db) => _gorev(db, 'tatil planı'),
    );
    await t.tap(find.text('tatil planı'));
    await t.pumpAndSettle();
    expect(find.text('AYRINTILAR'), findsOneWidget);

    await t.enterText(find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'Adım ekle'), 'otel bak');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    final g = await _bul(u.db, 'tatil planı');
    expect((await (u.db.select(u.db.gorevAdimlari)..where((a) => a.gorevId.equals(g.id))).get()).single.baslik, 'otel bak');
    expect(find.text('0/1'), findsOneWidget, reason: 'satırda adım sayısı');

    await t.tap(find.bySemanticsLabel('Öncelik: Yüksek'));
    await t.tap(find.text('Bugünüm\'e ekle'));
    await t.pumpAndSettle();
    final g2 = await _bul(u.db, 'tatil planı');
    expect((g2.oncelik, g2.bugunTarihi), (Oncelik.yuksek.index, DateTime(2026, 12, 2)));

    await t.tap(find.byTooltip('Görevi sil'));
    await t.pumpAndSettle();
    expect(find.text('AYRINTILAR'), findsNothing);
    expect(await u.db.select(u.db.gorevler).get(), isEmpty);
    await t.tap(find.text('Geri al'));
    await t.pumpAndSettle();
    expect((await _bul(u.db, 'tatil planı')).oncelik, Oncelik.yuksek.index);
    expect(await u.db.select(u.db.gorevAdimlari).get(), hasLength(1));
  });

  testWidgets('dar pencerede ayrıntı diyalogda açılır; Esc kapatır', (t) async {
    await uygulamayiAc(t, konum: '/modul/gorevler?gorunum=tumu', boyut: const Size(820, 900), hazirla: (db) => _gorev(db, 'kargo'));
    expect(find.text('Görünüm: '), findsOneWidget, reason: 'sol sütun yerine seçici');
    expect(find.text('Gelen kutusu'), findsNothing);
    await t.tap(find.text('kargo'));
    await t.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('arama başlık, etiket ve adımlarda bulur', (t) async {
    await uygulamayiAc(
      t,
      konum: '/modul/gorevler?gorunum=tumu',
      hazirla: (db) async {
        final id = await _gorev(db, 'seyahat');
        await db.into(db.gorevAdimlari).insert(GorevAdimlariCompanion.insert(gorevId: id, baslik: 'pasaport yenile'));
        await _gorev(db, 'market');
      },
    );
    await t.enterText(find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'Ara (Ctrl+F)'), 'PASAPORT');
    await t.pumpAndSettle();
    expect(find.text('seyahat'), findsOneWidget);
    expect(find.text('market'), findsNothing);
    expect(find.text('Arama: “PASAPORT”'), findsOneWidget);
  });

  testWidgets('hatırlatma kartı her sayfada; ertele, tamamla ve ses', (t) async {
    var sinyal = 0;
    final u = await uygulamayiAc(
      t,
      ek: [
        hatirlatmaSinyaliProvider.overrideWithValue(() async => sinyal++),
      ],
      hazirla: (db) async {
        await _gorev(db, 'annemi ara', hatirlatma: DateTime(2026, 12, 2, 19, 58));
        await _gorev(db, 'faturayı öde', hatirlatma: DateTime(2026, 12, 2, 9), tarih: DateTime(2026, 12, 2, 10), saatVar: true);
        await _gorev(db, 'sonra', hatirlatma: DateTime(2026, 12, 2, 21));
      },
    );
    await t.pumpAndSettle();
    expect(find.text('annemi ara'), findsOneWidget);
    expect(find.text('Hatırlatma · Bugün 19:58'), findsOneWidget);
    expect(find.text('Kaçırıldı: Bugün 09:00 · son tarih Bugün 10:00'), findsOneWidget);
    expect(find.text('sonra'), findsNothing);
    expect(sinyal, 1, reason: 'iki hatırlatma birlikte gelince bir kez ses');

    // Kartlar alttan üste eskiden yeniye: en eski (kaçırılan) köşeye en yakın, yani en altta.
    await t.tap(find.text('10 dk').last);
    await t.pumpAndSettle();
    final ertelenen = await _bul(u.db, 'faturayı öde');
    expect((ertelenen.hatirlatma, ertelenen.hatirlatildi), (DateTime(2026, 12, 2, 20, 10), false));
    expect(find.text('faturayı öde'), findsNothing);

    await t.tap(find.text('Tamamla'));
    await t.pumpAndSettle();
    expect((await _bul(u.db, 'annemi ara')).tamamlandi, isTrue);
    expect(find.text('Tamamla'), findsNothing);
  });

  testWidgets('hatırlatmada "Aç" görevi ayrıntısıyla açar', (t) async {
    final u = await uygulamayiAc(t, konum: '/modul/kariyer', hazirla: (db) => _gorev(db, 'dişçi', hatirlatma: DateTime(2026, 12, 2, 19)));
    await t.tap(find.text('Aç'));
    await t.pumpAndSettle();
    expect(u.konum, '/modul/gorevler?gorunum=tumu');
    expect(find.text('AYRINTILAR'), findsOneWidget);
    expect((await _bul(u.db, 'dişçi')).hatirlatildi, isTrue);
    expect(find.text('Kaçırıldı: Bugün 19:00'), findsNothing);
  });
}
