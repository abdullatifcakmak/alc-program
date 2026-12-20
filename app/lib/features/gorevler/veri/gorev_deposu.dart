import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/saat.dart';
import '../../../core/veritabani/veritabani.dart';
import '../../../core/veritabani/veritabani_saglayici.dart';
import '../gorev_kurallari.dart';
import '../hizli_ekleme.dart';
import 'gorev_tablolari.dart';

/// Silinen görev ve adımları: "Geri al" için.
class SilinenGorev {
  const SilinenGorev(this.gorev, this.adimlar);
  final Gorev gorev;
  final List<GorevAdimi> adimlar;
}

/// Görevler modülünün veritabanı işlemleri (bölüm 11).
class GorevDeposu {
  GorevDeposu(this._db, this._saat);
  final Veritabani _db;
  final DateTime Function() _saat;

  // ---- Listeler

  Stream<List<GorevListesi>> listeler() =>
      (_db.select(_db.gorevListeleri)..orderBy([(l) => OrderingTerm.asc(l.sira), (l) => OrderingTerm.asc(l.id)])).watch();
  Future<List<GorevListesi>> tumListeler() =>
      (_db.select(_db.gorevListeleri)..orderBy([(l) => OrderingTerm.asc(l.sira), (l) => OrderingTerm.asc(l.id)])).get();

  Future<int> listeEkle({required String ad, int renk = 0, String simge = 'liste'}) async {
    final son = await (_db.selectOnly(_db.gorevListeleri)..addColumns([_db.gorevListeleri.sira.max()])).getSingle();
    return _db.into(_db.gorevListeleri).insert(
      GorevListeleriCompanion.insert(
        ad: ad.trim(),
        renk: Value(renk),
        simge: Value(simge),
        sira: Value((son.read(_db.gorevListeleri.sira.max()) ?? -1) + 1),
        olusturma: _saat(),
      ),
    );
  }

  Future<void> listeGuncelle(int id, {String? ad, int? renk, String? simge}) =>
      (_db.update(_db.gorevListeleri)..where((l) => l.id.equals(id))).write(
        GorevListeleriCompanion(
          ad: ad == null ? const Value.absent() : Value(ad.trim()),
          renk: renk == null ? const Value.absent() : Value(renk),
          simge: simge == null ? const Value.absent() : Value(simge),
        ),
      );

  /// Listeyi bir yukarı ([yon] -1) ya da aşağı (+1) taşır.
  Future<void> listeTasi(int id, int yon) => _db.transaction(() async {
    final l = await tumListeler();
    final i = l.indexWhere((x) => x.id == id);
    final j = i + yon;
    if (i < 0 || j < 0 || j >= l.length) return;
    final sira = [...l];
    sira.insert(j, sira.removeAt(i));
    for (final (n, x) in sira.indexed) {
      await (_db.update(_db.gorevListeleri)..where((t) => t.id.equals(x.id))).write(GorevListeleriCompanion(sira: Value(n)));
    }
  });

  /// Listeyi, içindeki görevleri ve adımlarını siler.
  Future<void> listeSil(int id) => _db.transaction(() async {
    final ids = (await (_db.select(_db.gorevler)..where((g) => g.listeId.equals(id))).get()).map((g) => g.id).toList();
    await (_db.delete(_db.gorevAdimlari)..where((a) => a.gorevId.isIn(ids))).go();
    await (_db.delete(_db.gorevler)..where((g) => g.listeId.equals(id))).go();
    await (_db.delete(_db.gorevListeleri)..where((l) => l.id.equals(id))).go();
  });

  // ---- Görevler

  Stream<List<Gorev>> gorevler() => _db.select(_db.gorevler).watch();
  Future<List<Gorev>> tumGorevler() => _db.select(_db.gorevler).get();
  Future<Gorev?> bul(int id) => (_db.select(_db.gorevler)..where((g) => g.id.equals(id))).getSingleOrNull();

  Future<int> ekle(GorevlerCompanion g) {
    final simdi = _saat();
    return _db.into(_db.gorevler).insert(g.copyWith(olusturma: Value(simdi), guncelleme: Value(simdi)));
  }

