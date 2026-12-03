import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/tema/olculer.dart';
import '../../../core/tema/renkler.dart';
import '../../../core/tema/yazi.dart';
import '../../../shared/dugmeler.dart';
import 'gonderim.dart';

/// Gönderim sırasının durumu: gönderilen, bekleyen, son sonuç. Sıra boşsa ve söz yoksa görünmez.
class GonderimCubugu extends ConsumerWidget {
  const GonderimCubugu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(gonderimKuyruguProvider);
    if (d.bos && d.mesaj.isEmpty) return const SizedBox.shrink();
    final bekleyen = d.sira.length;
    final String metin;
    if (d.gonderilen != null) {
      metin = bekleyen == 0 ? 'Mail gönderiliyor…' : 'Mail gönderiliyor… Sırada $bekleyen mail daha var.';
    } else if (bekleyen > 0) {
      metin = d.sonraki == null
          ? 'Sırada $bekleyen mail var.'
          : 'Sırada $bekleyen mail var; sıradaki ${DateFormat('HH:mm', 'tr').format(d.sonraki!)} civarı gider (mailler arası 1–3 dakika).';
    } else {
      metin = d.mesaj;
    }
    final calisiyor = !d.bos;
    final renk = calisiyor ? Renk.vurgu : (d.hata ? Renk.uyari : Renk.ikinci);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(
        color: renk.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(Olcu.kartKosesi),
        border: Border.all(color: renk.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          if (calisiyor)
            SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: renk))
          else
            Icon(d.hata ? LucideIcons.triangleAlert : LucideIcons.circleCheck, size: 16, color: renk),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(metin, style: Yazi.govde),
                if (calisiyor && d.mesaj.isNotEmpty)
                  Text('Son: ${d.mesaj}', style: Yazi.yardimci.copyWith(color: d.hata ? Renk.uyari : Renk.soluk)),
              ],
            ),
          ),
          if (bekleyen > 0)
            Dugme(
              metin: 'Sırayı durdur',
              tur: DugmeTuru.sade,
              onPressed: () => ref.read(gonderimKuyruguProvider.notifier).durdur(),
            )
          else if (!calisiyor)
            SimgeDugmesi(simge: LucideIcons.x, ipucu: 'Kapat', boyut: 28, onPressed: () => ref.read(gonderimKuyruguProvider.notifier).sozuKapat()),
        ],
      ),
    );
  }
}
