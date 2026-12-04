import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/tema/olculer.dart';
import '../../core/tema/renkler.dart';
import '../../core/tema/yazi.dart';
import '../../shared/hareket.dart';
import '../../shared/sayfa.dart';
import 'basvurular/basvurular_ekrani.dart';
import 'basvurular/gelen_kutusu.dart';
import 'firmalar/firmalar_ekrani.dart';
import 'ilanlar/ilanlar_ekrani.dart';
import 'kariyer_ayarlari.dart';
import 'ozet/ozet_ekrani.dart';
import 'profil/profil_ekrani.dart';
import 'taslaklar/taslaklar_ekrani.dart';

/// Kariyer Masası'nın ekranları (bölüm 4.2).
enum KariyerSekmesi {
  ozet('Özet', LucideIcons.layoutDashboard),
  ilanlar('İlanlar', LucideIcons.listChecks),
  taslaklar('Taslaklar', LucideIcons.fileText),
  basvurular('Başvurularım', LucideIcons.send),
  firmalar('Firmalar', LucideIcons.building2),
  profil('Profil', LucideIcons.user),
  ayarlar('Ayarlar', LucideIcons.settings);

  const KariyerSekmesi(this.ad, this.simge);

  final String ad;
  final IconData simge;

  static KariyerSekmesi adindan(String? ad) => values.where((s) => s.name == ad).firstOrNull ?? ozet;
}

/// Seçili sekme adreste durur: `/modul/kariyer?sekme=profil`.
class KariyerEkrani extends StatelessWidget {
  const KariyerEkrani({super.key});

  static const baslik = 'Kariyer Masası';

  @override
  Widget build(BuildContext context) {
    final sekme = KariyerSekmesi.adindan(GoRouterState.of(context).uri.queryParameters['sekme']);
    final cubuk = KariyerSekmeCubugu(secili: sekme);
    return switch (sekme) {
      KariyerSekmesi.profil => ProfilEkrani(ustBolum: cubuk),
      KariyerSekmesi.ilanlar => IlanlarEkrani(ustBolum: cubuk),
      KariyerSekmesi.firmalar => FirmalarEkrani(ustBolum: cubuk),
      KariyerSekmesi.taslaklar => TaslaklarEkrani(ustBolum: cubuk),
      KariyerSekmesi.basvurular => BasvurularEkrani(ustBolum: cubuk),
      KariyerSekmesi.ozet => OzetEkrani(ustBolum: cubuk),
      KariyerSekmesi.ayarlar => SayfaIskeleti(baslik: baslik, ustBolum: cubuk, icerik: const [KariyerAyarlari()]),
    };
  }
}

class KariyerSekmeCubugu extends ConsumerWidget {
  const KariyerSekmeCubugu({super.key, required this.secili});
  final KariyerSekmesi secili;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final yeniCevap = ref.watch(yeniCevaplarProvider).length;
    return DecoratedBox(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: Renk.cizgi)),
    ),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final s in KariyerSekmesi.values)
            _Sekme(
              sekme: s,
              secili: s == secili,
              rozet: s == KariyerSekmesi.basvurular ? yeniCevap : 0,
              onTap: () => context.go('/modul/kariyer?sekme=${s.name}'),
            ),
        ],
      ),
    ),
  );
  }
}

class _Sekme extends StatelessWidget {
  const _Sekme({required this.sekme, required this.secili, required this.onTap, this.rozet = 0});

  final KariyerSekmesi sekme;
  final bool secili;

  /// Görülmemiş öğe sayısı (Başvurularım'da yeni cevaplar).
  final int rozet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: secili,
    label: rozet > 0 ? '${sekme.ad}, $rozet yeni' : sekme.ad,
    excludeSemantics: true,
    child: Dokunulabilir(
      onTap: onTap,
      basincaKucul: false,
      builder: (context, uzerinde, _) {
        final renk = secili ? Renk.yazi : (uzerinde ? Renk.yazi : Renk.soluk);
        return AnimatedContainer(
          duration: Hareket.orta,
          padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
          margin: const EdgeInsets.only(right: 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(sekme.simge, size: 16, color: secili ? Renk.vurgu : renk),
                  const SizedBox(width: 8),
                  Text(
                    sekme.ad,
                    style: Yazi.govdeKalin.copyWith(color: renk, fontWeight: secili ? FontWeight.w700 : FontWeight.w500),
                  ),
                  if (rozet > 0) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(color: Renk.ikinci, borderRadius: BorderRadius.circular(10)),
                      child: Text('$rozet', style: Yazi.yardimci.copyWith(color: Renk.zemin, fontWeight: FontWeight.w700, fontSize: 11)),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              AnimatedContainer(
                duration: Hareket.orta,
                curve: Hareket.egri,
                height: 2.5,
                width: secili ? 40 : 0,
                decoration: BoxDecoration(color: Renk.vurgu, borderRadius: BorderRadius.circular(2)),
              ),
            ],
          ),
        );
      },
    ),
  );
}
