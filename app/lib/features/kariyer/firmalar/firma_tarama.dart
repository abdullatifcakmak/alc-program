import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/saat.dart';
import '../../../core/veritabani/veritabani_saglayici.dart';
import '../ilanlar/ilan_veri.dart';
import '../ilanlar/kaynaklar/kaynak_temeli.dart';
import '../ilanlar/tarama.dart';
import '../ilanlar/teknolojiler.dart';
import 'firma_rehberleri.dart';
import 'firma_veri.dart';
import 'site_inceleme.dart';

final firmaRehberleriProvider = Provider<List<FirmaRehberi>>((ref) => tumRehberler);

/// Bir taramada sitesi incelenen en fazla firma: siteler yorulmasın, tarama uzamasın.
const taramaBasinaInceleme = 25;

class FirmaTaramaDurumu {
  const FirmaTaramaDurumu({this.calisiyor = false, this.mesaj = '', this.sonOzet});
  final bool calisiyor;
  final String mesaj;
  final String? sonOzet;
}

/// Firma taraması (bölüm 4.5): zamanı gelmiş rehberleri okur, Türkiye ilanlarındaki firmaları ekler,
/// sırası gelen firmaların sitelerini inceler (e-posta, teknoloji, kariyer sayfası).
class FirmaTaramaYoneticisi extends Notifier<FirmaTaramaDurumu> {
  @override
  FirmaTaramaDurumu build() => const FirmaTaramaDurumu();

  Future<String?> tara({int inceleme = taramaBasinaInceleme}) async {
    if (state.calisiyor) return null;
    _mesaj('Firma taraması başlıyor', basla: true);
    final depo = ref.read(firmaDeposuProvider);
    final ilanDeposu = ref.read(ilanDeposuProvider);
    final simdi = ref.read(saatProvider);
    final istemci = ref.read(httpIstemciProvider);
    final bekle = ref.read(bekleProvider);

    var rehberSayisi = 0, yeniFirma = 0, incelenen = 0, eposta = 0;
    final hatalar = <String>[];
    try {
      // 1. Rehberler
      final durumlar = {for (final d in await ilanDeposu.kaynakDurumlariniGetir()) d.kimlik: d};
      for (final r in ref.read(firmaRehberleriProvider)) {
        final d = durumlar[r.kimlik];
        if ((d != null && !d.acik) || TaramaYoneticisi.sonrakiTarama(r, d, simdi()) != null) continue;
        _mesaj('${r.ad} okunuyor');
        try {
          final b = TaramaBaglami(istemci: istemci, aramaKelimeleri: const [], bilinenIdler: const {}, bekle: bekle, ilerleme: _mesaj);
          final n = await depo.rehberFirmalariniKaydet(r.kimlik, await r.getir(b));
          yeniFirma += n;
          await ilanDeposu.taramaSonucunuYaz(r.kimlik, zaman: simdi(), bulunan: n);
        } catch (e) {
          final m = e is KaynakHatasi ? e.mesaj : 'Beklenmeyen hata: $e';
          hatalar.add('${r.ad}: $m');
          await ilanDeposu.taramaSonucunuYaz(r.kimlik, zaman: simdi(), hata: m);
        }
        rehberSayisi++;
      }

      // 2. İlanlardaki firmalar
      yeniFirma += await depo.ilanFirmalariniEkle(await ilanDeposu.tumu());

      // 3. Siteler
      final sira = await depo.incelemeSirasi(inceleme);
      final inceleyici = await _inceleyici();
      for (final (i, f) in sira.indexed) {
        _mesaj('Firma siteleri inceleniyor ${i + 1}/${sira.length}: ${f.ad}');
        if (i > 0) await TaramaBaglami(istemci: istemci, aramaKelimeleri: const [], bilinenIdler: const {}, bekle: bekle).nazikBekle();
        final s = await _firmayiIncele(f.id, inceleyici);
        incelenen++;
        eposta += s;
      }
    } finally {
      final parca = <String>[
        if (rehberSayisi > 0) '$rehberSayisi rehber okundu',
        yeniFirma == 0 ? 'yeni firma yok' : '$yeniFirma yeni firma',
        if (incelenen > 0) '$incelenen firmanın sitesi incelendi${eposta > 0 ? ', $eposta firmada e-posta bulundu' : ''}',
        if (hatalar.isNotEmpty) hatalar.join(' · '),
      ];
      if (ref.mounted) state = FirmaTaramaDurumu(sonOzet: '${parca.join(', ')}.');
    }
    return state.sonOzet;
  }

