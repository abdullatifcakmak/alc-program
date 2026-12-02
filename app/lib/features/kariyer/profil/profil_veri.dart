import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/veritabani/veritabani.dart';
import '../../../core/veritabani/veritabani_saglayici.dart';

/// Profil, beceriler ve projeler için veritabanı işlemleri.
class ProfilDeposu {
  ProfilDeposu(this._db);
  final Veritabani _db;

  static const _profilId = 1;

  Stream<Profil?> profil() =>
      (_db.select(_db.kariyerProfili)..where((p) => p.id.equals(_profilId))).watchSingleOrNull();

  Stream<List<Beceri>> beceriler() => (_db.select(_db.kariyerBecerileri)
        ..orderBy([(b) => OrderingTerm.asc(b.sira), (b) => OrderingTerm.asc(b.id)]))
      .watch();

  Stream<List<Proje>> projeler() => (_db.select(_db.kariyerProjeleri)
        ..orderBy([(p) => OrderingTerm.asc(p.sira), (p) => OrderingTerm.asc(p.id)]))
      .watch();

  /// Profil satırını yazar; satır yoksa (eski ya da eksik bir yedekten sonra) oluşturur.
  Future<void> profiliKaydet(KariyerProfiliCompanion degerler) =>
      _db.into(_db.kariyerProfili).insertOnConflictUpdate(degerler.copyWith(id: const Value(_profilId)));

  /// Aynı adda (büyük/küçük harf farkı gözetmeden) başka bir beceri var mı?
  Future<bool> beceriVarMi(String ad, {int? haricId}) async {
    final hepsi = await _db.select(_db.kariyerBecerileri).get();
    return hepsi.any((b) => b.id != haricId && b.ad.toLowerCase() == ad.trim().toLowerCase());
  }

  /// [id] boşsa yeni beceri listenin sonuna eklenir.
  Future<void> beceriKaydet({int? id, required String ad, required int seviye, required List<String> esAnlamlilar}) async {
    if (id == null) {
      await _db.into(_db.kariyerBecerileri).insert(
        KariyerBecerileriCompanion.insert(
          ad: ad.trim(),
          seviye: Value(seviye),
          esAnlamlilar: Value(esAnlamlilar),
          sira: Value(await _sonrakiSira(_db.kariyerBecerileri, _db.kariyerBecerileri.sira)),
        ),
      );
    } else {
      await (_db.update(_db.kariyerBecerileri)..where((b) => b.id.equals(id))).write(
        KariyerBecerileriCompanion(ad: Value(ad.trim()), seviye: Value(seviye), esAnlamlilar: Value(esAnlamlilar)),
      );
    }
  }

  Future<void> beceriSil(int id) => (_db.delete(_db.kariyerBecerileri)..where((b) => b.id.equals(id))).go();

  Future<void> projeKaydet({
    int? id,
    required String ad,
    required String baglanti,
    required List<String> teknolojiler,
    required String anlatimTr,
    required String anlatimEn,
  }) async {
    final degerler = KariyerProjeleriCompanion(
      ad: Value(ad.trim()),
      baglanti: Value(baglanti.trim()),
      teknolojiler: Value(teknolojiler),
      anlatimTr: Value(anlatimTr.trim()),
      anlatimEn: Value(anlatimEn.trim()),
    );
    if (id == null) {
      await _db.into(_db.kariyerProjeleri).insert(
        degerler.copyWith(sira: Value(await _sonrakiSira(_db.kariyerProjeleri, _db.kariyerProjeleri.sira))),
      );
    } else {
      await (_db.update(_db.kariyerProjeleri)..where((p) => p.id.equals(id))).write(degerler);
    }
  }

  Future<void> projeSil(int id) => (_db.delete(_db.kariyerProjeleri)..where((p) => p.id.equals(id))).go();

  Future<int> _sonrakiSira(TableInfo tablo, Column<int> sira) async {
    final enBuyuk = sira.max();
    final sonuc = await (_db.selectOnly(tablo)..addColumns([enBuyuk])).getSingle();
    return (sonuc.read(enBuyuk) ?? -1) + 1;
  }
}

/// İki profil aynı içerikte mi (listeler dahil)? Drift'in == işleci listeleri kimlikle karşılaştırır.
bool ayniProfil(Profil? a, Profil? b) =>
    (a == null || b == null) ? a == b : jsonEncode(a.toJson()) == jsonEncode(b.toJson());

final profilDeposuProvider = Provider<ProfilDeposu>((ref) => ProfilDeposu(ref.watch(veritabaniProvider)));

final profilProvider = StreamProvider<Profil?>((ref) => ref.watch(profilDeposuProvider).profil());
final becerilerProvider = StreamProvider<List<Beceri>>((ref) => ref.watch(profilDeposuProvider).beceriler());
final projelerProvider = StreamProvider<List<Proje>>((ref) => ref.watch(profilDeposuProvider).projeler());
