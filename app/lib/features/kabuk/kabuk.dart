import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/moduller/moduller.dart';
import '../../core/tema/olculer.dart';
import '../../core/tema/renkler.dart';
import '../../core/tema/yazi.dart';
import '../../shared/hareket.dart';
import '../../shared/sayfa.dart';

/// Kabuk: solda menü, sağda açık sayfa. Dar pencerede menü simgelere küçülür.
class Kabuk extends ConsumerWidget {
  const Kabuk({super.key, required this.konum, required this.child});

  /// Açık sayfanın adresi (seçili menü satırı için).
  final String konum;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dar = MediaQuery.sizeOf(context).width < Olcu.darPencereSiniri;
    final katmanlar = ref.watch(modullerProvider).map((m) => m.katman).whereType<WidgetBuilder>();
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              YanMenu(konum: konum, dar: dar),
              VerticalDivider(width: 1, color: Renk.cizgi),
              Expanded(child: child),
            ],
          ),
          // Modüllerin her sayfanın üstündeki parçaları (hatırlatma kartları).
          for (final k in katmanlar) Builder(builder: k),
        ],
      ),
    );
  }
}

class YanMenu extends ConsumerWidget {
  const YanMenu({super.key, required this.konum, required this.dar});

  final String konum;
  final bool dar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moduller = ref.watch(modullerProvider);
    bool secili(String yol) => yol == '/' ? konum == '/' : konum == yol || konum.startsWith('$yol/');

    return AnimatedContainer(
      duration: Hareket.orta,
      curve: Hareket.egri,
      width: dar ? Olcu.darYanMenuGenisligi : Olcu.yanMenuGenisligi,
      color: Renk.zemin,
      padding: EdgeInsets.fromLTRB(dar ? 10 : 14, 20, dar ? 10 : 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MenuSatiri(ad: 'Ana sayfa', simge: LucideIcons.house, yol: '/', secili: secili('/'), dar: dar),
          const SizedBox(height: 22),
          if (!dar)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Text(trBuyukHarf('Modüller'), style: Yazi.ustEtiket),
            )
          else
            Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), child: Divider(color: Renk.cizgi)),
          for (final m in moduller)
            MenuSatiri(ad: m.ad, simge: m.simge, yol: m.yol, secili: secili(m.yol), dar: dar),
          const Spacer(),
          MenuSatiri(ad: 'Ayarlar', simge: LucideIcons.settings, yol: '/ayarlar', secili: secili('/ayarlar'), dar: dar),
        ],
      ),
    );
  }
}

class MenuSatiri extends StatelessWidget {
  const MenuSatiri({super.key, required this.ad, required this.simge, required this.yol, required this.secili, required this.dar});

  final String ad;
  final IconData simge;
  final String yol;
  final bool secili;
  final bool dar;

  @override
  Widget build(BuildContext context) {
    final satir = Semantics(
      selected: secili,
      button: true,
      label: ad,
      excludeSemantics: true,
      child: Dokunulabilir(
        // Seçiliyken de tıklanabilir: modülün içinden ana ekranına döner.
        onTap: () => context.go(yol),
        basincaKucul: false,
        builder: (context, uzerinde, _) => AnimatedContainer(
          duration: Hareket.orta,
          curve: Hareket.egri,
          height: 42,
          margin: const EdgeInsets.only(bottom: 4),
          padding: EdgeInsets.symmetric(horizontal: dar ? 0 : 12),
          decoration: BoxDecoration(
            color: secili ? Renk.yuzey : (uzerinde ? Renk.yuzey.withValues(alpha: 0.55) : Colors.transparent),
            borderRadius: BorderRadius.circular(Olcu.dugmeKosesi),
          ),
          child: Row(
            mainAxisAlignment: dar ? MainAxisAlignment.center : MainAxisAlignment.start,
            children: [
              // Seçili satırın solunda vurgu çizgisi.
              if (!dar)
                AnimatedContainer(
                  duration: Hareket.orta,
                  width: 3,
                  height: secili ? 18 : 0,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(color: Renk.vurgu, borderRadius: BorderRadius.circular(2)),
                ),
              Icon(simge, size: 19, color: secili ? Renk.vurgu : (uzerinde ? Renk.yazi : Renk.soluk)),
              if (!dar) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    ad,
                    overflow: TextOverflow.ellipsis,
                    style: Yazi.govdeKalin.copyWith(
                      fontWeight: secili ? FontWeight.w700 : FontWeight.w500,
                      color: secili || uzerinde ? Renk.yazi : Renk.soluk,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    return dar ? Tooltip(message: ad, child: satir) : satir;
  }
}
