import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/tema/olculer.dart';
import '../../core/tema/renkler.dart';
import '../../core/tema/yazi.dart';
import '../../core/veritabani/veritabani.dart';
import '../../shared/hareket.dart';
import '../../shared/sayfa.dart';
import 'gorev_kurallari.dart';
import 'veri/gorev_tablolari.dart';

/// Listelere seçilebilen simgeler; veritabanında anahtar saklanır.
const listeSimgeleri = <String, IconData>{
  'liste': LucideIcons.list,
  'is': LucideIcons.briefcase,
  'ev': LucideIcons.house,
  'alisveris': LucideIcons.shoppingCart,
  'saglik': LucideIcons.heartPulse,
  'okul': LucideIcons.graduationCap,
  'para': LucideIcons.wallet,
  'kod': LucideIcons.code,
  'yildiz': LucideIcons.star,
  'seyahat': LucideIcons.plane,
  'kitap': LucideIcons.bookOpen,
  'spor': LucideIcons.dumbbell,
  'hedef': LucideIcons.target,
  'kahve': LucideIcons.coffee,
  'hediye': LucideIcons.gift,
  'muzik': LucideIcons.music,
  'araba': LucideIcons.car,
  'aile': LucideIcons.users,
  'fikir': LucideIcons.sparkles,
  'sanat': LucideIcons.palette,
};

IconData listeSimgesi(String anahtar) => listeSimgeleri[anahtar] ?? LucideIcons.list;

/// Akıllı görünümlerin simgeleri.
IconData gorunumSimgesi(GorunumTuru t) => switch (t) {
  GorunumTuru.bugun => LucideIcons.sun,
  GorunumTuru.yaklasan => LucideIcons.calendarDays,
  GorunumTuru.onemli => LucideIcons.star,
  GorunumTuru.planli => LucideIcons.calendarClock,
  GorunumTuru.tumu => LucideIcons.layers,
  GorunumTuru.gelenKutusu => LucideIcons.inbox,
  GorunumTuru.tamamlanan => LucideIcons.circleCheckBig,
  GorunumTuru.liste => LucideIcons.list,
  GorunumTuru.etiket => LucideIcons.hash,
};

/// "Yarın 15:00", "Bugün", "8 Ara".
String tarihMetni(DateTime t, bool saatVar, DateTime simdi) => saatVar ? '${Gun.ad(t, simdi)} ${Gun.saat(t)}' : Gun.ad(t, simdi);

/// Yuvarlak tamamlama kutusu; kenarı önceliğin renginde.
class GorevKutusu extends StatelessWidget {
  const GorevKutusu({super.key, required this.tamam, required this.oncelik, required this.degisti, this.boyut = 22, this.ad = ''});

  final bool tamam;
  final int oncelik;
  final ValueChanged<bool> degisti;
  final double boyut;

  /// Ekran okuyucu için görevin adı.
  final String ad;

