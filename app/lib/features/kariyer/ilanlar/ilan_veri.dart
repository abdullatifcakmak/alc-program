import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/saat.dart';
import '../../../core/veritabani/veritabani.dart';
import '../../../core/veritabani/veritabani_saglayici.dart';
import 'kaynaklar/kaynak_temeli.dart';
import 'kaynaklar/kaynaklar.dart';
import 'metin_araclari.dart';

/// İlanlar ve kaynak durumları için veritabanı işlemleri.
class IlanDeposu {
  IlanDeposu(this._db, this._simdi);
  final Veritabani _db;
  final DateTime Function() _simdi;

  /// İlanlar sekmesine en son ne zaman bakıldı (yeni ilan sayısı buna göre).
  static const sonBakisAnahtari = 'kariyer.ilanlar_son_bakis';

  Stream<List<Ilan>> ilanlar() => (_db.select(_db.kariyerIlanlari)..orderBy([(i) => OrderingTerm.desc(i.bulunmaTarihi), (i) => OrderingTerm.desc(i.id)])).watch();

  Future<List<Ilan>> tumu() => (_db.select(_db.kariyerIlanlari)..orderBy([(i) => OrderingTerm.desc(i.bulunmaTarihi), (i) => OrderingTerm.desc(i.id)])).get();

  Future<Ilan?> bul(int id) => (_db.select(_db.kariyerIlanlari)..where((i) => i.id.equals(id))).getSingleOrNull();

  Stream<List<KaynakDurumu>> kaynakDurumlari() => _db.select(_db.kariyerKaynaklari).watch();

  Future<List<KaynakDurumu>> kaynakDurumlariniGetir() => _db.select(_db.kariyerKaynaklari).get();

  /// Bu kaynaktan açıklamasıyla birlikte kaydedilmiş ilan numaraları: ayrıntıları yeniden okunmaz.
  Future<Set<String>> ayrintiliIdler(String kaynak) async {
    final q = _db.selectOnly(_db.kariyerIlanlari)
      ..addColumns([_db.kariyerIlanlari.kaynakIlanId])
      ..where(_db.kariyerIlanlari.kaynak.equals(kaynak) & _db.kariyerIlanlari.aciklama.equals('').not());
    return (await q.get()).map((r) => r.read(_db.kariyerIlanlari.kaynakIlanId)!).toSet();
  }

  /// Kaynaktan gelen ilanları yazar. Önceden kayıtlı olanlar güncellenir (gizli işareti ve bulunma
  /// tarihi korunur, boş gelen açıklama eskisini silmez). Dönen değer: yeni eklenen ilan sayısı.
  Future<int> kaydet(String kaynak, List<HamIlan> ilanlar) => _db.transaction(() async {
    final simdi = _simdi();
    final eskiler = {
      for (final i in await (_db.select(_db.kariyerIlanlari)..where((i) => i.kaynak.equals(kaynak))).get()) i.kaynakIlanId: i,
    };
    var yeni = 0;
    for (final h in ilanlar) {
      final eski = eskiler[h.kaynakIlanId];
      final aciklama = h.aciklama.isNotEmpty ? h.aciklama : (eski?.aciklama ?? '');
      final degerler = KariyerIlanlariCompanion(
        baslik: Value(h.baslik),
        firma: Value(h.firma),
        konum: Value(h.konum),
        calismaSekli: Value(h.calismaSekli),
        baglanti: Value(h.baglanti),
        aciklama: Value(aciklama),
        maas: Value(h.maas.isNotEmpty ? h.maas : (eski?.maas ?? '')),
        etiketler: Value(h.etiketler.isNotEmpty ? h.etiketler : (eski?.etiketler ?? const [])),
        epostalar: Value(MetinAraclari.epostalariBul(aciklama)),
        yayinTarihi: Value(h.yayinTarihi ?? eski?.yayinTarihi),
      );
      if (eski == null) {
        await _db.into(_db.kariyerIlanlari).insert(
          degerler.copyWith(kaynak: Value(kaynak), kaynakIlanId: Value(h.kaynakIlanId), bulunmaTarihi: Value(simdi)),
        );
        yeni++;
      } else {
        await (_db.update(_db.kariyerIlanlari)..where((i) => i.id.equals(eski.id))).write(degerler);
      }
    }
    return yeni;
  });

