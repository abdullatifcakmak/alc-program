import 'dart:async';

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/saat.dart';
import '../../../core/veritabani/veritabani.dart';
import '../../../core/veritabani/veritabani_saglayici.dart';
import '../basvurular/basvuru_veri.dart';
import '../firmalar/firma_puani.dart';
import '../firmalar/firma_veri.dart';
import '../ilanlar/eslesme.dart';
import '../ilanlar/ilan_veri.dart';
import '../veri/kariyer_tablolari.dart';
import 'dil.dart';
import 'taslak_veri.dart';
import 'taslak_yazimi.dart';
import 'yazi_ayarlari.dart';

/// Sabah taslaklarının öncelik sırası.
enum SabahGrubu {
  turkceIlan('Türkçe ilan'),
  firma('açık başvuru'),
  ingilizceIlan('İngilizce ilan');

  const SabahGrubu(this.ad);
  final String ad;
}

/// Sabah taslağı yazılabilecek bir ilan ya da (açık başvuru için) firma.
class SabahAdayi {
  const SabahAdayi.ilan(Ilan this.ilan, this.puan, this.alici, {required bool turkce})
    : firma = null,
      grup = turkce ? SabahGrubu.turkceIlan : SabahGrubu.ingilizceIlan;
  const SabahAdayi.firma(Firma this.firma, this.puan, this.alici) : ilan = null, grup = SabahGrubu.firma;

  final Ilan? ilan;
  final Firma? firma;
  final int puan;
  final String alici;
  final SabahGrubu grup;

  String get ad => ilan?.baslik ?? firma!.ad;
}

/// Sabah taslakları için seçim (bölüm 4.6).
abstract final class SabahSecimi {
  /// İlan bu kadar günden eskiyse (yayın, yoksa bulunma tarihi) seçilmez: büyük olasılıkla kapanmıştır.
  static const enFazlaGun = 30;

  /// Bir adrese ya da firmaya başvurulduysa bu kadar gün yeni sabah taslağı yazılmaz.
  static const adresAraligi = 90;

