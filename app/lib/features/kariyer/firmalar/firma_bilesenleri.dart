import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/tema/olculer.dart';
import '../../../core/tema/renkler.dart';
import '../../../core/tema/yazi.dart';
import '../../../core/veritabani/veritabani.dart';
import '../../../shared/dugmeler.dart';
import '../../../shared/etiket_girisi.dart';
import '../../../shared/hareket.dart';
import '../ilanlar/ilan_bilesenleri.dart';
import '../ilanlar/kaynaklar/kaynaklar.dart';
import '../veri/kariyer_tablolari.dart';
import 'firma_listesi.dart';
import 'firma_rehberleri.dart';

/// "ODTÜ Teknokent", "İlan", "Elle eklendi"
String firmaKaynakAdi(String k) {
  if (k == 'ilan') return 'İlan';
  if (k == elleKaynak) return 'Elle eklendi';
  for (final r in tumRehberler) {
    if (r.kimlik == k) return r.ad;
  }
  return k;
}

/// "Ankara · Yazılım · ODTÜ Teknokent"
String firmaAltSatiri(Firma f) =>
    [if (f.sehir.isNotEmpty) f.sehir, if (f.sektor.isNotEmpty) f.sektor, ...f.kaynaklar.map(firmaKaynakAdi)].join(' · ');

/// Başvuru için en uygun adres: önce kariyer adresi, yoksa genel adres.
FirmaEpostasi? enIyiEposta(Firma f) => f.epostalar.isEmpty ? null : f.epostalar.first;

class FirmaKarti extends StatelessWidget {
  const FirmaKarti({super.key, required this.p, required this.ac, required this.durumDegistir, required this.siteyiAc, this.basvuru});

  final PuanliFirma p;
  final VoidCallback ac;
  final ValueChanged<FirmaDurumu> durumDegistir;
  final VoidCallback? siteyiAc;

  /// Bu firmaya yapılan son başvuru.
  final Basvuru? basvuru;

  @override
  Widget build(BuildContext context) {
    final f = p.firma, s = p.sonuc;
    final eposta = enIyiEposta(f);
    final ilgili = p.durum == FirmaDurumu.ilgileniyorum;
    return Dokunulabilir(
      onTap: ac,
      basincaKucul: false,
      builder: (context, uzerinde, _) => AnimatedContainer(
        duration: Hareket.hizli,
        padding: const EdgeInsets.fromLTRB(18, 16, 14, 14),
        decoration: BoxDecoration(
          color: uzerinde ? Renk.yuzey2 : Renk.yuzey,
          borderRadius: BorderRadius.circular(Olcu.kartKosesi),
          border: Border.all(
            color: ilgili ? Renk.ikinci.withValues(alpha: 0.6) : (uzerinde ? Renk.vurgu.withValues(alpha: 0.5) : Renk.cizgi),
          ),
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
                        child: Text(f.ad, style: Yazi.govdeKalin.copyWith(fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      if (ilgili) ...[const SizedBox(width: 8), Icon(LucideIcons.star, size: 15, color: Renk.ikinci)],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    firmaAltSatiri(f),
                    style: Yazi.govde.copyWith(color: Renk.soluk),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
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
                            if (eposta != null)
                              _Bilgi(simge: LucideIcons.mail, metin: eposta.adres, vurgulu: eposta.tur == EpostaTuru.kariyer.name),
                            if (p.ilanlar.isNotEmpty)
                              _Bilgi(simge: LucideIcons.listChecks, metin: '${p.ilanlar.length} ilan', vurgulu: true),
                            if (f.webSitesi.isNotEmpty) _Bilgi(simge: LucideIcons.globe, metin: f.alanAdi),
                            for (final e in s.eslesenler.take(4)) EtiketCipi(metin: e, vurgulu: true),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      SimgeDugmesi(
                        simge: LucideIcons.star,
                        ipucu: ilgili ? 'İlgilenmiyorum' : 'İlgileniyorum',
                        onPressed: () => durumDegistir(ilgili ? FirmaDurumu.yeni : FirmaDurumu.ilgileniyorum),
                      ),
                      const SizedBox(width: 4),
                      SimgeDugmesi(
                        simge: p.durum == FirmaDurumu.gecildi ? LucideIcons.undo2 : LucideIcons.x,
                        ipucu: p.durum == FirmaDurumu.gecildi ? 'Geri getir' : 'Geç',
                        onPressed: () => durumDegistir(p.durum == FirmaDurumu.gecildi ? FirmaDurumu.yeni : FirmaDurumu.gecildi),
                      ),
                      if (siteyiAc != null) ...[
                        const SizedBox(width: 4),
                        SimgeDugmesi(simge: LucideIcons.externalLink, ipucu: 'Sitesini aç', onPressed: siteyiAc),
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