  /// Elle eklenen ilan. Aynı bağlantı daha önce eklendiyse (hangi kaynaktan olursa olsun) o ilanın
  /// numarası döner ve yeni kayıt açılmaz.
  Future<({int id, bool yeni})> elleEkle(HamIlan h) async {
    final baglanti = h.baglanti.trim();
    if (baglanti.isNotEmpty) {
      final var_ = await (_db.select(_db.kariyerIlanlari)..where((i) => i.baglanti.equals(baglanti))..limit(1)).getSingleOrNull();
      if (var_ != null) return (id: var_.id, yeni: false);
    }
    final simdi = _simdi();
    final id = await _db.into(_db.kariyerIlanlari).insert(
      KariyerIlanlariCompanion.insert(
        kaynak: elleKaynak,
        kaynakIlanId: baglanti.isNotEmpty ? baglanti : 'elle-${simdi.microsecondsSinceEpoch}',
        baslik: h.baslik.trim(),
        firma: Value(h.firma.trim()),
        konum: Value(h.konum.trim()),
        calismaSekli: Value(h.calismaSekli),
        baglanti: Value(baglanti),
        aciklama: Value(h.aciklama.trim()),
        maas: Value(h.maas.trim()),
        etiketler: Value(h.etiketler),
        epostalar: Value(MetinAraclari.epostalariBul(h.aciklama)),
        yayinTarihi: Value(h.yayinTarihi),
        bulunmaTarihi: simdi,
      ),
    );
    return (id: id, yeni: true);
  }

  Future<void> gizle(int id, {bool gizli = true}) =>
      (_db.update(_db.kariyerIlanlari)..where((i) => i.id.equals(id))).write(KariyerIlanlariCompanion(gizli: Value(gizli)));

  Future<void> sil(int id) => (_db.delete(_db.kariyerIlanlari)..where((i) => i.id.equals(id))).go();

  Future<void> kaynagiAc(String kimlik, bool acik) =>
      _db.into(_db.kariyerKaynaklari).insert(
        KariyerKaynaklariCompanion.insert(kimlik: kimlik, acik: Value(acik)),
        onConflict: DoUpdate((_) => KariyerKaynaklariCompanion(acik: Value(acik))),
      );

  Future<void> taramaSonucunuYaz(String kimlik, {required DateTime zaman, String hata = '', int bulunan = 0}) =>
      _db.into(_db.kariyerKaynaklari).insert(
        KariyerKaynaklariCompanion.insert(kimlik: kimlik, sonTarama: Value(zaman), sonHata: Value(hata), sonBulunan: Value(bulunan)),
        onConflict: DoUpdate(
          (_) => KariyerKaynaklariCompanion(sonTarama: Value(zaman), sonHata: Value(hata), sonBulunan: Value(bulunan)),
        ),
      );

  Future<DateTime?> sonBakis() async {
    final d = await _db.ayarOku(sonBakisAnahtari);
    return d == null ? null : DateTime.tryParse(d);
  }

  Future<void> sonBakisiYaz(DateTime t) => _db.ayarYaz(sonBakisAnahtari, t.toIso8601String());
}

final ilanDeposuProvider = Provider<IlanDeposu>((ref) => IlanDeposu(ref.watch(veritabaniProvider), ref.watch(saatProvider)));

final ilanlarProvider = StreamProvider<List<Ilan>>((ref) => ref.watch(ilanDeposuProvider).ilanlar());

final kaynakDurumlariProvider = StreamProvider<Map<String, KaynakDurumu>>(
  (ref) => ref.watch(ilanDeposuProvider).kaynakDurumlari().map((l) => {for (final d in l) d.kimlik: d}),
);
