import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/moduller/alc_modulu.dart';
import '../../core/moduller/moduller.dart';
import '../../core/saat.dart';
import '../../core/tema/olculer.dart';
import '../../core/tema/renkler.dart';
import '../../core/tema/yazi.dart';
import '../../shared/hareket.dart';
import '../../shared/sayfa.dart';

/// Ana sayfa: selamlama ve modül kartları (bölüm 3).
class AnaSayfa extends ConsumerWidget {
  const AnaSayfa({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final simdi = ref.watch(saatProvider)();
    final moduller = ref.watch(modullerProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(Olcu.sayfaYatay, 48, Olcu.sayfaYatay, Olcu.sayfaDikey),
      children: [
        icerikSiniri(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BelirerekGel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trBuyukHarf(DateFormat('d MMMM y, EEEE', 'tr_TR').format(simdi)),
                      style: Yazi.ustEtiket.copyWith(color: Renk.ikinci),
                    ),
                    const SizedBox(height: 10),
                    Semantics(header: true, child: Text('${selamlama(simdi)}.', style: Yazi.vitrin)),
                    const SizedBox(height: 10),
                    Text('Başlamak için bir modül seç.', style: Yazi.govde.copyWith(color: Renk.soluk, fontSize: 16)),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              Text(trBuyukHarf('Modüller'), style: Yazi.ustEtiket),
              const SizedBox(height: 14),
              Wrap(
                spacing: Olcu.ogeArasi,
                runSpacing: Olcu.ogeArasi,
                children: [
                  for (final (i, m) in moduller.indexed)
                    BelirerekGel(
                      gecikme: Duration(milliseconds: 80 + 60 * i),
                      child: ModulKarti(modul: m),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ModulKarti extends ConsumerWidget {
  const ModulKarti({super.key, required this.modul});
  final AlcModulu modul;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ozet = modul.ozet == null ? null : ref.watch(modul.ozet!);
    return Semantics(
      button: true,
      label: '${modul.ad}. ${modul.aciklama}${ozet == null ? '' : ' $ozet'}',
      excludeSemantics: true,
      child: Dokunulabilir(
        onTap: () => context.go(modul.yol),
        builder: (context, uzerinde, _) => AnimatedContainer(
          duration: Hareket.orta,
          curve: Hareket.egri,
          width: 352,
          height: 228,
          padding: const EdgeInsets.all(Olcu.kartIcBosluk),
          decoration: BoxDecoration(
            color: uzerinde ? Renk.yuzey2 : Renk.yuzey,
            borderRadius: BorderRadius.circular(Olcu.kartKosesi),
            border: Border.all(color: uzerinde ? Renk.vurgu.withValues(alpha: 0.55) : Renk.cizgi),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: Renk.vurgu.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
                    child: Icon(modul.simge, size: 22, color: Renk.vurgu),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: ozet == null
                          ? null
                          : Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(color: Renk.ikinci.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(20)),
                              child: Text(
                                ozet,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Yazi.yardimci.copyWith(color: Renk.ikinci, fontWeight: FontWeight.w600),
                              ),
                            ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(modul.ad, style: Yazi.kartBasligi),
              const SizedBox(height: 6),
              Expanded(
                child: Text(modul.aciklama, style: Yazi.yardimci, maxLines: 3, overflow: TextOverflow.ellipsis),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text('Aç', style: Yazi.dugme.copyWith(color: uzerinde ? Renk.vurgu : Renk.soluk)),
                  AnimatedSlide(
                    duration: Hareket.hizli,
                    offset: uzerinde ? const Offset(0.3, 0) : Offset.zero,
                    child: Icon(LucideIcons.arrowRight, size: 16, color: uzerinde ? Renk.vurgu : Renk.soluk),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
