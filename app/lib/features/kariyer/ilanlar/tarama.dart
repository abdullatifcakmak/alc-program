import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../core/saat.dart';
import '../../../core/veritabani/veritabani.dart';
import '../../../core/veritabani/veritabani_saglayici.dart';
import 'eslesme.dart';
import 'ilan_veri.dart';
import 'kaynaklar/kaynak_temeli.dart';
import 'kaynaklar/kaynaklar.dart';

/// İnternet istemcisi; testlerde sahte istemci verilir.
final httpIstemciProvider = Provider<http.Client>((ref) {
  final c = http.Client();
  ref.onDispose(c.close);
  return c;
});

/// İstekler arası bekleme; testlerde beklemez.
final bekleProvider = Provider<Future<void> Function(Duration)>((ref) => (d) => Future<void>.delayed(d));

/// Programın kendi tarama aralığı (bölüm 4.3): açılışta ve açık kaldıkça 6 saatte bir.
const otomatikTaramaAraligi = Duration(hours: 6);

class TaramaDurumu {
  const TaramaDurumu({this.calisiyor = false, this.mesaj = '', this.sonOzet});

  final bool calisiyor;

  /// Çalışırken ne yapıldığı ("LinkedIn: ilan ayrıntısı 3/12").
  final String mesaj;

  /// En son biten taramanın özeti.
  final TaramaOzeti? sonOzet;
}

class TaramaOzeti {
  const TaramaOzeti({required this.taranan, required this.yeni, required this.hatalar, required this.bekleyen});

  /// Taranan kaynakların adları.
  final List<String> taranan;
  final int yeni;

  /// Kaynak adı → hata.
  final Map<String, String> hatalar;

  /// Zamanı gelmediği için taranmayan kaynakların adları.
  final List<String> bekleyen;

  /// "3 kaynak tarandı, 12 yeni ilan" gibi tek satır.
  String get metin {
    if (taranan.isEmpty) {
      return bekleyen.isEmpty ? 'Açık kaynak yok.' : 'Kaynakların hepsi yakın zamanda tarandı; bir sonraki tarama zamanı gelmedi.';
    }
    final parca = <String>[
      '${taranan.length} kaynak tarandı',
      yeni == 0 ? 'yeni ilan yok' : '$yeni yeni ilan',
      if (hatalar.isNotEmpty) '${hatalar.length} kaynakta sorun var',
    ];
    return '${parca.join(', ')}.';
  }
}

/// Kaynakları tarar: yalnızca açık ve zamanı gelmiş (kaynağın en kısa aralığı geçmiş) kaynaklar,
/// profille ilgisiz ilanlar alınmaz, her kaynağın sonucu (hata dahil) yazılır.
class TaramaYoneticisi extends Notifier<TaramaDurumu> {
  @override
  TaramaDurumu build() => const TaramaDurumu();

  /// Kaynağın bir sonraki taranabileceği an; hemen taranabiliyorsa null.
  static DateTime? sonrakiTarama(IlanKaynagi k, KaynakDurumu? d, DateTime simdi) {
    final son = d?.sonTarama;
    if (son == null) return null;
    final sonraki = son.add(k.enAzAralik);
    return sonraki.isAfter(simdi) ? sonraki : null;
  }

  Future<TaramaOzeti?> tara() async {
    if (state.calisiyor) return null;
    state = TaramaDurumu(calisiyor: true, mesaj: 'Tarama başlıyor', sonOzet: state.sonOzet);

    final db = ref.read(veritabaniProvider);
    final depo = ref.read(ilanDeposuProvider);
    final simdi = ref.read(saatProvider);
    final istemci = ref.read(httpIstemciProvider);
    final bekle = ref.read(bekleProvider);

    final taranan = <String>[], bekleyen = <String>[];
    final hatalar = <String, String>{};
    var yeni = 0;

    try {
      final profil = await (db.select(db.kariyerProfili)..limit(1)).getSingleOrNull();
      final beceriler = await db.select(db.kariyerBecerileri).get();
      final hesap = EslesmeHesaplayici(profil: profil, beceriler: beceriler);
      final kelimeler = aramaKelimeleri(profil, beceriler);
      final durumlar = {for (final d in await depo.kaynakDurumlariniGetir()) d.kimlik: d};

      for (final k in ref.read(ilanKaynaklariProvider)) {
        final d = durumlar[k.kimlik];
        if (d != null && !d.acik) continue;
        if (sonrakiTarama(k, d, simdi()) != null) {
          bekleyen.add(k.ad);
          continue;
        }
        _mesaj('${k.ad} taranıyor');
        final baglam = TaramaBaglami(
          istemci: istemci,
          aramaKelimeleri: kelimeler,
          bilinenIdler: await depo.ayrintiliIdler(k.kimlik),
          bekle: bekle,
          ilerleme: _mesaj,
        );
        try {
          final gelen = await k.getir(baglam);
          final ilgili = gelen.where((h) => hesap.ilgiliMi(IlanMetni(baslik: h.baslik, aciklama: h.aciklama, etiketler: h.etiketler))).toList();
          final n = await depo.kaydet(k.kimlik, ilgili);
          yeni += n;
          await depo.taramaSonucunuYaz(k.kimlik, zaman: simdi(), bulunan: n);
        } catch (e) {
          // Hata da tarama sayılır: reddeden siteye hemen yeniden gidilmez.
          final mesaj = e is KaynakHatasi ? e.mesaj : 'Beklenmeyen hata: $e';
          hatalar[k.ad] = mesaj;
          await depo.taramaSonucunuYaz(k.kimlik, zaman: simdi(), hata: mesaj);
        }
        taranan.add(k.ad);
      }
    } finally {
      final ozet = TaramaOzeti(taranan: taranan, yeni: yeni, hatalar: hatalar, bekleyen: bekleyen);
      if (ref.mounted) state = TaramaDurumu(sonOzet: ozet);
    }
    return state.sonOzet;
  }

  void _mesaj(String m) {
    if (ref.mounted && state.calisiyor) state = TaramaDurumu(calisiyor: true, mesaj: m, sonOzet: state.sonOzet);
  }

  /// Arama kullanan kaynaklar (LinkedIn) için kelimeler: hedef roller; yoksa en güçlü becerilerle
  /// "Flutter Developer" gibi aramalar.
  static List<String> aramaKelimeleri(Profil? profil, List<Beceri> beceriler) {
    final roller = (profil?.hedefRoller ?? const <String>[]).map((r) => r.trim()).where((r) => r.isNotEmpty).toList();
    if (roller.isNotEmpty) return roller;
    final guclu = [...beceriler]..sort((a, b) => b.seviye.compareTo(a.seviye));
    return [for (final b in guclu.take(3)) '${b.ad} Developer'];
  }
}

final taramaProvider = NotifierProvider<TaramaYoneticisi, TaramaDurumu>(TaramaYoneticisi.new);

/// Açılışta ve açık kaldıkça [otomatikTaramaAraligi]'nda bir tarama başlatır. main() dinler;
/// testlerde dinlenmediği için çalışmaz.
final otomatikTaramaProvider = Provider<void>((ref) {
  void baslat() => unawaited(ref.read(taramaProvider.notifier).tara());
  final ilk = Timer(const Duration(seconds: 8), baslat);
  final duzenli = Timer.periodic(otomatikTaramaAraligi, (_) => baslat());
  ref.onDispose(() {
    ilk.cancel();
    duzenli.cancel();
  });
});