  /// Öncelik sırasıyla adaylar: 1) Türkçe ilanlar, 2) Türkiye'deki firmalara (rehberlerden) Türkçe açık
  /// başvuru, 3) İngilizce ilanlar; her grup kendi içinde puana, eşitse yeniliğe göre.
  ///
  /// İlan: gizlenmemiş, başvurulmamış, taslağı olmayan, son [enFazlaGun] günde, alıcı adresi bulunan ve en az
  /// [enAzPuan] alan. Firma: "Geçildi" denmemiş, taslağı ve son 90 günde başvurusu olmayan, e-postası bulunan
  /// ve uygunluk puanı en az [enAzPuan]. Her adrese bir taslak: Taslaklar'da o adrese taslak ya da son 90 günde
  /// o adrese başvuru varsa atlanır; bir adrese hem ilan hem açık başvuru düşüyorsa ilan yazılır.
  static List<SabahAdayi> adaylar({
    required List<Ilan> ilanlar,
    required List<Firma> firmalar,
    required EslesmeHesaplayici hesap,
    required FirmaPuanlayici firmaPuani,
    required List<Taslak> taslaklar,
    required List<Basvuru> basvurular,
    required DateTime simdi,
    required int enAzPuan,
  }) {
    final dizin = FirmaDizini(firmalar);
    final sinir = simdi.subtract(const Duration(days: enFazlaGun));
    final adresSiniri = simdi.subtract(const Duration(days: adresAraligi));
    final taslakliIlan = {for (final t in taslaklar) ?t.ilanId};
    final taslakliFirma = {for (final t in taslaklar) ?t.firmaId};
    final basvurulanIlan = {for (final b in basvurular) ?b.ilanId};
    final basvurulanFirma = {
      for (final b in basvurular)
        if (b.tarih.isAfter(adresSiniri)) ?b.firmaId,
    };
    final kullanilan = {
      for (final t in taslaklar)
        if (t.alici.trim().isNotEmpty) t.alici.trim().toLowerCase(),
      for (final b in basvurular)
        if (b.alici.trim().isNotEmpty && b.tarih.isAfter(adresSiniri)) b.alici.trim().toLowerCase(),
    };

    final ilanAdaylari = <SabahAdayi>[];
    final firmaIlanSayisi = <int, int>{};
    for (final i in ilanlar) {
      if (i.gizli) continue;
      final f = dizin.bul(i.firma);
      if (f != null) firmaIlanSayisi[f.id] = (firmaIlanSayisi[f.id] ?? 0) + 1;
      if (taslakliIlan.contains(i.id) || basvurulanIlan.contains(i.id)) continue;
      if ((i.yayinTarihi ?? i.bulunmaTarihi).isBefore(sinir)) continue;
      final alici = (i.epostalar.firstOrNull ?? f?.epostalar.firstOrNull?.adres ?? '').trim().toLowerCase();
      if (alici.isEmpty || kullanilan.contains(alici)) continue;
      final puan = hesap.hesapla(IlanMetni.ilandan(i)).puan;
      if (puan < enAzPuan) continue;
      ilanAdaylari.add(SabahAdayi.ilan(i, puan, alici, turkce: ilanDili(i) == MetinDili.turkce));
    }
    final ilanAdresleri = {for (final a in ilanAdaylari) a.alici};

    final firmaAdaylari = <SabahAdayi>[];
    for (final f in firmalar) {
      if (FirmaDurumu.adindan(f.durum) == FirmaDurumu.gecildi) continue;
      if (taslakliFirma.contains(f.id) || basvurulanFirma.contains(f.id)) continue;
      final alici = (f.epostalar.firstOrNull?.adres ?? '').trim().toLowerCase();
      if (alici.isEmpty || kullanilan.contains(alici) || ilanAdresleri.contains(alici)) continue;
      final puan = firmaPuani.hesapla(f, ilanSayisi: firmaIlanSayisi[f.id] ?? 0).puan;
      if (puan < enAzPuan) continue;
      firmaAdaylari.add(SabahAdayi.firma(f, puan, alici));
    }

    final sonuc = [...ilanAdaylari, ...firmaAdaylari]
      ..sort((a, b) {
        final g = a.grup.index.compareTo(b.grup.index);
        if (g != 0) return g;
        final p = b.puan.compareTo(a.puan);
        if (p != 0) return p;
        return (b.ilan?.bulunmaTarihi ?? b.firma!.eklenmeTarihi).compareTo(a.ilan?.bulunmaTarihi ?? a.firma!.eklenmeTarihi);
      });
    // Aynı adrese giden birden çok aday varsa öncelikli olanı kalır.
    final gorulen = <String>{};
    return [
      for (final a in sonuc)
        if (gorulen.add(a.alici)) a,
    ];
  }
}

/// Sabah taslaklarının durumu.
class SabahTaslaklariDurumu {
  const SabahTaslaklariDurumu({this.calisiyor = false, this.sonCalisma, this.sonYazilan = 0, this.not = ''});
  final bool calisiyor;
  final DateTime? sonCalisma;

  /// Son çalışmada yazılan taslak sayısı.
  final int sonYazilan;

  /// Neden az ya da hiç yazılmadığı.
  final String not;
}

/// Her gün [baslamaSaati]'nden sonra program açıkken bir kez: Taslaklar'daki taslak sayısını
/// ayardaki sayıya tamamlar. Taslaklar her zamanki gibi Claude Code → Gemini → şablon sırasıyla yazılır;
/// hiçbiri kendiliğinden gönderilmez.
class SabahTaslaklari extends Notifier<SabahTaslaklariDurumu> {
  static const baslamaSaati = 8;
  static const _sonCalisma = 'kariyer.sabah.son_calisma';
  static const _sonYazilan = 'kariyer.sabah.son_yazilan';
  static const _not = 'kariyer.sabah.not';

  @override
  SabahTaslaklariDurumu build() {
    unawaited(_oku());
    return const SabahTaslaklariDurumu();
  }

  Future<void> _oku() async {
    final db = ref.read(veritabaniProvider);
    final t = DateTime.tryParse(await db.ayarOku(_sonCalisma) ?? '');
    final n = int.tryParse(await db.ayarOku(_sonYazilan) ?? '') ?? 0;
    final not = await db.ayarOku(_not) ?? '';
    if (ref.mounted && t != null && state.sonCalisma == null && !state.calisiyor) {
      state = SabahTaslaklariDurumu(sonCalisma: t, sonYazilan: n, not: not);
    }
  }