  /// Hızlı eklemeden görev: tanınan liste yoksa [varsayilanListe]'ye; Bugün görünümündeyse bugüne planlanır.
  Future<int> hizliEkle(HizliGorev h, {int? varsayilanListe, bool bugune = false, bool onemli = false}) async {
    int? listeId = varsayilanListe;
    if (h.liste != null) {
      final l = (await tumListeler()).where((x) => x.ad == h.liste).firstOrNull;
      listeId = l?.id ?? listeId;
    }
    final oncelik = h.oncelik == Oncelik.yok && onemli ? Oncelik.yuksek : h.oncelik;
    return ekle(
      GorevlerCompanion.insert(
        baslik: h.baslik,
        listeId: Value(listeId),
        oncelik: Value(oncelik.index),
        sonTarih: Value(h.tarih),
        saatVar: Value(h.saatVar),
        tekrar: Value(h.tekrar?.kod ?? ''),
        etiketler: Value(h.etiketler),
        bugunTarihi: Value(bugune && h.tarih == null ? Gun.basi(_saat()) : null),
        olusturma: DateTime(0),
        guncelleme: DateTime(0),
      ),
    );
  }

  Future<void> guncelle(int id, GorevlerCompanion g) =>
      (_db.update(_db.gorevler)..where((x) => x.id.equals(id))).write(g.copyWith(guncelleme: Value(_saat())));

  /// Son tarihi değiştirir; hatırlatma, tarihle birlikte aynı farkla kayar.
  Future<void> tarihYaz(int id, DateTime? tarih, {required bool saatVar}) async {
    final g = await bul(id);
    if (g == null) return;
    DateTime? hatirlatma = g.hatirlatma;
    if (hatirlatma != null && g.sonTarih != null && tarih != null) hatirlatma = hatirlatma.add(tarih.difference(g.sonTarih!));
    await guncelle(
      id,
      GorevlerCompanion(
        sonTarih: Value(tarih),
        saatVar: Value(tarih != null && saatVar),
        hatirlatma: Value(hatirlatma),
        hatirlatildi: Value(hatirlatma == null ? g.hatirlatildi : !hatirlatma.isAfter(_saat()) && g.hatirlatildi),
      ),
    );
  }

  Future<void> hatirlatmaYaz(int id, DateTime? t) => guncelle(id, GorevlerCompanion(hatirlatma: Value(t), hatirlatildi: const Value(false)));

  Future<void> hatirlatildi(int id) => guncelle(id, const GorevlerCompanion(hatirlatildi: Value(true)));

  Future<void> ertele(int id, Duration sure) =>
      guncelle(id, GorevlerCompanion(hatirlatma: Value(_saat().add(sure)), hatirlatildi: const Value(false)));

  Future<void> bugune(int id, bool ekle) => guncelle(id, GorevlerCompanion(bugunTarihi: Value(ekle ? Gun.basi(_saat()) : null)));

  /// Tamamlar ya da geri alır. Tekrarlayan görev tamamlanınca sonraki tekrarı oluşturulur (kimliği döner);
  /// tamamlama geri alınınca o sonraki görev (henüz tamamlanmadıysa) silinir.
  Future<int?> tamamla(int id, bool tamam) => _db.transaction(() async {
    final g = await bul(id);
    if (g == null || g.tamamlandi == tamam) return null;
    final simdi = _saat();
    await guncelle(id, GorevlerCompanion(tamamlandi: Value(tamam), tamamlanma: Value(tamam ? simdi : null), hatirlatildi: Value(tamam || g.hatirlatildi)));
    if (!tamam) {
      final sonrakiler = await (_db.select(_db.gorevler)..where((x) => x.oncekiId.equals(id) & x.tamamlandi.equals(false))).get();
      for (final s in sonrakiler) {
        await gorevSil(s.id);
      }
      return null;
    }
    final t = g.tekrari;
    if (t == null) return null;
    final temel = g.sonTarih ?? DateTime(simdi.year, simdi.month, simdi.day, g.hatirlatma?.hour ?? 0, g.hatirlatma?.minute ?? 0);
    var sonraki = t.sonraki(temel);
    // Gecikmiş tekrarlı görev tamamlanınca sonraki tekrar geçmişte kalmasın.
    while (Gun.fark(simdi, sonraki) < 0) {
      sonraki = t.sonraki(sonraki);
    }
    final kayma = sonraki.difference(temel);
    final yeniId = await _db.into(_db.gorevler).insert(
      GorevlerCompanion.insert(
        listeId: Value(g.listeId),
        baslik: g.baslik,
        notlar: Value(g.notlar),
        oncelik: Value(g.oncelik),
        sonTarih: Value(g.sonTarih == null ? null : sonraki),
        saatVar: Value(g.saatVar),
        hatirlatma: Value(g.hatirlatma?.add(kayma)),
        tekrar: Value(g.tekrar),
        etiketler: Value(g.etiketler),
        oncekiId: Value(id),
        olusturma: simdi,
        guncelleme: simdi,
      ),
    );
    final adimlar = await (_db.select(_db.gorevAdimlari)..where((a) => a.gorevId.equals(id))).get();
    for (final a in adimlar) {
      await _db.into(_db.gorevAdimlari).insert(GorevAdimlariCompanion.insert(gorevId: yeniId, baslik: a.baslik, sira: Value(a.sira)));
    }
    return yeniId;
  });

