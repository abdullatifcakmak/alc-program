import '../../../core/veritabani/veritabani.dart';
import '../ilanlar/metin_araclari.dart';
import '../veri/kariyer_tablolari.dart';
import 'firma_adlari.dart';

/// Firmanın uygunluk puanı (bölüm 4.5): sitesindeki teknolojilerin profille eşleşmesi (%50),
/// yazılım geliştirip geliştirmediği (%30), açık ilanı ya da pozisyonu (%20). Nedeni yazılı verilir.
class FirmaSonucu {
  const FirmaSonucu({required this.puan, required this.eslesenler, required this.neden});
  final int puan;
  final List<String> eslesenler;
  final String neden;
}

class FirmaPuanlayici {
  FirmaPuanlayici({required this.profil, required this.beceriler});

  final Profil? profil;
  final List<Beceri> beceriler;

  static String _k(String s) => MetinAraclari.kucukHarf(s.trim());

  FirmaSonucu hesapla(Firma f, {int ilanSayisi = 0}) {
    final incelendi = f.incelemeTarihi != null && f.incelemeHatasi.isEmpty;

    // 1. Teknoloji (%50): profildeki becerilerden sitesinde geçenler, en az üç üzerinden.
    final sitedekiler = f.teknolojiler.map(_k).toSet();
    final eslesenler = <String>[];
    var toplam = 0.0;
    for (final b in beceriler) {
      if ([b.ad, ...b.esAnlamlilar].map(_k).any(sitedekiler.contains)) {
        eslesenler.add(b.ad);
        toplam += switch (b.seviye) {
          >= 3 => 1.0,
          2 => 0.75,
          _ => 0.4,
        };
      }
    }
    final teknoloji = incelendi ? (toplam / 3).clamp(0.0, 1.0) : 0.35;

    // 2. Yazılım işi (%30)
    final adIsareti = FirmaAdlari.yazilimIsareti.hasMatch('${f.ad} ${f.sektor}');
    final yazilim = switch (f.yazilimFirmasi) {
      true => 1.0,
      false => adIsareti ? 0.5 : 0.15,
      null => adIsareti ? 0.7 : 0.45,
    };

    // 3. Açık ilan ya da pozisyon (%20)
    final pozisyon = ilanSayisi > 0
        ? 1.0
        : f.acikPozisyon
        ? 0.8
        : f.kariyerSayfasi.isNotEmpty
        ? 0.6
        : 0.3;

    var puan = (100 * (0.5 * teknoloji + 0.3 * yazilim + 0.2 * pozisyon)).round();

    // Şehir: şehir değiştirmeye kapalıysa ve firma seçilen şehirlerde değilse puan düşer.
    final p = profil;
    var sehirDisi = false;
    if (p != null && !p.sehirDegistirmeyeAcik && p.sehirler.isNotEmpty && f.sehir.isNotEmpty) {
      final s = _k(f.sehir);
      if (!p.sehirler.any((x) => s.contains(_k(x)))) {
        sehirDisi = true;
        puan = (puan * 0.6).round();
      }
    }

    final kariyerEpostasi = f.epostalar.any((e) => e.tur == EpostaTuru.kariyer.name);
    final parcalar = <String>[
      if (!incelendi)
        f.incelemeHatasi.isNotEmpty
            ? 'site okunamadı'
            : (f.webSitesi.isEmpty && f.rehberAyrintisi.isEmpty ? 'web sitesi bilinmiyor' : 'site henüz incelenmedi')
      else if (eslesenler.isNotEmpty)
        '${eslesenler.length <= 4 ? eslesenler.join(', ') : '${eslesenler.take(4).join(', ')} +${eslesenler.length - 4}'} sitesinde geçiyor'
      else if (f.teknolojiler.isNotEmpty)
        'sitesinde becerilerinden hiçbiri geçmiyor'
      else
        'sitesinde teknoloji adı geçmiyor',
      switch (f.yazilimFirmasi) {
        true => 'yazılım geliştiriyor',
        false => 'yazılım geliştirdiği anlaşılmadı',
        null => adIsareti ? 'adı/sektörü yazılım' : 'yazılım işi bilinmiyor',
      },
      if (ilanSayisi > 0)
        ilanSayisi == 1 ? 'açık ilanı var' : '$ilanSayisi açık ilanı var'
      else if (f.acikPozisyon)
        'kariyer sayfasında pozisyon var',
      if (kariyerEpostasi) 'kariyer e-postası bulundu',
      if (sehirDisi) 'seçtiğin şehirlerde değil',
    ];
    return FirmaSonucu(puan: puan.clamp(0, 100), eslesenler: eslesenler, neden: parcalar.join(' · '));
  }
}

/// İlanlardaki firma adlarını kayıtlı firmalarla eşleştirir (ilk kelimeye göre dizinli).
class FirmaDizini {
  FirmaDizini(List<Firma> firmalar) {
    for (final f in firmalar) {
      if (f.normalAd.isEmpty) continue;
      _dizin.putIfAbsent(FirmaAdlari.ilkKelime(f.normalAd), () => []).add(f);
    }
  }

  final _dizin = <String, List<Firma>>{};

  Firma? bul(String firmaAdi) {
    final n = FirmaAdlari.normal(firmaAdi);
    if (n.isEmpty) return null;
    for (final f in _dizin[FirmaAdlari.ilkKelime(n)] ?? const <Firma>[]) {
      if (FirmaAdlari.ayniMi(f.normalAd, n)) return f;
    }
    return null;
  }
}
