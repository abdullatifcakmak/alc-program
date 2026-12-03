import 'package:alc_program/core/veritabani/veritabani.dart';
import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:alc_program/shared/alan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'yardimci.dart';

const _profil = '/modul/kariyer?sekme=profil';

/// Sayfanın tamamı tek ekranda kurulsun diye uzun pencere.
const _uzun = Size(1440, 3400);

Finder _alan(String etiket, {Finder? icinde}) {
  final kutu = find.ancestor(of: find.text(etiket), matching: find.byType(MetinAlani));
  return find.descendant(of: icinde == null ? kutu : find.descendant(of: icinde, matching: kutu), matching: find.byType(TextFormField));
}

final _diyalog = find.byType(Dialog);
Finder _diyalogda(String metin) => find.descendant(of: _diyalog, matching: find.text(metin));


// Test gövdesi sahte zamanda çalışır; drift'in izleme akışları (watch) orada ilk sonucu
// göndermez. Bu yüzden testler veritabanını doğrudan sorgularla okur.
Future<Profil> _profil_(AcikUygulama u) => u.db.select(u.db.kariyerProfili).getSingle();
Future<List<Beceri>> _beceriler(AcikUygulama u) =>
    (u.db.select(u.db.kariyerBecerileri)..orderBy([(b) => OrderingTerm.asc(b.sira), (b) => OrderingTerm.asc(b.id)])).get();
Future<List<Proje>> _projeler(AcikUygulama u) =>
    (u.db.select(u.db.kariyerProjeleri)..orderBy([(p) => OrderingTerm.asc(p.sira), (p) => OrderingTerm.asc(p.id)])).get();

