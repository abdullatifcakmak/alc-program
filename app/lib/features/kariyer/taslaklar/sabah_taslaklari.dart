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
import 'taslak_veri.dart';
import 'taslak_yazimi.dart';
import 'yazi_ayarlari.dart';

/// Sabah taslağı yazılabilecek bir ilan.
class SabahAdayi {
  const SabahAdayi(this.ilan, this.puan, this.alici);
  final Ilan ilan;
  final int puan;
  final String alici;
}

/// Sabah taslakları için ilan seçimi (bölüm 4.6).
abstract final class SabahSecimi {
  /// İlan bu kadar günden eskiyse (yayın, yoksa bulunma tarihi) seçilmez: büyük olasılıkla kapanmıştır.
  static const enFazlaGun = 30;

  /// Bir adrese başvurulduysa bu kadar gün o adrese yeni sabah taslağı yazılmaz.
  static const adresAraligi = 90;

  /// Gizlenmemiş, başvurulmamış, taslağı olmayan, yeni, alıcı adresi bulunan ve en az [enAzPuan] alan ilanlar;
  /// puana, eşitse yeniliğe göre. Her adrese bir taslak: aynı adrese taslağı ya da son 90 günde başvurusu
  /// olan ilan atlanır.
  static List<SabahAdayi> adaylar({
    required List<Ilan> ilanlar,
    required EslesmeHesaplayici hesap,
    required FirmaDizini dizin,
    required List<Taslak> taslaklar,
    required List<Basvuru> basvurular,
    required DateTime simdi,
    required int enAzPuan,
  }) {
    final taslakli = {for (final t in taslaklar) ?t.ilanId};
    final basvurulan = {for (final b in basvurular) ?b.ilanId};
    final sinir = simdi.subtract(const Duration(days: enFazlaGun));
    final adresSiniri = simdi.subtract(const Duration(days: adresAraligi));
    final kullanilan = {
      for (final t in taslaklar)
        if (t.alici.trim().isNotEmpty) t.alici.trim().toLowerCase(),
      for (final b in basvurular)
        if (b.alici.trim().isNotEmpty && b.tarih.isAfter(adresSiniri)) b.alici.trim().toLowerCase(),
    };

    final sonuc = <SabahAdayi>[];
    for (final i in ilanlar) {
      if (i.gizli || taslakli.contains(i.id) || basvurulan.contains(i.id)) continue;
      if ((i.yayinTarihi ?? i.bulunmaTarihi).isBefore(sinir)) continue;
      final alici = (i.epostalar.firstOrNull ?? ilanFirmaEpostasi(dizin, i)?.adres ?? '').trim().toLowerCase();
      if (alici.isEmpty || kullanilan.contains(alici)) continue;
      final puan = hesap.hesapla(IlanMetni.ilandan(i)).puan;
      if (puan < enAzPuan) continue;
      sonuc.add(SabahAdayi(i, puan, alici));
    }
    sonuc.sort((a, b) {
      final p = b.puan.compareTo(a.puan);
      return p != 0 ? p : b.ilan.bulunmaTarihi.compareTo(a.ilan.bulunmaTarihi);
    });
    // Aynı adrese giden birden çok ilan varsa en yüksek puanlısı kalır.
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
        final adaylar = SabahSecimi.adaylar(
          ilanlar: await ref.read(ilanDeposuProvider).tumu(),
          hesap: EslesmeHesaplayici(
            profil: profil,
            beceriler: await (db.select(db.kariyerBecerileri)..orderBy([(b) => OrderingTerm.asc(b.sira)])).get(),
          ),
          dizin: FirmaDizini(await ref.read(firmaDeposuProvider).tumu()),
          taslaklar: taslaklar,
          basvurular: await ref.read(basvuruDeposuProvider).tumu(),
          simdi: simdi,
          enAzPuan: a.sabahEnAzPuan,
        );
        final yazici = ref.read(taslakYaziciProvider.notifier);
        for (final c in adaylar) {
          if (yazilan >= eksik || !ref.mounted) break;
          final s = await yazici.ilanIcin(c.ilan.id);
          if (s.yeni) yazilan++;
        }
        if (yazilan < eksik) {
          not = adaylar.isEmpty
              ? 'Uygun ilan yok (e-posta adresi olan, ${a.sabahEnAzPuan}+ puanlı, son ${SabahSecimi.enFazlaGun} günde).'
              : 'Uygun ilan ${adaylar.length} taneydi.';
        }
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
