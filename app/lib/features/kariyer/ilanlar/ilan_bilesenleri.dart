import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/tema/olculer.dart';
import '../../../core/tema/renkler.dart';
import '../../../core/tema/yazi.dart';
import '../../../core/veritabani/veritabani.dart';
import '../../../shared/dugmeler.dart';
import '../../../shared/etiket_girisi.dart';
import '../../../shared/hareket.dart';
import '../veri/kariyer_tablolari.dart';
import 'eslesme.dart';
import 'ilan_listesi.dart';
import 'kaynaklar/kaynaklar.dart';

/// "Firma · Konum · Uzaktan"
String ilanAltSatiri(Ilan i, EslesmeSonucu s) => [
  if (i.firma.isNotEmpty) i.firma,
  if (i.konum.isNotEmpty) i.konum,
  if (s.calismaSekli != null && !_konumdaYaziyor(i.konum, s.calismaSekli!)) s.calismaSekli!.ad,
].join(' · ');

/// Konum zaten "Remote", "Hybrid (Belçika)" gibi çalışma şeklini söylüyorsa tekrar yazılmaz.
bool _konumdaYaziyor(String konum, CalismaSekli s) {
  final k = konum.toLowerCase();
  return switch (s) {
    CalismaSekli.uzaktan => k.contains('remote') || k.contains('uzaktan'),
    CalismaSekli.hibrit => k.contains('hybrid') || k.contains('hibrit'),
    CalismaSekli.yerinde => k.contains('onsite') || k.contains('on-site') || k.contains('yerinde'),
  };
}

/// İlanın tarihi: yayın tarihi biliniyorsa o, yoksa programın bulduğu gün.
String tarihMetni(Ilan i, DateTime simdi) {
  final t = (i.yayinTarihi ?? i.bulunmaTarihi).toLocal();
  final gun = DateTime(simdi.year, simdi.month, simdi.day).difference(DateTime(t.year, t.month, t.day)).inDays;
  final ne = i.yayinTarihi != null ? 'yayınlandı' : 'bulundu';
  if (gun <= 0) return 'Bugün $ne';
  if (gun == 1) return 'Dün $ne';
  if (gun < 30) return '$gun gün önce $ne';
  return '${DateFormat('d MMMM y', 'tr').format(t)} $ne';
}

/// Puanın rengi: yüksek vurgu, orta ikinci renk, düşük soluk.
Color puanRengi(int puan) => puan >= 70 ? Renk.vurgu : (puan >= 45 ? Renk.ikinci : Renk.soluk);

class PuanRozeti extends StatelessWidget {
  const PuanRozeti({super.key, required this.puan, this.buyuk = false});
  final int puan;
  final bool buyuk;

