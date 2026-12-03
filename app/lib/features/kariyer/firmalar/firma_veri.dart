import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/saat.dart';
import '../../../core/veritabani/veritabani.dart';
import '../../../core/veritabani/veritabani_saglayici.dart';
import '../ilanlar/kaynaklar/kaynaklar.dart';
import '../veri/kariyer_tablolari.dart';
import 'firma_adlari.dart';
import 'firma_puani.dart';
import 'firma_rehberleri.dart';
import 'site_inceleme.dart';

/// Firmalar için veritabanı işlemleri.
class FirmaDeposu {
  FirmaDeposu(this._db, this._simdi);
  final Veritabani _db;
  final DateTime Function() _simdi;

  /// Bir site bu kadar süre geçmeden yeniden incelenmez.
  static const yenidenInceleme = Duration(days: 60);

  /// İlanından firma çıkarılan Türkiye kaynakları.
  static const turkiyeKaynaklari = {'linkedin', 'elemannet', elleKaynak};

  Stream<List<Firma>> firmalar() => (_db.select(_db.kariyerFirmalari)..orderBy([(f) => OrderingTerm.asc(f.ad)])).watch();
  Future<List<Firma>> tumu() => (_db.select(_db.kariyerFirmalari)..orderBy([(f) => OrderingTerm.asc(f.ad)])).get();
  Future<Firma?> bul(int id) => (_db.select(_db.kariyerFirmalari)..where((f) => f.id.equals(id))).getSingleOrNull();

  /// Kayıtlı firmalardan aynısını bulur: önce alan adı, sonra ad.
  static Firma? _esi(List<Firma> firmalar, {required String normal, required String alanAdi}) {
    if (alanAdi.isNotEmpty) {
      for (final f in firmalar) {
        if (f.alanAdi == alanAdi) return f;
      }
    }
    for (final f in firmalar) {
      if (FirmaAdlari.ayniMi(f.normalAd, normal) && (alanAdi.isEmpty || f.alanAdi.isEmpty)) return f;
    }
    return null;
  }

  /// Rehberden gelen firmaları yazar; var olana rehberi ekler ve boş alanlarını doldurur.
  /// Dönen değer: yeni eklenen firma sayısı.
  Future<int> rehberFirmalariniKaydet(String rehber, List<HamFirma> gelen) => _db.transaction(() async {
    final kayitli = await tumu();
    var yeni = 0;
    for (final h in gelen) {
      final normal = FirmaAdlari.normal(h.ad);
      if (normal.isEmpty) continue;
      final site = FirmaAdlari.site(h.webSitesi);
      final alan = FirmaAdlari.alanAdi(site);
      final esi = _esi(kayitli, normal: normal, alanAdi: alan);
      if (esi == null) {
        final id = await _db
            .into(_db.kariyerFirmalari)
            .insert(
              KariyerFirmalariCompanion.insert(
                ad: h.ad.trim(),
                normalAd: normal,
                webSitesi: Value(site),
                alanAdi: Value(alan),
                sehir: Value(h.sehir),
                sektor: Value(h.sektor),
                aciklama: Value(h.aciklama),
                kaynaklar: Value([rehber]),
                rehberAyrintisi: Value(h.rehberAyrintisi),
                eklenmeTarihi: _simdi(),
              ),
            );
        kayitli.add((await bul(id))!);
        yeni++;
      } else {
        await (_db.update(_db.kariyerFirmalari)..where((f) => f.id.equals(esi.id))).write(
          KariyerFirmalariCompanion(
            kaynaklar: esi.kaynaklar.contains(rehber) ? const Value.absent() : Value([...esi.kaynaklar, rehber]),
            webSitesi: esi.webSitesi.isEmpty && site.isNotEmpty ? Value(site) : const Value.absent(),
            alanAdi: esi.alanAdi.isEmpty && alan.isNotEmpty ? Value(alan) : const Value.absent(),
            sehir: esi.sehir.isEmpty ? Value(h.sehir) : const Value.absent(),
            sektor: esi.sektor.isEmpty ? Value(h.sektor) : const Value.absent(),
            rehberAyrintisi: esi.rehberAyrintisi.isEmpty ? Value(h.rehberAyrintisi) : const Value.absent(),
          ),
        );
      }
    }
    return yeni;
  });

  /// Türkiye ilanlarındaki firmalar listede yoksa eklenir (web sitesi bilinmez; elle girilebilir).
  Future<int> ilanFirmalariniEkle(List<Ilan> ilanlar) => _db.transaction(() async {
    final kayitli = await tumu();
    var yeni = 0;
    for (final i in ilanlar) {
      if (!turkiyeKaynaklari.contains(i.kaynak) || i.firma.trim().isEmpty) continue;
      final normal = FirmaAdlari.normal(i.firma);
      if (normal.isEmpty) continue;
      final esi = _esi(kayitli, normal: normal, alanAdi: '');
      if (esi != null) {
        if (!esi.kaynaklar.contains('ilan')) {
          await (_db.update(
            _db.kariyerFirmalari,
          )..where((f) => f.id.equals(esi.id))).write(KariyerFirmalariCompanion(kaynaklar: Value([...esi.kaynaklar, 'ilan'])));
          kayitli[kayitli.indexOf(esi)] = esi.copyWith(kaynaklar: [...esi.kaynaklar, 'ilan']);
        }
        continue;
      }
      final id = await _db
          .into(_db.kariyerFirmalari)
          .insert(
            KariyerFirmalariCompanion.insert(
              ad: i.firma.trim(),
              normalAd: normal,
              sehir: Value(i.konum.split(RegExp(r'[,\-–]')).first.trim()),
              kaynaklar: const Value(['ilan']),
              eklenmeTarihi: _simdi(),
            ),
          );
      kayitli.add((await bul(id))!);
      yeni++;
    }
    return yeni;
  });