void main() {
  testWidgets('profil CV\'deki bilgilerle açılır, değişiklik yoksa kaydet çubuğu görünmez', (t) async {
    await uygulamayiAc(t, konum: _profil, boyut: _uzun);

    expect(find.text('Deniz Yılmaz'), findsOneWidget);
    expect(find.text('deniz@ornek.com'), findsOneWidget);
    expect(find.text('Full Stack Developer'), findsWidgets);
    expect(find.text('Flutter'), findsWidgets);
    expect(find.text('Örnek Proje'), findsOneWidget);
    expect(find.text('Kaydedilmemiş değişiklikler var.'), findsNothing);
  });

  testWidgets('profil eksikse Özet uyarır; "Profili düzenle" Profil sekmesini açar', (t) async {
    final u = await uygulamayiAc(
      t,
      konum: '/modul/kariyer',
      hazirla: (db) => db.update(db.kariyerProfili).write(const KariyerProfiliCompanion(cvTr: Value(''), cvEn: Value(''))),
    );
    expect(find.textContaining('Profilin eksik'), findsOneWidget);
    await t.tap(find.text('Profili düzenle'));
    await t.pumpAndSettle();
    expect(u.konum, _profil);
    expect(find.text('Kimlik ve iletişim'), findsOneWidget);
  });

  testWidgets('değişiklik kaydet çubuğunu açar; Vazgeç eski hale döndürür', (t) async {
    await uygulamayiAc(t, konum: _profil, boyut: _uzun);

    await t.enterText(_alan('Unvan'), 'Backend Developer');
    await t.pumpAndSettle();
    expect(find.text('Kaydedilmemiş değişiklikler var.'), findsOneWidget);

    await t.tap(find.text('Vazgeç'));
    await t.pumpAndSettle();
    expect(find.text('Kaydedilmemiş değişiklikler var.'), findsNothing);
    expect(t.widget<TextFormField>(_alan('Unvan')).controller!.text, 'Full Stack Developer');
  });

  testWidgets('Kaydet veritabanına yazar ve eksik https:// ekler', (t) async {
    final u = await uygulamayiAc(t, konum: _profil, boyut: _uzun);

    await t.enterText(_alan('Unvan'), '  Backend Developer ');
    await t.enterText(_alan('GitHub'), 'github.com/deneme');
    await t.pumpAndSettle();
    await t.tap(find.text('Kaydet'));
    await t.pumpAndSettle();

    final p = (await _profil_(u));
    expect(p.unvan, 'Backend Developer');
    expect(p.github, 'https://github.com/deneme');
    expect(find.text('Profil kaydedildi.'), findsOneWidget);
    expect(find.text('Kaydedilmemiş değişiklikler var.'), findsNothing);
    expect(t.widget<TextFormField>(_alan('GitHub')).controller!.text, 'https://github.com/deneme');
  });

  testWidgets('geçersiz e-posta ve boş ad kaydedilmez', (t) async {
    final u = await uygulamayiAc(t, konum: _profil, boyut: _uzun);

    await t.enterText(_alan('E-posta'), 'adres-degil');
    await t.enterText(_alan('Ad soyad'), '   ');
    await t.pumpAndSettle();
    await t.tap(find.text('Kaydet'));
    await t.pumpAndSettle();

    expect(find.textContaining('Geçerli bir e-posta adresi yaz'), findsOneWidget);
    expect(find.text('Bu alan boş bırakılamaz.'), findsOneWidget);
    expect(find.text('Kaydedilmedi: işaretli alanları düzelt.'), findsOneWidget);
    final p = (await _profil_(u));
    expect(p.eposta, 'deniz@ornek.com');
    expect(p.adSoyad, 'Deniz Yılmaz');
  });

  testWidgets('çalışma şekli, şehir ve şehir değiştirme kaydedilir', (t) async {
    final u = await uygulamayiAc(t, konum: _profil, boyut: _uzun);

    await t.tap(find.text('Yerinde'));
    final sehir = find.descendant(
      of: find.ancestor(of: find.text('Tercih edilen şehirler'), matching: find.byType(Column)).first,
      matching: find.byType(TextField),
    );
    await t.enterText(sehir, 'İstanbul');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.tap(find.byType(Switch));
    await t.pumpAndSettle();
    await t.tap(find.text('Kaydet'));
    await t.pumpAndSettle();

    final p = (await _profil_(u));
    expect(p.calismaSekilleri, ['hibrit', 'uzaktan']);
    expect(p.sehirler, ['İstanbul']);
    expect(p.sehirDegistirmeyeAcik, isFalse);
  });

  testWidgets('beceri ekleme: ad, seviye ve başka yazılış', (t) async {
    final u = await uygulamayiAc(t, konum: _profil, boyut: _uzun);

    await t.tap(find.text('Beceri ekle'));
    await t.pumpAndSettle();
    await t.enterText(_alan('Ad', icinde: _diyalog), 'Go');
    await t.tap(_diyalogda('Temel'));
    await t.enterText(find.descendant(of: _diyalog, matching: find.byType(TextField)).last, 'Golang');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    await t.tap(_diyalogda('Kaydet'));
    await t.pumpAndSettle();

    expect(_diyalog, findsNothing);
    final go = (await _beceriler(u)).last;
    expect((go.ad, go.seviye), ('Go', 1));
    expect(go.esAnlamlilar, ['Golang']);
    expect(find.text('Go'), findsOneWidget);
  });

  testWidgets('aynı beceri ikinci kez eklenemez', (t) async {
    final u = await uygulamayiAc(t, konum: _profil, boyut: _uzun);
    final once = (await _beceriler(u)).length;

    await t.tap(find.text('Beceri ekle'));
    await t.pumpAndSettle();
    await t.enterText(_alan('Ad', icinde: _diyalog), 'flutter');
    await t.tap(_diyalogda('Kaydet'));
    await t.pumpAndSettle();

    expect(_diyalogda('Bu beceri zaten listede.'), findsOneWidget);
    expect((await _beceriler(u)).length, once);
  });

  testWidgets('beceri onayla silinir', (t) async {
    final u = await uygulamayiAc(t, konum: _profil, boyut: _uzun);

    await t.tap(find.text('Java'));
    await t.pumpAndSettle();
    await t.tap(_diyalogda('Sil'));
    await t.pumpAndSettle();
    expect(find.text('"Java" silinsin mi?'), findsOneWidget);
    await t.tap(find.descendant(of: _diyalog.last, matching: find.text('Sil')));
    await t.pumpAndSettle();

    expect(_diyalog, findsNothing);
    expect((await _beceriler(u)).map((b) => b.ad), isNot(contains('Java')));
  });

  testWidgets('proje ekleme; eksik İngilizce anlatım uyarısı', (t) async {
    final u = await uygulamayiAc(t, konum: _profil, boyut: _uzun);

    await t.tap(find.text('Proje ekle'));
    await t.pumpAndSettle();
    await t.enterText(_alan('Ad', icinde: _diyalog), 'ALC Software');
    await t.enterText(_alan('Bağlantı (isteğe bağlı)', icinde: _diyalog), 'alcsoftware.com.tr');
    await t.enterText(_alan('Türkçe anlatım', icinde: _diyalog), 'Kendi masaüstü programım.');
    await t.tap(_diyalogda('Kaydet'));
    await t.pumpAndSettle();

    final p = (await _projeler(u)).last;
    expect((p.ad, p.baglanti, p.anlatimEn), ('ALC Software', 'https://alcsoftware.com.tr', ''));
    expect(find.text('İngilizce anlatım eksik.'), findsOneWidget);
  });

  testWidgets('CV değiştirilir; formdaki kaydedilmemiş yazılar korunur', (t) async {
    final u = await uygulamayiAc(t, konum: _profil, boyut: _uzun);
    u.masaustu.secilecekDosya = r'C:\yok\yeni-cv.pdf';

    await t.enterText(_alan('Unvan'), 'Mobil Geliştirici');
    await t.pumpAndSettle();
    // Kaydet çubuğu açılınca liste kısalır; CV satırı görünene kadar kaydırılır.
    await t.ensureVisible(find.text('Değiştir').first);
    await t.pumpAndSettle();
    await t.tap(find.text('Değiştir').first);
    await t.pumpAndSettle();

    final p = (await _profil_(u));
    expect(p.cvTr, r'C:\yok\yeni-cv.pdf');
    expect(u.masaustu.sorulanUzantilar.single, ['pdf']);
    expect(find.text(r'Dosya bulunamadı: C:\yok\yeni-cv.pdf'), findsOneWidget);
    // Kaydedilmemiş unvan yerinde.
    expect(t.widget<TextFormField>(_alan('Unvan')).controller!.text, 'Mobil Geliştirici');
    expect(find.text('Kaydedilmemiş değişiklikler var.'), findsOneWidget);
    expect(p.unvan, 'Full Stack Developer');
  });
}