  @override
  Widget build(BuildContext context) {
    final renk = puanRengi(puan);
    final boyut = buyuk ? 58.0 : 50.0;
    return Semantics(
      label: 'Eşleşme puanı $puan',
      excludeSemantics: true,
      child: Container(
        width: boyut,
        height: boyut,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: renk.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: renk.withValues(alpha: 0.45)),
        ),
        padding: const EdgeInsets.all(5),
        // Büyük yazı boyutunda da kutuya sığsın.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$puan',
                style: Yazi.sayi.copyWith(color: renk, fontSize: buyuk ? 22 : 19, height: 1),
              ),
              const SizedBox(height: 3),
              Text('PUAN', style: Yazi.ustEtiket.copyWith(color: renk, fontSize: 9, letterSpacing: 1.2, height: 1)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Listedeki ilan kartı. Dokununca ayrıntı açılır.
class IlanKarti extends StatelessWidget {
  const IlanKarti({
    super.key,
    required this.p,
    required this.simdi,
    required this.yeni,
    required this.ac,
    required this.kaynagindaAc,
    required this.gizle,
    this.firmaEpostasi,
    this.basvuru,
  });

  final PuanliIlan p;
  final DateTime simdi;

  /// Son bakıştan sonra bulundu.
  final bool yeni;
  final VoidCallback ac;
  final VoidCallback? kaynagindaAc;
  final VoidCallback gizle;

  /// İlan metninde adres yoksa firmanın sitesinde bulunan adres.
  final FirmaEpostasi? firmaEpostasi;

  /// Bu ilana yapılan başvuru.
  final Basvuru? basvuru;

  @override
  Widget build(BuildContext context) {
    final i = p.ilan, s = p.sonuc;
    final alt = ilanAltSatiri(i, s);
    return Dokunulabilir(
      onTap: ac,
      basincaKucul: false,
      builder: (context, uzerinde, _) => AnimatedContainer(
        duration: Hareket.hizli,
        padding: const EdgeInsets.fromLTRB(18, 16, 14, 14),
        decoration: BoxDecoration(
          color: uzerinde ? Renk.yuzey2 : Renk.yuzey,
          borderRadius: BorderRadius.circular(Olcu.kartKosesi),
          border: Border.all(color: uzerinde ? Renk.vurgu.withValues(alpha: 0.5) : Renk.cizgi),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PuanRozeti(puan: s.puan),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(i.baslik, style: Yazi.govdeKalin.copyWith(fontSize: 16), maxLines: 2, overflow: TextOverflow.ellipsis),
                      ),
                      if (yeni) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(color: Renk.ikinci.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(6)),
                          child: Text(
                            'Yeni',
                            style: Yazi.yardimci.copyWith(color: Renk.ikinci, fontWeight: FontWeight.w700, fontSize: 11),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (alt.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      alt,
                      style: Yazi.govde.copyWith(color: Renk.soluk),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(s.neden, style: Yazi.yardimci, maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (basvuru != null) _Bilgi(simge: LucideIcons.circleCheck, metin: 'Başvuruldu · ${BasvuruDurumu.adindan(basvuru!.durum).ad}', vurgulu: true),
                            _Bilgi(simge: LucideIcons.globe, metin: kaynakAdi(i.kaynak)),
                            _Bilgi(simge: LucideIcons.clock, metin: tarihMetni(i, simdi)),
                            if (i.epostalar.isNotEmpty)
                              _Bilgi(simge: LucideIcons.mail, metin: 'E-posta var', vurgulu: true)
                            else if (firmaEpostasi != null)
                              _Bilgi(
                                simge: LucideIcons.mail,
                                metin: firmaEpostasi!.tur == EpostaTuru.kariyer.name ? 'Firma e-postası' : 'Firmanın genel adresi',
                                vurgulu: firmaEpostasi!.tur == EpostaTuru.kariyer.name,
                              )
                            else
                              _Bilgi(simge: LucideIcons.link, metin: 'Linkten başvur'),
                            if (i.maas.isNotEmpty) _Bilgi(simge: LucideIcons.wallet, metin: i.maas),
                            for (final e in s.eslesenler.take(4)) EtiketCipi(metin: e, vurgulu: true),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      SimgeDugmesi(
                        simge: i.gizli ? LucideIcons.eye : LucideIcons.eyeOff,
                        ipucu: i.gizli ? 'Geri getir' : 'Gizle (uygun değil)',
                        onPressed: gizle,
                      ),
                      if (kaynagindaAc != null) ...[
                        const SizedBox(width: 4),
                        SimgeDugmesi(simge: LucideIcons.externalLink, ipucu: 'Kaynağında aç', onPressed: kaynagindaAc),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bilgi extends StatelessWidget {
  const _Bilgi({required this.simge, required this.metin, this.vurgulu = false});
  final IconData simge;
  final String metin;
  final bool vurgulu;

  @override
  Widget build(BuildContext context) {
    final renk = vurgulu ? Renk.ikinci : Renk.soluk;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(simge, size: 13, color: renk),
          const SizedBox(width: 5),
          Text(
            metin,
            style: Yazi.yardimci.copyWith(color: renk, fontWeight: vurgulu ? FontWeight.w600 : null),
          ),
        ],
      ),
    );
  }
}
