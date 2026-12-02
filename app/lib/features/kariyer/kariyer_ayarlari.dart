import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/tema/renkler.dart';
import '../../core/tema/yazi.dart';
import '../../shared/sayfa.dart';

/// Kariyer Masası ayarları (bölüm 4.2 · Ayarlar). Hem modülün "Ayarlar" sekmesinde hem de
/// genel Ayarlar → Modül ayarları'nda görünür. Ayarlar ilgili aşamalarla birlikte gelir.
class KariyerAyarlari extends StatelessWidget {
  const KariyerAyarlari({super.key});

  static const _gelecekler = <(IconData, String, String, int)>[
    (LucideIcons.rss, 'İlan kaynakları', 'Remotive, RemoteOK, LinkedIn, Kariyer.net gibi kaynakları açıp kapatma.', 2),
    (LucideIcons.sparkles, 'Yazı üretici sırası', 'Claude Code → Gemini → şablon; sıra ve Gemini anahtarı.', 4),
    (LucideIcons.mail, 'Gönderen hesap', 'Gmail adresi ve Google uygulama şifresi (Windows güvenli deposunda).', 5),
    (LucideIcons.penLine, 'İmza', 'Maillerin sonundaki telefon, GitHub, LinkedIn ve site satırı.', 5),
    (LucideIcons.gauge, 'Günlük gönderim sınırı', 'Varsayılan 15 mail; mailler arasında 1–3 dakika bekleme.', 5),
  ];

  @override
  Widget build(BuildContext context) => BolumKarti(
    baslik: 'Kariyer Masası ayarları',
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
  );
}