  static bool _ayniGun(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  /// [elle]: "Şimdi hazırla"; saat, gün ve açık/kapalı ayarına bakılmaz. Yazılan taslak sayısını,
  /// çalışmadıysa null döner.
  Future<int?> calistir({bool elle = false}) async {
    if (state.calisiyor) return null;
    final a = await ref.read(yaziAyarlariProvider.future);
    final simdi = ref.read(saatProvider)();
    final db = ref.read(veritabaniProvider);
    if (!elle) {
      if (!a.sabahAcik || simdi.hour < baslamaSaati) return null;
      final son = DateTime.tryParse(await db.ayarOku(_sonCalisma) ?? '');
      if (son != null && _ayniGun(son, simdi)) return null;
    }
    final profil = await db.select(db.kariyerProfili).getSingleOrNull();
    if (profil == null || profil.adSoyad.trim().isEmpty) {
      // Gün işaretlenmez: profil doldurulunca aynı gün yeniden denenir.
      state = SabahTaslaklariDurumu(sonCalisma: state.sonCalisma, not: 'Profil\'de ad soyad yok; taslak yazılmadı.');
      return elle ? 0 : null;
    }

    state = SabahTaslaklariDurumu(calisiyor: true, sonCalisma: state.sonCalisma);
    var yazilan = 0;
    var not = '';
    try {
      final taslaklar = await ref.read(taslakDeposuProvider).tumu();
      final eksik = a.sabahSayisi - taslaklar.length;
      if (eksik <= 0) {
        not = 'Taslaklar\'da zaten ${taslaklar.length} taslak var; yenisi yazılmadı.';
      } else {
        final beceriler = await (db.select(db.kariyerBecerileri)..orderBy([(b) => OrderingTerm.asc(b.sira)])).get();
        final adaylar = SabahSecimi.adaylar(
          ilanlar: await ref.read(ilanDeposuProvider).tumu(),
          firmalar: await ref.read(firmaDeposuProvider).tumu(),
          hesap: EslesmeHesaplayici(profil: profil, beceriler: beceriler),
          firmaPuani: FirmaPuanlayici(profil: profil, beceriler: beceriler),
          taslaklar: taslaklar,
          basvurular: await ref.read(basvuruDeposuProvider).tumu(),
          simdi: simdi,
          enAzPuan: a.sabahEnAzPuan,
        );
        final yazici = ref.read(taslakYaziciProvider.notifier);
        final gruplar = <SabahGrubu, int>{};
        for (final c in adaylar) {
          if (yazilan >= eksik || !ref.mounted) break;
          final s = c.ilan != null ? await yazici.ilanIcin(c.ilan!.id) : await yazici.firmaIcin(c.firma!.id);
          if (s.yeni) {
            yazilan++;
            gruplar[c.grup] = (gruplar[c.grup] ?? 0) + 1;
          }
        }
        not = [
          if (gruplar.isNotEmpty) [for (final g in SabahGrubu.values) if (gruplar[g] != null) '${gruplar[g]} ${g.ad}'].join(', '),
          if (yazilan < eksik)
            adaylar.isEmpty
                ? 'Uygun ilan ya da firma yok (e-posta adresi olan, ${a.sabahEnAzPuan}+ puanlı).'
                : 'Uygun aday ${adaylar.length} taneydi.',
        ].join(' · ');
      }
    } catch (e) {
      not = 'Sabah taslakları yazılamadı: $e';
    }
    final bitis = ref.read(saatProvider)();
    await db.ayarYaz(_sonCalisma, bitis.toIso8601String());
    await db.ayarYaz(_sonYazilan, '$yazilan');
    await db.ayarYaz(_not, not);
    if (ref.mounted) state = SabahTaslaklariDurumu(sonCalisma: bitis, sonYazilan: yazilan, not: not);
    return yazilan;
  }
}

final sabahTaslaklariProvider = NotifierProvider<SabahTaslaklari, SabahTaslaklariDurumu>(SabahTaslaklari.new);