  /// Elle eklenen firma; aynı site ya da ad varsa onun numarası döner.
  Future<({int id, bool yeni})> elleEkle({required String ad, String webSitesi = '', String sehir = ''}) async {
    final normal = FirmaAdlari.normal(ad);
    final site = FirmaAdlari.site(webSitesi);
    final alan = FirmaAdlari.alanAdi(site);
    final esi = _esi(await tumu(), normal: normal, alanAdi: alan);
    if (esi != null) return (id: esi.id, yeni: false);
    final id = await _db
        .into(_db.kariyerFirmalari)
        .insert(
          KariyerFirmalariCompanion.insert(
            ad: ad.trim(),
            normalAd: normal,
            webSitesi: Value(site),
            alanAdi: Value(alan),
            sehir: Value(sehir.trim()),
            kaynaklar: const Value([elleKaynak]),
            eklenmeTarihi: _simdi(),
          ),
        );
    return (id: id, yeni: true);
  }

  Future<void> durumYaz(int id, FirmaDurumu d) =>
      (_db.update(_db.kariyerFirmalari)..where((f) => f.id.equals(id))).write(KariyerFirmalariCompanion(durum: Value(d.name)));

  /// Web sitesi elle değişince eski inceleme silinir; site bir sonraki taramada (ya da hemen) incelenir.
  Future<void> siteYaz(int id, String webSitesi) {
    final site = FirmaAdlari.site(webSitesi);
    return (_db.update(_db.kariyerFirmalari)..where((f) => f.id.equals(id))).write(
      KariyerFirmalariCompanion(
        webSitesi: Value(site),
        alanAdi: Value(FirmaAdlari.alanAdi(site)),
        incelemeTarihi: const Value(null),
        incelemeHatasi: const Value(''),
        epostalar: const Value([]),
        teknolojiler: const Value([]),
        yazilimFirmasi: const Value(null),
        kariyerSayfasi: const Value(''),
        acikPozisyon: const Value(false),
      ),
    );
  }

  Future<void> sil(int id) => (_db.delete(_db.kariyerFirmalari)..where((f) => f.id.equals(id))).go();

  Future<void> incelemeyiYaz(int id, SiteBilgisi s, {String? bulunanSite}) async {
    final f = await bul(id);
    if (f == null) return;
    await (_db.update(_db.kariyerFirmalari)..where((x) => x.id.equals(id))).write(
      KariyerFirmalariCompanion(
        incelemeTarihi: Value(_simdi()),
        incelemeHatasi: Value(s.hata),
        webSitesi: bulunanSite != null && bulunanSite.isNotEmpty ? Value(bulunanSite) : const Value.absent(),
        alanAdi: bulunanSite != null && bulunanSite.isNotEmpty ? Value(FirmaAdlari.alanAdi(bulunanSite)) : const Value.absent(),
        // Okunamayan sitede eski bulgular silinmez.
        epostalar: s.hata.isEmpty ? Value(s.epostalar) : const Value.absent(),
        teknolojiler: s.hata.isEmpty ? Value(s.teknolojiler) : const Value.absent(),
        yazilimFirmasi: s.hata.isEmpty ? Value(s.yazilimFirmasi) : const Value.absent(),
        kariyerSayfasi: s.hata.isEmpty ? Value(s.kariyerSayfasi) : const Value.absent(),
        acikPozisyon: s.hata.isEmpty ? Value(s.acikPozisyon) : const Value.absent(),
        aciklama: s.hata.isEmpty && f.aciklama.isEmpty && s.aciklama.isNotEmpty ? Value(s.aciklama) : const Value.absent(),
      ),
    );
  }

  /// Sitesi incelenecek firmalar, öncelik sırasıyla: ilgilenilenler, ilanı olanlar, adı ya da sektörü
  /// yazılım diyenler önce. Geçilen firma ve yakın zamanda incelenmiş site sıraya girmez.
  Future<List<Firma>> incelemeSirasi(int adet) async {
    final simdi = _simdi();
    final aday = (await tumu()).where((f) {
      if (f.durum == FirmaDurumu.gecildi.name) return false;
      if (f.webSitesi.isEmpty && f.rehberAyrintisi.isEmpty) return false;
      final t = f.incelemeTarihi;
      return t == null || simdi.difference(t) > yenidenInceleme;
    }).toList();
    int oncelik(Firma f) =>
        (f.durum == FirmaDurumu.ilgileniyorum.name ? 8 : 0) +
        (f.kaynaklar.contains('ilan') ? 4 : 0) +
        (FirmaAdlari.yazilimIsareti.hasMatch('${f.ad} ${f.sektor}') ? 2 : 0) +
        (f.webSitesi.isNotEmpty ? 1 : 0);
    aday.sort((a, b) => oncelik(b).compareTo(oncelik(a)));
    return aday.take(adet).toList();
  }
}

final firmaDeposuProvider = Provider<FirmaDeposu>((ref) => FirmaDeposu(ref.watch(veritabaniProvider), ref.watch(saatProvider)));

final firmalarProvider = StreamProvider<List<Firma>>((ref) => ref.watch(firmaDeposuProvider).firmalar());

/// İlan → firma eşleştirmesi için dizin.
final firmaDiziniProvider = Provider<FirmaDizini>((ref) => FirmaDizini(ref.watch(firmalarProvider).value ?? const []));

/// İlanın firması listede varsa ve sitesinde e-posta bulunduysa en uygun adres (önce kariyer adresi).
FirmaEpostasi? ilanFirmaEpostasi(FirmaDizini dizin, Ilan i) {
  final f = dizin.bul(i.firma);
  if (f == null || f.epostalar.isEmpty) return null;
  return f.epostalar.first;
}