  /// Görevi ve adımlarını siler; "Geri al" için kopyasını döner.
  Future<SilinenGorev?> gorevSil(int id) => _db.transaction(() async {
    final g = await bul(id);
    if (g == null) return null;
    final adimlar = await (_db.select(_db.gorevAdimlari)..where((a) => a.gorevId.equals(id))).get();
    await (_db.delete(_db.gorevAdimlari)..where((a) => a.gorevId.equals(id))).go();
    await (_db.delete(_db.gorevler)..where((x) => x.id.equals(id))).go();
    return SilinenGorev(g, adimlar);
  });

  Future<void> geriYukle(SilinenGorev s) => _db.transaction(() async {
    await _db.into(_db.gorevler).insert(s.gorev);
    for (final a in s.adimlar) {
      await _db.into(_db.gorevAdimlari).insert(a);
    }
  });

  /// Verilen görevlerin tamamlanmışlarını siler; silinen sayısını döner.
  Future<int> tamamlananlariSil(Iterable<int> ids) => _db.transaction(() async {
    final silinecek = (await (_db.select(_db.gorevler)..where((g) => g.id.isIn(ids) & g.tamamlandi.equals(true))).get()).map((g) => g.id).toList();
    await (_db.delete(_db.gorevAdimlari)..where((a) => a.gorevId.isIn(silinecek))).go();
    await (_db.delete(_db.gorevler)..where((g) => g.id.isIn(silinecek))).go();
    return silinecek.length;
  });

  // ---- Adımlar

  Stream<List<GorevAdimi>> adimlar() =>
      (_db.select(_db.gorevAdimlari)..orderBy([(a) => OrderingTerm.asc(a.sira), (a) => OrderingTerm.asc(a.id)])).watch();
  Future<List<GorevAdimi>> gorevinAdimlari(int gorevId) =>
      (_db.select(_db.gorevAdimlari)..where((a) => a.gorevId.equals(gorevId))..orderBy([(a) => OrderingTerm.asc(a.sira), (a) => OrderingTerm.asc(a.id)])).get();

  Future<int> adimEkle(int gorevId, String baslik) async {
    final son = (await gorevinAdimlari(gorevId)).map((a) => a.sira).fold(-1, (a, b) => a > b ? a : b);
    final id = await _db.into(_db.gorevAdimlari).insert(GorevAdimlariCompanion.insert(gorevId: gorevId, baslik: baslik.trim(), sira: Value(son + 1)));
    await guncelle(gorevId, const GorevlerCompanion());
    return id;
  }

  Future<void> adimGuncelle(int id, {String? baslik, bool? tamamlandi}) =>
      (_db.update(_db.gorevAdimlari)..where((a) => a.id.equals(id))).write(
        GorevAdimlariCompanion(
          baslik: baslik == null ? const Value.absent() : Value(baslik.trim()),
          tamamlandi: tamamlandi == null ? const Value.absent() : Value(tamamlandi),
        ),
      );

  Future<void> adimSil(int id) => (_db.delete(_db.gorevAdimlari)..where((a) => a.id.equals(id))).go();
}

final gorevDeposuProvider = Provider<GorevDeposu>((ref) => GorevDeposu(ref.watch(veritabaniProvider), ref.watch(saatProvider)));
final gorevListeleriProvider = StreamProvider<List<GorevListesi>>((ref) => ref.watch(gorevDeposuProvider).listeler());
final gorevlerProvider = StreamProvider<List<Gorev>>((ref) => ref.watch(gorevDeposuProvider).gorevler());

/// Görev kimliği → adımları (sırayla).
final gorevAdimlariProvider = StreamProvider<Map<int, List<GorevAdimi>>>(
  (ref) => ref.watch(gorevDeposuProvider).adimlar().map((l) {
    final m = <int, List<GorevAdimi>>{};
    for (final a in l) {
      m.putIfAbsent(a.gorevId, () => []).add(a);
    }
    return m;
  }),
);
