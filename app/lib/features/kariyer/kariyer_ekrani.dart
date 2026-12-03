import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/tema/olculer.dart';
import '../../core/tema/renkler.dart';
import '../../core/tema/yazi.dart';
import '../../shared/dugmeler.dart';
import '../../shared/hareket.dart';
import '../../shared/sayfa.dart';
import 'firmalar/firmalar_ekrani.dart';
import 'ilanlar/ilanlar_ekrani.dart';
import 'kariyer_ayarlari.dart';
import 'profil/profil_ekrani.dart';

/// Kariyer Masası'nın ekranları (bölüm 4.2). Hazır olmayanlar hangi aşamada geleceğini söyler.
enum KariyerSekmesi {
  ozet(
    'Özet',
    LucideIcons.layoutDashboard,
    5,
    'Bugün bulunan ilanlar, onay bekleyen taslaklar, bu hafta gönderilenler ve cevap gelenler burada özetlenecek.',
  ),
  ilanlar('İlanlar', LucideIcons.listChecks, null, ''),
  taslaklar(
    'Taslaklar',
    LucideIcons.fileText,
    4,
    'Her ilan için hazırlanan başvuru mailleri: konu, metin, alıcı ve CV eki düzenlenebilecek; "Yeniden yaz" ve "Gönder".',
  ),
  basvurular(
    'Başvurularım',
    LucideIcons.send,
    5,
    'Gönderilen her başvuru ve durumu (gönderildi, cevap geldi, görüşme, olumsuz, teklif), notlar ve hatırlatma taslakları.',
  ),
  firmalar('Firmalar', LucideIcons.building2, null, ''),
  profil('Profil', LucideIcons.user, null, ''),
  ayarlar('Ayarlar', LucideIcons.settings, null, '');

  const KariyerSekmesi(this.ad, this.simge, this.asama, this.gelecek);

  final String ad;
  final IconData simge;

  /// Hazır değilse geleceği aşama (docs/PROJE_BRIFI.md bölüm 8).
  final int? asama;
  final String gelecek;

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
      KariyerSekmesi.ayarlar => SayfaIskeleti(baslik: baslik, ustBolum: cubuk, icerik: const [KariyerAyarlari()]),
      _ => SayfaIskeleti(
        baslik: baslik,
        ustBolum: cubuk,
        icerik: [YakindaKarti(sekme: sekme)],
      ),
    };
  }
}

class KariyerSekmeCubugu extends StatelessWidget {
  const KariyerSekmeCubugu({super.key, required this.secili});
  final KariyerSekmesi secili;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: Renk.cizgi)),
    ),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final s in KariyerSekmesi.values)
            _Sekme(sekme: s, secili: s == secili, onTap: () => context.go('/modul/kariyer?sekme=${s.name}')),
        ],
      ),
    ),
  );
}

class _Sekme extends StatelessWidget {
  const _Sekme({required this.sekme, required this.secili, required this.onTap});

  final KariyerSekmesi sekme;
  final bool secili;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: secili,
    label: sekme.ad,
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

/// Henüz yapılmamış bölüm: ne olacağı ve hangi aşamada geleceği.
class YakindaKarti extends StatelessWidget {
  const YakindaKarti({super.key, required this.sekme});
  final KariyerSekmesi sekme;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(36),
    decoration: BoxDecoration(
      color: Renk.yuzey,
      borderRadius: BorderRadius.circular(Olcu.kartKosesi),
      border: Border.all(color: Renk.cizgi),
    ),
    child: Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(color: Renk.vurgu.withValues(alpha: 0.14), shape: BoxShape.circle),
          child: Icon(sekme.simge, size: 24, color: Renk.vurgu),
        ),
        const SizedBox(height: 16),
        Text('${sekme.ad} ${sekme.asama}. aşamada gelecek', style: Yazi.kartBasligi, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            sekme.gelecek,
            style: Yazi.govde.copyWith(color: Renk.soluk),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 22),
        Dugme(
          metin: 'Profili düzenle',
          simge: LucideIcons.user,
          tur: DugmeTuru.ikincil,
          onPressed: () => context.go('/modul/kariyer?sekme=profil'),
        ),
      ],
    ),
  );
}