  /// Tek firmanın sitesini şimdi inceler ("Siteyi incele"). Dönen: bulunan e-posta sayısı ya da hata.
  Future<String> tekFirmayiIncele(int id) async {
    if (state.calisiyor) return 'Şu anda bir tarama sürüyor; bitince yeniden dene.';
    _mesaj('Site inceleniyor', basla: true);
    try {
      await _firmayiIncele(id, await _inceleyici());
      final f = await ref.read(firmaDeposuProvider).bul(id);
      if (f == null) return 'Firma bulunamadı.';
      if (f.incelemeHatasi.isNotEmpty) return f.incelemeHatasi;
      return f.epostalar.isEmpty
          ? 'Site incelendi; başvuru için uygun e-posta adresi bulunamadı.'
          : 'Site incelendi; ${f.epostalar.length} e-posta adresi bulundu.';
    } finally {
      if (ref.mounted) state = FirmaTaramaDurumu(sonOzet: state.sonOzet);
    }
  }

  Future<SiteInceleyici> _inceleyici() async {
    final db = ref.read(veritabaniProvider);
    final beceriler = await db.select(db.kariyerBecerileri).get();
    final bekle = ref.read(bekleProvider);
    final b = TaramaBaglami(istemci: ref.read(httpIstemciProvider), aramaKelimeleri: const [], bilinenIdler: const {}, bekle: bekle);
    return SiteInceleyici(
      istemci: ref.read(httpIstemciProvider),
      bekle: () => b.nazikBekle(),
      terimler: TerimBulucu([...bilinenTeknolojiler, for (final x in beceriler) (x.ad, x.esAnlamlilar)]),
    );
  }

  /// 1 döner: firmada e-posta bulunduysa.
  Future<int> _firmayiIncele(int id, SiteInceleyici inceleyici) async {
    final depo = ref.read(firmaDeposuProvider);
    final f = await depo.bul(id);
    if (f == null) return 0;
    var site = f.webSitesi;
    String? bulunan;
    if (site.isEmpty && f.rehberAyrintisi.isNotEmpty) {
      for (final r in ref.read(firmaRehberleriProvider).where((r) => f.kaynaklar.contains(r.kimlik))) {
        try {
          site = await r.siteyiBul(ref.read(httpIstemciProvider), (ad: f.ad, rehberAyrintisi: f.rehberAyrintisi));
        } catch (_) {
          site = '';
        }
        if (site.isNotEmpty) break;
      }
      bulunan = site;
    }
    if (site.isEmpty) {
      await depo.incelemeyiYaz(id, const SiteBilgisi(hata: 'Web sitesi bilinmiyor; firmanın ayrıntısından elle eklenebilir.'));
      return 0;
    }
    final s = await inceleyici.incele(site);
    await depo.incelemeyiYaz(id, s, bulunanSite: bulunan);
    return s.epostalar.isNotEmpty ? 1 : 0;
  }

  void _mesaj(String m, {bool basla = false}) {
    if (!ref.mounted) return;
    if (basla || state.calisiyor) state = FirmaTaramaDurumu(calisiyor: true, mesaj: m, sonOzet: state.sonOzet);
  }
}

final firmaTaramaProvider = NotifierProvider<FirmaTaramaYoneticisi, FirmaTaramaDurumu>(FirmaTaramaYoneticisi.new);
