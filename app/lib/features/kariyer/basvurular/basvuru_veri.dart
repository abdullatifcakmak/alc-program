import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/saat.dart';
import '../../../core/veritabani/veritabani.dart';
import '../../../core/veritabani/veritabani_saglayici.dart';
import '../firmalar/firma_adlari.dart';
import '../ilanlar/metin_araclari.dart';
import '../veri/kariyer_tablolari.dart';

/// Başvurular için veritabanı işlemleri.
class BasvuruDeposu {
  BasvuruDeposu(this._db, this._simdi);
  final Veritabani _db;
  final DateTime Function() _simdi;

  SimpleSelectStatement<$KariyerBasvurulariTable, Basvuru> get _sirali =>
      _db.select(_db.kariyerBasvurulari)..orderBy([(b) => OrderingTerm.desc(b.tarih), (b) => OrderingTerm.desc(b.id)]);

  Stream<List<Basvuru>> basvurular() => _sirali.watch();
  Future<List<Basvuru>> tumu() => _sirali.get();
  Future<Basvuru?> bul(int id) => (_db.select(_db.kariyerBasvurulari)..where((b) => b.id.equals(id))).getSingleOrNull();
  Stream<Basvuru?> izle(int id) => (_db.select(_db.kariyerBasvurulari)..where((b) => b.id.equals(id))).watchSingleOrNull();

  Future<int> ekle(KariyerBasvurulariCompanion b) => _db.into(_db.kariyerBasvurulari).insert(b);

  Future<void> _yaz(int id, KariyerBasvurulariCompanion c) =>
      (_db.update(_db.kariyerBasvurulari)..where((b) => b.id.equals(id))).write(c);

  /// [tarih] verilmezse şimdi (gelen kutusu cevabın tarihini verir).
  Future<void> durumYaz(int id, BasvuruDurumu d, {DateTime? tarih}) =>
      _yaz(id, KariyerBasvurulariCompanion(durum: Value(d.name), durumTarihi: Value(tarih ?? _simdi())));

  Future<void> notYaz(int id, String notlar) => _yaz(id, KariyerBasvurulariCompanion(notlar: Value(notlar.trim())));

  /// null: hatırlatma önerilmez.
  Future<void> hatirlatmaYaz(int id, DateTime? tarih) => _yaz(id, KariyerBasvurulariCompanion(hatirlatmaTarihi: Value(tarih)));

  Future<void> hatirlatmaGonderildi(int id, DateTime zaman) =>
      _yaz(id, KariyerBasvurulariCompanion(hatirlatmaGonderildi: Value(zaman)));

  /// Başvuru ve ona bağlanan cevap kayıtları silinir.
  Future<void> sil(int id) => _db.transaction(() async {
    await (_db.delete(_db.kariyerCevaplari)..where((c) => c.basvuruId.equals(id))).go();
    await (_db.delete(_db.kariyerBasvurulari)..where((b) => b.id.equals(id))).go();
  });
}

/// Gönderim kuralları (bölüm 4.7): günlük sınır, aynı adrese aynı pozisyon için ikinci mail yok,
/// aynı firmaya 90 gün içinde ikinci açık başvuru yok.
abstract final class BasvuruKurallari {
  static const hatirlatmaGunu = 7;
  static const acikBasvuruAraligi = Duration(days: 90);

  static DateTime gunBasi(DateTime t) => DateTime(t.year, t.month, t.day);

  /// Bugün giden mailler (hatırlatmalar dahil).
  static int bugunGonderilen(Iterable<Basvuru> l, DateTime simdi) {
    final bas = gunBasi(simdi);
    bool bugun(DateTime? t) => t != null && !t.isBefore(bas);
    return l.where((b) => BasvuruYontemi.adindan(b.yontem) == BasvuruYontemi.eposta && bugun(b.tarih)).length +
        l.where((b) => bugun(b.hatirlatmaGonderildi)).length;
  }

  static String _normal(String s) => MetinAraclari.kucukHarf(s).replaceAll(RegExp(r'\s+'), ' ').trim();

  /// Aynı adrese aynı pozisyon için gönderilmiş mail.
  /// E-posta adresi Türkçe kurallarla küçültülmez ("IK" → "ik", "ık" değil).
  static String _adres(String s) => s.trim().toLowerCase();

  static Basvuru? ayniBasvuru(Iterable<Basvuru> l, String alici, String pozisyon) {
    final a = _adres(alici), p = _normal(pozisyon);
    return l
        .where((b) => BasvuruYontemi.adindan(b.yontem) == BasvuruYontemi.eposta && _adres(b.alici) == a && _normal(b.pozisyon) == p)
        .firstOrNull;
  }

  static Basvuru? ilanBasvurusu(Iterable<Basvuru> l, int? ilanId) => ilanId == null ? null : l.where((b) => b.ilanId == ilanId).firstOrNull;

  /// Aynı firmaya son 90 günde gönderilen açık başvuru.
  static Basvuru? yakinAcikBasvuru(Iterable<Basvuru> l, {int? firmaId, required String firmaAdi, required DateTime simdi}) {
    final ad = FirmaAdlari.normal(firmaAdi);
    final sinir = simdi.subtract(acikBasvuruAraligi);
    return l
        .where(
          (b) =>
              TaslakTuru.adindan(b.tur) == TaslakTuru.acikBasvuru &&
              b.tarih.isAfter(sinir) &&
              ((firmaId != null && b.firmaId == firmaId) || (ad.isNotEmpty && FirmaAdlari.normal(b.firmaAdi) == ad)),
        )
        .firstOrNull;
  }

  /// Cevap gelmedi, hatırlatma tarihi geldi, hatırlatma henüz gönderilmedi.
  static bool hatirlatmaZamani(Basvuru b, DateTime simdi) =>
      BasvuruYontemi.adindan(b.yontem) == BasvuruYontemi.eposta &&
      BasvuruDurumu.adindan(b.durum) == BasvuruDurumu.gonderildi &&
      b.hatirlatmaGonderildi == null &&
      b.hatirlatmaTarihi != null &&
      !b.hatirlatmaTarihi!.isAfter(simdi);
}

final basvuruDeposuProvider = Provider<BasvuruDeposu>((ref) => BasvuruDeposu(ref.watch(veritabaniProvider), ref.watch(saatProvider)));

final basvurularProvider = StreamProvider<List<Basvuru>>((ref) => ref.watch(basvuruDeposuProvider).basvurular());

/// Başvurulan ilanlar ("Başvuruldu" rozeti için).
final basvurulanIlanlarProvider = Provider<Map<int, Basvuru>>(
  (ref) => {for (final b in (ref.watch(basvurularProvider).value ?? const <Basvuru>[]).reversed) if (b.ilanId != null) b.ilanId!: b},
);

/// Başvurulan firmalar (açık başvuru ya da ilan yoluyla).
final basvurulanFirmalarProvider = Provider<Map<int, Basvuru>>(
  (ref) => {for (final b in (ref.watch(basvurularProvider).value ?? const <Basvuru>[]).reversed) if (b.firmaId != null) b.firmaId!: b},
);
