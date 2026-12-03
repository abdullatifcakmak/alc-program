import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/saat.dart';
import '../../core/tema/olculer.dart';
import '../../core/tema/renkler.dart';
import '../../core/tema/yazi.dart';
import '../../shared/sayfa.dart';
import 'basvurular/gonderim_ayarlari_karti.dart';
import 'firmalar/firma_tarama.dart';
import 'ilanlar/ilan_veri.dart';
import 'ilanlar/kaynaklar/kaynak_temeli.dart';
import 'ilanlar/kaynaklar/kaynaklar.dart';
import 'ilanlar/tarama.dart';
import 'taslaklar/yazi_ayarlari_karti.dart';

/// Kariyer Masası ayarları (bölüm 4.2 · Ayarlar). Hem modülün "Ayarlar" sekmesinde hem de
/// genel Ayarlar → Modül ayarları'nda görünür.
class KariyerAyarlari extends StatelessWidget {
  const KariyerAyarlari({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      GonderimAyarlariKarti(),
      SizedBox(height: Olcu.ogeArasi),
      YaziAyarlariKarti(),
      SizedBox(height: Olcu.ogeArasi),
      KaynakAyarlari(),
      SizedBox(height: Olcu.ogeArasi),
      RehberAyarlari(),
    ],
  );
}

/// İlan kaynakları: aç/kapat, son tarama ve sonucu, bir sonraki tarama zamanı.
class KaynakAyarlari extends ConsumerWidget {
  const KaynakAyarlari({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _KaynakListesi(
    baslik: 'İlan kaynakları',
    aciklama: 'Program açıkken 6 saatte bir, zamanı gelmiş açık kaynakları tarar. Her kaynağın kendi en kısa aralığı vardır.',
    kaynaklar: ref.watch(ilanKaynaklariProvider),
    bulunanAdi: 'yeni ilan',
    not: 'Kariyer.net, yenibiris ve Indeed programların okumasına izin vermiyor; bu sitelerdeki ilanları İlanlar → "İlan ekle" ile ekle.',
  );
}

/// Firma rehberleri (teknoparklar): aç/kapat ve son okuma.
class RehberAyarlari extends ConsumerWidget {
  const RehberAyarlari({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _KaynakListesi(
    baslik: 'Firma rehberleri',
    aciklama: 'Teknopark firma rehberleri ayda bir okunur; firma siteleri her taramada $taramaBasinaInceleme tane incelenir.',
    kaynaklar: ref.watch(firmaRehberleriProvider),
    bulunanAdi: 'yeni firma',
    not: 'Teknopark İstanbul programların okumasına izin vermiyor; oradaki bir firmayı Firmalar → "Firma ekle" ile ekle.',
  );
}

class _KaynakListesi extends ConsumerWidget {
  const _KaynakListesi({
    required this.baslik,
    required this.aciklama,
    required this.kaynaklar,
    required this.bulunanAdi,
    required this.not,
  });

  final String baslik;
  final String aciklama;
  final List<TaranabilirKaynak> kaynaklar;
  final String bulunanAdi;
  final String not;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final durumlar = ref.watch(kaynakDurumlariProvider).value ?? const {};
    final simdi = ref.watch(saatProvider)();
    final saat = DateFormat('d MMM HH:mm', 'tr');

    return BolumKarti(
      baslik: baslik,
      aciklama: aciklama,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final k in kaynaklar)
            Builder(
              builder: (context) {
                final d = durumlar[k.kimlik];
                final acik = d?.acik ?? true;
                final sonraki = TaramaYoneticisi.sonrakiTarama(k, d, simdi);
                final durum = d?.sonTarama == null
                    ? 'Henüz taranmadı'
                    : [
                        'Son tarama ${saat.format(d!.sonTarama!.toLocal())}',
                        if (d.sonHata.isEmpty) d.sonBulunan == 0 ? '$bulunanAdi yok' : '${d.sonBulunan} $bulunanAdi',
                        if (sonraki != null && acik) 'sonraki en erken ${saat.format(sonraki.toLocal())}',
                      ].join(' · ');
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(k.ad, style: Yazi.govdeKalin.copyWith(color: acik ? Renk.yazi : Renk.soluk)),
                            const SizedBox(height: 2),
                            Text(k.aciklama, style: Yazi.yardimci),
                            const SizedBox(height: 2),
                            Text(durum, style: Yazi.yardimci.copyWith(fontSize: 12)),
                            if (d != null && d.sonHata.isNotEmpty)
                              Text(d.sonHata, style: Yazi.yardimci.copyWith(fontSize: 12, color: Renk.uyari)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Semantics(
                        label: '${k.ad} kaynağı',
                        child: Switch(
                          value: acik,
                          activeThumbColor: Renk.vurguUstu,
                          activeTrackColor: Renk.vurgu,
                          onChanged: (v) => ref.read(ilanDeposuProvider).kaynagiAc(k.kimlik, v),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(LucideIcons.info, size: 16, color: Renk.soluk),
              const SizedBox(width: 10),
              Expanded(child: Text(not, style: Yazi.yardimci)),
            ],
          ),
        ],
      ),
    );
  }
}
