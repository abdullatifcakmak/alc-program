import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/saat.dart';
import '../../../core/veritabani/veritabani.dart';
import '../../../core/veritabani/veritabani_saglayici.dart';
import '../veri/kariyer_tablolari.dart';

/// Taslaklar için veritabanı işlemleri.
class TaslakDeposu {
  TaslakDeposu(this._db, this._simdi);
  final Veritabani _db;
  final DateTime Function() _simdi;

  SimpleSelectStatement<$KariyerTaslaklariTable, Taslak> get _sirali =>
      _db.select(_db.kariyerTaslaklari)..orderBy([(t) => OrderingTerm.desc(t.guncelleme), (t) => OrderingTerm.desc(t.id)]);

  Stream<List<Taslak>> taslaklar() => _sirali.watch();
  Future<List<Taslak>> tumu() => _sirali.get();
  Future<Taslak?> bul(int id) => (_db.select(_db.kariyerTaslaklari)..where((t) => t.id.equals(id))).getSingleOrNull();
  Stream<Taslak?> izle(int id) => (_db.select(_db.kariyerTaslaklari)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<Taslak?> ilanTaslagi(int ilanId) => (_db.select(_db.kariyerTaslaklari)
        ..where((t) => t.ilanId.equals(ilanId) & t.tur.equals(TaslakTuru.ilan.name))
        ..limit(1))
      .getSingleOrNull();
  Future<Taslak?> hatirlatmaTaslagi(int basvuruId) =>
      (_db.select(_db.kariyerTaslaklari)..where((t) => t.basvuruId.equals(basvuruId))..limit(1)).getSingleOrNull();
  Future<Taslak?> firmaTaslagi(int firmaId) => (_db.select(_db.kariyerTaslaklari)
        ..where((t) => t.firmaId.equals(firmaId) & t.tur.equals(TaslakTuru.acikBasvuru.name))
        ..limit(1))
      .getSingleOrNull();

  Future<int> ekle(KariyerTaslaklariCompanion t) =>
      _db.into(_db.kariyerTaslaklari).insert(t.copyWith(olusturma: Value(_simdi()), guncelleme: Value(_simdi())));

  /// Proje sahibinin düzenlemesi.
  Future<void> duzenle(int id, {String? alici, String? konu, String? govde, String? dil, String? cvDili}) =>
      (_db.update(_db.kariyerTaslaklari)..where((t) => t.id.equals(id))).write(
        KariyerTaslaklariCompanion(
          alici: alici == null ? const Value.absent() : Value(alici.trim()),
          konu: konu == null ? const Value.absent() : Value(konu.trim()),
          govde: govde == null ? const Value.absent() : Value(govde.trim()),
          dil: dil == null ? const Value.absent() : Value(dil),
          cvDili: cvDili == null ? const Value.absent() : Value(cvDili),
          elleDegisti: govde == null ? const Value.absent() : const Value(true),
          guncelleme: Value(_simdi()),
        ),
      );

  /// Yeniden yazılan metin.
  Future<void> yeniMetin(int id, {required String konu, required String govde, required String dil, required String ureten, required String not}) =>
      (_db.update(_db.kariyerTaslaklari)..where((t) => t.id.equals(id))).write(
        KariyerTaslaklariCompanion(
          konu: Value(konu),
          govde: Value(govde),
          dil: Value(dil),
          ureten: Value(ureten),
          uretimNotu: Value(not),
          elleDegisti: const Value(false),
          guncelleme: Value(_simdi()),
        ),
      );

  Future<void> sil(int id) => (_db.delete(_db.kariyerTaslaklari)..where((t) => t.id.equals(id))).go();
}

final taslakDeposuProvider = Provider<TaslakDeposu>((ref) => TaslakDeposu(ref.watch(veritabaniProvider), ref.watch(saatProvider)));

final taslaklarProvider = StreamProvider<List<Taslak>>((ref) => ref.watch(taslakDeposuProvider).taslaklar());
