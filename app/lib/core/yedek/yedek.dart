import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sql;

import '../veritabani/veritabani.dart';
import '../veritabani/veritabani_saglayici.dart';

/// Kullanıcıya gösterilecek açıklamasıyla yedek hatası.
class YedekHatasi implements Exception {
  const YedekHatasi(this.mesaj);
  final String mesaj;

  @override
  String toString() => mesaj;
}

/// Veritabanı yedeği alma ve geri yükleme (bölüm 3 · Ayarlar).
class YedekServisi {
  YedekServisi(this._ref);
  final Ref _ref;

  /// Geri yüklemeden hemen önceki verinin kopyası; yanlış dosya yüklenirse buradan dönülür.
  static const oncekiDosyaAdi = 'geri-yukleme-oncesi.sqlite';

  /// Önerilen yedek adı: `alc-yedek-2026-12-02.sqlite`.
  static String oneriAdi(DateTime t) =>
      'alc-yedek-${t.year}-${'${t.month}'.padLeft(2, '0')}-${'${t.day}'.padLeft(2, '0')}.sqlite';

  Future<void> yedekAl(String hedef) async {
    final yol = _ref.read(veritabaniYoluProvider);
    if (yol != null && p.equals(p.normalize(hedef), p.normalize(yol))) {
      throw const YedekHatasi('Yedek, programın kendi veritabanı dosyasının üzerine yazılamaz.');
    }
    try {
      await _ref.read(veritabaniProvider).kopyasiniYaz(hedef);
    } catch (e) {
      throw YedekHatasi('Yedek yazılamadı: $e');
    }
  }

  /// Dosya bu programın yedeği mi? Uygunsa null, değilse nedeni.
  static String? yedegiDenetle(String yol) {
    if (!File(yol).existsSync()) return 'Dosya bulunamadı.';
    sql.Database? d;
    try {
      d = sql.sqlite3.open(yol, mode: sql.OpenMode.readOnly);
      final tablolar = d.select("SELECT name FROM sqlite_master WHERE type = 'table'").map((r) => r['name'] as String).toSet();
      if (!Veritabani.zorunluTablolar.every(tablolar.contains)) return 'Bu dosya bir ALC Software yedeği değil.';
      if (d.userVersion > Veritabani.semaSurumu) {
        return 'Bu yedek programın daha yeni bir sürümüyle alınmış. Önce programı güncelleyin.';
      }
      return null;
    } on sql.SqliteException {
      return 'Dosya okunamadı; bir SQLite veritabanı değil ya da bozuk.';
    } finally {
      d?.close();
    }
  }

  /// [kaynak] yedeğini yükler. Önce mevcut veri [oncekiDosyaAdi] olarak saklanır,
  /// sonra veritabanı kapatılıp dosya değiştirilir ve yeniden açılır.
  Future<void> geriYukle(String kaynak) async {
    final hata = yedegiDenetle(kaynak);
    if (hata != null) throw YedekHatasi(hata);
    final yol = _ref.read(veritabaniYoluProvider);
    if (yol == null) throw const YedekHatasi('Veritabanı bellekte; geri yükleme yapılamaz.');
    if (p.equals(p.normalize(kaynak), p.normalize(yol))) {
      throw const YedekHatasi('Seçilen dosya programın şu an kullandığı veritabanı.');
    }

    final db = _ref.read(veritabaniProvider);
    await db.kopyasiniYaz(p.join(p.dirname(yol), oncekiDosyaAdi));
    await db.close();
    try {
      await File(kaynak).copy(yol);
    } finally {
      // Kopyalama başarısız olsa da veritabanı yeniden açılır (eski dosya yerinde kalır).
      _ref.invalidate(veritabaniProvider);
    }
  }
}

final yedekServisiProvider = Provider<YedekServisi>(YedekServisi.new);