  @override
  Widget build(BuildContext context) {
    final renk = oncelik > 0 ? Renk.oncelikRengi(oncelik) : Renk.alanKenari;
    return Semantics(
      checked: tamam,
      button: true,
      label: tamam ? '$ad: tamamlanmadı olarak işaretle' : '$ad: tamamla',
      excludeSemantics: true,
      child: Dokunulabilir(
        onTap: () => degisti(!tamam),
        builder: (context, uzerinde, _) => AnimatedContainer(
          duration: Hareket.orta,
          curve: Hareket.egri,
          width: boyut,
          height: boyut,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: tamam ? Renk.ikinci : (uzerinde ? renk.withValues(alpha: 0.16) : Colors.transparent),
            border: Border.all(color: tamam ? Renk.ikinci : renk, width: oncelik > 0 ? 2 : 1.6),
          ),
          child: AnimatedSwitcher(
            duration: Hareket.hizli,
            transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
            child: tamam || uzerinde
                ? Icon(LucideIcons.check, key: ValueKey(tamam), size: boyut * 0.62, color: tamam ? Renk.zemin : renk)
                : const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

/// Görev satırında küçük bilgi parçası: simge + yazı.
class _Bilgi extends StatelessWidget {
  const _Bilgi(this.simge, this.metin, {this.renk});
  final IconData simge;
  final String? metin;
  final Color? renk;

  @override
  Widget build(BuildContext context) {
    final r = renk ?? Renk.soluk;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(simge, size: 13, color: r),
        if (metin != null) ...[const SizedBox(width: 4), Text(metin!, style: Yazi.yardimci.copyWith(color: r, fontSize: 12.5))],
      ],
    );
  }
}

/// Görev listesindeki bir satır.
class GorevSatiri extends StatelessWidget {
  const GorevSatiri({
    super.key,
    required this.gorev,
    required this.simdi,
    required this.secili,
    required this.tamamla,
    required this.sec,
    required this.onemDegisti,
    this.liste,
    this.adimlar = const [],
    this.menu,
  });

  final Gorev gorev;
  final DateTime simdi;
  final bool secili;
  final ValueChanged<bool> tamamla;
  final VoidCallback sec;
  final ValueChanged<bool> onemDegisti;

  /// Liste görünümünde değilse görevin listesi (adı ve rengi gösterilir).
  final GorevListesi? liste;
  final List<GorevAdimi> adimlar;

  /// Sağ tıklayınca açılan menü (konumu verilir).
  final void Function(Offset konum)? menu;

  @override
  Widget build(BuildContext context) {
    final g = gorev;
    final gecikmis = !g.tamamlandi && g.gecikmis(simdi);
    final biten = adimlar.where((a) => a.tamamlandi).length;
    final bilgiler = <Widget>[
      if (g.bugunePlanlandi(simdi) && !g.bugunMu(simdi)) _Bilgi(LucideIcons.sun, 'Bugün'),
      if (g.sonTarih != null)
        _Bilgi(
          g.saatVar ? LucideIcons.clock : LucideIcons.calendar,
          tarihMetni(g.sonTarih!, g.saatVar, simdi),
          renk: gecikmis ? Renk.uyari : (g.bugunMu(simdi) && !g.tamamlandi ? Renk.vurgu : null),
        ),
      if (g.tekrar.isNotEmpty) const _Bilgi(LucideIcons.repeat, null),
      if (g.hatirlatma != null && !g.tamamlandi) const _Bilgi(LucideIcons.bell, null),
      if (adimlar.isNotEmpty) _Bilgi(LucideIcons.listChecks, '$biten/${adimlar.length}'),
      if (g.notlar.trim().isNotEmpty) const _Bilgi(LucideIcons.stickyNote, null),
      if (liste != null) _ListeAdi(liste!),
      for (final e in g.etiketler) Text('#$e', style: Yazi.yardimci.copyWith(color: Renk.ikinci, fontSize: 12.5)),
    ];
    final onemli = g.oncelik == Oncelik.yuksek.index;

    return Semantics(
      selected: secili,
      child: GestureDetector(
        onSecondaryTapUp: menu == null ? null : (d) => menu!(d.globalPosition),
        child: Dokunulabilir(
          onTap: sec,
          basincaKucul: false,
          builder: (context, uzerinde, _) => AnimatedContainer(
            duration: Hareket.hizli,
            padding: const EdgeInsets.fromLTRB(14, 11, 8, 11),
            decoration: BoxDecoration(
              color: secili ? Renk.vurgu.withValues(alpha: 0.10) : (uzerinde ? Renk.yuzey2 : Renk.yuzey),
              borderRadius: BorderRadius.circular(Olcu.dugmeKosesi + 2),
              border: Border.all(color: secili ? Renk.vurgu.withValues(alpha: 0.55) : Renk.cizgi),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                GorevKutusu(tamam: g.tamamlandi, oncelik: g.oncelik, degisti: tamamla, ad: g.baslik),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedDefaultTextStyle(
                        duration: Hareket.orta,
                        style: Yazi.govde.copyWith(
                          color: g.tamamlandi ? Renk.soluk : Renk.yazi,
                          decoration: g.tamamlandi ? TextDecoration.lineThrough : null,
                          decorationColor: Renk.soluk,
                        ),
                        child: Text(g.baslik, maxLines: 2, overflow: TextOverflow.ellipsis),
                      ),
                      if (bilgiler.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Wrap(spacing: 12, runSpacing: 2, crossAxisAlignment: WrapCrossAlignment.center, children: bilgiler),
                      ],
                    ],
                  ),
                ),
                if (!g.tamamlandi)
                  Tooltip(
                    message: onemli ? 'Önemli işaretini kaldır' : 'Önemli olarak işaretle',
                    child: Semantics(
                      button: true,
                      checked: onemli,
                      label: 'Önemli',
                      excludeSemantics: true,
                      child: Dokunulabilir(
                        onTap: () => onemDegisti(!onemli),
                        builder: (context, ustunde, _) => Padding(
                          padding: const EdgeInsets.all(8),
                          child: AnimatedOpacity(
                            duration: Hareket.hizli,
                            opacity: onemli || uzerinde || ustunde ? 1 : 0,
                            child: Icon(
                              LucideIcons.star,
                              size: 18,
                              color: onemli ? Renk.uyari : (ustunde ? Renk.yazi : Renk.soluk),
                              fill: onemli ? 1 : 0,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ListeAdi extends StatelessWidget {
  const _ListeAdi(this.liste);
  final GorevListesi liste;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(listeSimgesi(liste.simge), size: 13, color: Renk.listeRengi(liste.renk)),
      const SizedBox(width: 4),
      Text(liste.ad, style: Yazi.yardimci.copyWith(fontSize: 12.5)),
    ],
  );
}

/// "GECİKMİŞ · 2" gibi grup başlığı.
class GrupBasligi extends StatelessWidget {
  const GrupBasligi({super.key, required this.baslik, required this.sayi, this.uyari = false});
  final String baslik;
  final int sayi;
  final bool uyari;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
    child: Semantics(
      header: true,
      child: Row(
        children: [
          Text(trBuyukHarf(baslik), style: Yazi.ustEtiket.copyWith(color: uyari ? Renk.uyari : Renk.soluk)),
          const SizedBox(width: 8),
          Text('$sayi', style: Yazi.sayi.copyWith(color: uyari ? Renk.uyari : Renk.soluk, fontSize: 11.5)),
        ],
      ),
    ),
  );
}

/// Liste rengi ve simgesiyle küçük rozet.
class ListeRozeti extends StatelessWidget {
  const ListeRozeti({super.key, required this.renk, required this.simge, this.boyut = 28});
  final int renk;
  final String simge;
  final double boyut;

  @override
  Widget build(BuildContext context) {
    final r = Renk.listeRengi(renk);
    return Container(
      width: boyut,
      height: boyut,
      decoration: BoxDecoration(color: r.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(boyut * 0.3)),
      child: Icon(listeSimgesi(simge), size: boyut * 0.55, color: r),
    );
  }
}
