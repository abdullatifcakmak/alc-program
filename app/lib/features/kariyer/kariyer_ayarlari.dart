import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/saat.dart';
import '../../core/tema/olculer.dart';
import '../../core/tema/renkler.dart';
import '../../core/tema/yazi.dart';
import '../../shared/sayfa.dart';
import 'ilanlar/ilan_veri.dart';
import 'ilanlar/kaynaklar/kaynaklar.dart';
import 'ilanlar/tarama.dart';

/// Kariyer Masası ayarları (bölüm 4.2 · Ayarlar). Hem modülün "Ayarlar" sekmesinde hem de
/// genel Ayarlar → Modül ayarları'nda görünür.
class KariyerAyarlari extends StatelessWidget {
  const KariyerAyarlari({super.key});

  static const _gelecekler = <(IconData, String, String, int)>[
    (LucideIcons.sparkles, 'Yazı üretici sırası', 'Claude Code → Gemini → şablon; sıra ve Gemini anahtarı.', 4),
    (LucideIcons.mail, 'Gönderen hesap', 'Gmail adresi ve Google uygulama şifresi (Windows güvenli deposunda).', 5),
    (LucideIcons.penLine, 'İmza', 'Maillerin sonundaki telefon, GitHub, LinkedIn ve site satırı.', 5),
    (LucideIcons.gauge, 'Günlük gönderim sınırı', 'Varsayılan 15 mail; mailler arasında 1–3 dakika bekleme.', 5),
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const KaynakAyarlari(),
      const SizedBox(height: Olcu.ogeArasi),
      BolumKarti(
        baslik: 'Sonraki ayarlar',
        aciklama: 'Bu ayarlar, kullanıldıkları bölümlerle birlikte gelecek.',
        child: Column(
          children: [
            for (final (simge, ad, aciklama, asama) in _gelecekler)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(simge, size: 18, color: Renk.soluk),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ad, style: Yazi.govdeKalin),
                          const SizedBox(height: 2),
                          Text(aciklama, style: Yazi.yardimci),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(color: Renk.yuzey2, borderRadius: BorderRadius.circular(20)),
                      child: Text('$asama. aşama', style: Yazi.yardimci.copyWith(fontSize: 12)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

/// İlan kaynakları: aç/kapat, son tarama ve sonucu, bir sonraki tarama zamanı.
class KaynakAyarlari extends ConsumerWidget {
  const KaynakAyarlari({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final durumlar = ref.watch(kaynakDurumlariProvider).value ?? const {};
    final simdi = ref.watch(saatProvider)();
    final saat = DateFormat('d MMM HH:mm', 'tr');

    return BolumKarti(
      baslik: 'İlan kaynakları',
      aciklama: 'Program açıkken 6 saatte bir, zamanı gelmiş açık kaynakları tarar. Her kaynağın kendi en kısa aralığı vardır.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final k in ref.watch(ilanKaynaklariProvider))
            Builder(
              builder: (context) {
                final d = durumlar[k.kimlik];
                final acik = d?.acik ?? true;
                final sonraki = TaramaYoneticisi.sonrakiTarama(k, d, simdi);
                final durum = d?.sonTarama == null
                    ? 'Henüz taranmadı'
                    : [
                        'Son tarama ${saat.format(d!.sonTarama!.toLocal())}',
                        if (d.sonHata.isEmpty) d.sonBulunan == 0 ? 'yeni ilan yok' : '${d.sonBulunan} yeni ilan',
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
              Expanded(
                child: Text(
                  'Kariyer.net, yenibiris ve Indeed programların okumasına izin vermiyor; bu sitelerdeki ilanları İlanlar → "İlan ekle" ile ekle.',
                  style: Yazi.yardimci,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
