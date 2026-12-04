import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/saat.dart';
import '../../../core/tema/olculer.dart';
import '../../../core/tema/renkler.dart';
import '../../../core/tema/yazi.dart';
import '../../../core/veritabani/veritabani.dart';
import '../../../shared/dugmeler.dart';
import '../../../shared/hareket.dart';
import '../../../shared/sayfa.dart';
import '../basvurular/basvuru_veri.dart';
import '../basvurular/basvurular_ekrani.dart';
import '../basvurular/gonderim_ayarlari.dart';
import '../basvurular/gelen_kutusu.dart';
import '../basvurular/gelen_kutusu_bilesenleri.dart';
import '../basvurular/gonderim_cubugu.dart';
import '../ilanlar/ilan_bilesenleri.dart';
import '../ilanlar/ilan_diyaloglari.dart';
import '../ilanlar/ilan_listesi.dart';
import '../profil/profil_veri.dart';
import '../taslaklar/taslak_diyaloglari.dart';
import '../taslaklar/taslak_veri.dart';
import '../veri/kariyer_tablolari.dart';

/// Özet sekmesi (bölüm 4.2 · 5): bugün bulunan ilanlar, onay bekleyen taslaklar, bu haftaki
/// başvurular, cevaplar, bugünkü gönderim ve zamanı gelen hatırlatmalar.
class OzetEkrani extends ConsumerWidget {
  const OzetEkrani({super.key, required this.ustBolum});
  final Widget ustBolum;

  static const _enIyi = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final simdi = ref.watch(saatProvider)();
    final gunBasi = BasvuruKurallari.gunBasi(simdi);
    final haftaBasi = gunBasi.subtract(Duration(days: simdi.weekday - 1));
    final ilanlar = ref.watch(puanliIlanlarProvider).value ?? const <PuanliIlan>[];
    final taslaklar = ref.watch(taslaklarProvider).value ?? const <Taslak>[];
    final basvurular = ref.watch(basvurularProvider).value ?? const <Basvuru>[];
    final ayar = ref.watch(gonderimAyarlariProvider).value ?? const GonderimAyarlari();
    final basvurulan = ref.watch(basvurulanIlanlarProvider);
    final profil = ref.watch(profilProvider).value;
    final profilEksik = profil == null || profil.adSoyad.trim().isEmpty || (profil.cvTr.trim().isEmpty && profil.cvEn.trim().isEmpty);

    final bugunkuler = ilanlar.where((p) => !p.ilan.gizli && !p.ilan.bulunmaTarihi.isBefore(gunBasi)).toList()
      ..sort((a, b) => b.sonuc.puan.compareTo(a.sonuc.puan));
    final buHafta = basvurular.where((b) => !b.tarih.isBefore(haftaBasi)).length;
    final cevaplar = basvurular.where((b) => BasvuruDurumu.adindan(b.durum) != BasvuruDurumu.gonderildi).toList();
    int say(BasvuruDurumu d) => cevaplar.where((b) => b.durum == d.name).length;
    final bugunGiden = BasvuruKurallari.bugunGonderilen(basvurular, simdi);
    final zamani = basvurular.where((b) => BasvuruKurallari.hatirlatmaZamani(b, simdi)).toList();
    final yeniCevaplar = ref.watch(yeniCevaplarProvider);
    final enIyiler = bugunkuler.where((p) => !basvurulan.containsKey(p.ilan.id)).take(_enIyi).toList();

    void git(String sekme) => context.go('/modul/kariyer?sekme=$sekme');

    return SayfaIskeleti(
      baslik: 'Kariyer Masası',
      ustBolum: ustBolum,
      icerik: [
        const GonderimCubugu(),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _Sayac(simge: LucideIcons.listChecks, ad: 'Bugün bulunan ilan', deger: '${bugunkuler.length}', ac: () => git('ilanlar')),
            _Sayac(simge: LucideIcons.fileText, ad: 'Onay bekleyen taslak', deger: '${taslaklar.length}', ac: () => git('taslaklar')),
            _Sayac(simge: LucideIcons.send, ad: 'Bu hafta başvuru', deger: '$buHafta', ac: () => git('basvurular')),
            _Sayac(
              simge: LucideIcons.messageCircle,
              ad: 'Cevap gelen',
              deger: '${cevaplar.length}',
              alt: cevaplar.isEmpty ? null : 'görüşme ${say(BasvuruDurumu.gorusme)} · teklif ${say(BasvuruDurumu.teklif)}',
              ac: () => git('basvurular'),
            ),
            _Sayac(
              simge: LucideIcons.gauge,
              ad: 'Bugün gönderilen',
              deger: '$bugunGiden/${ayar.gunlukSinir}',
              vurgulu: bugunGiden >= ayar.gunlukSinir,
              ac: () => git('basvurular'),
            ),
          ],
        ),
        if (ref.watch(profilProvider).hasValue && profilEksik)
          _Uyari(
            metin: 'Profilin eksik: adın ve en az bir CV dosyan olmadan taslak yazılamaz, mail gönderilemez.',
            dugme: Dugme(metin: 'Profili düzenle', tur: DugmeTuru.ikincil, onPressed: () => git('profil')),
          ),
        if (!ayar.hazir)
          _Uyari(
            metin: 'Gönderim ayarlanmadı: mailleri programdan göndermek için Gmail adresini ve uygulama şifresini gir.',
            dugme: Dugme(metin: 'Ayarlar\'a git', tur: DugmeTuru.ikincil, onPressed: () => git('ayarlar')),
          ),
        if (yeniCevaplar.isNotEmpty)
          BolumKarti(
            baslik: 'Yeni cevaplar',
            aciklama: 'Gelen kutusunda başvurularına gelen cevaplar. Başvuruyu açınca "yeni" olmaktan çıkar.',
            child: Column(
              children: [
                for (final c in yeniCevaplar)
                  Builder(
                    builder: (context) {
                      final b = basvurular.where((b) => b.id == c.basvuruId).firstOrNull;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (b != null)
                            Text(
                              [b.pozisyon, b.firmaAdi].where((s) => s.isNotEmpty).join(' · '),
                              style: Yazi.yardimci.copyWith(fontWeight: FontWeight.w600),
                            ),
                          CevapSatiri(c: c, ac: () => basvuruAyrintisi(context, c.basvuruId)),
                        ],
                      );
                    },
                  ),
              ],
            ),
          ),
        if (zamani.isNotEmpty)
          BolumKarti(
            baslik: 'Hatırlatma zamanı gelenler',
            aciklama: 'Bir haftadır cevap gelmeyen başvurular. Kısa bir hatırlatma maili yazılır; sen onaylamadan gitmez.',
            child: Column(
              children: [
                for (final b in zamani)
                  _Satir(
                    baslik: b.pozisyon.isNotEmpty ? b.pozisyon : b.konu,
                    alt: '${b.firmaAdi.isEmpty ? b.alici : b.firmaAdi} · ${DateFormat('d MMM', 'tr').format(b.tarih)} gönderildi',
                    ac: () => basvuruAyrintisi(context, b.id),
                    sag: Dugme(
                      metin: 'Hatırlatma taslağı',
                      simge: LucideIcons.bellRing,
                      tur: DugmeTuru.ikincil,
                      onPressed: () => hatirlatmaHazirla(context, ref, b.id),
                    ),
                  ),
              ],
            ),
          ),
        BolumKarti(
          baslik: 'Bugünün en uygun ilanları',
          aciklama: bugunkuler.isEmpty ? null : 'Bugün bulunan ${bugunkuler.length} ilandan puanı en yüksek olanlar (başvurulanlar hariç).',
          sag: Dugme(metin: 'Tüm ilanlar', tur: DugmeTuru.sade, onPressed: () => git('ilanlar')),
          child: enIyiler.isEmpty
              ? Text(
                  bugunkuler.isEmpty ? 'Bugün yeni ilan bulunmadı.' : 'Bugünkü ilanların hepsine başvurdun.',
                  style: Yazi.govde.copyWith(color: Renk.soluk),
                )
              : Column(
                  children: [
                    for (final p in enIyiler)
                      _Satir(
                        onde: PuanRozeti(puan: p.sonuc.puan),
                        baslik: p.ilan.baslik,
                        alt: ilanAltSatiri(p.ilan, p.sonuc),
                        ac: () => ilanAyrintisi(context, ref, p),
                      ),
                  ],
                ),
        ),
        if (taslaklar.isNotEmpty)
          BolumKarti(
            baslik: 'Onay bekleyen taslaklar',
            sag: Dugme(metin: 'Tüm taslaklar', tur: DugmeTuru.sade, onPressed: () => git('taslaklar')),
            child: Column(
              children: [
                for (final t in taslaklar.take(_enIyi))
                  _Satir(
                    baslik: t.konu,
                    alt: [if (t.firmaAdi.isNotEmpty) t.firmaAdi, t.alici.isEmpty ? 'linkten başvuru' : t.alici].join(' · '),
                    ac: () => taslakAyrintisi(context, t.id),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Sayac extends StatelessWidget {
  const _Sayac({required this.simge, required this.ad, required this.deger, required this.ac, this.alt, this.vurgulu = false});
  final IconData simge;
  final String ad;
  final String deger;
  final String? alt;
  final VoidCallback ac;
  final bool vurgulu;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$ad: $deger',
    excludeSemantics: true,
    child: Dokunulabilir(
      onTap: ac,
      basincaKucul: false,
      builder: (context, uzerinde, _) => AnimatedContainer(
        duration: Hareket.hizli,
        width: 196,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          color: uzerinde ? Renk.yuzey2 : Renk.yuzey,
          borderRadius: BorderRadius.circular(Olcu.kartKosesi),
          border: Border.all(color: uzerinde ? Renk.vurgu.withValues(alpha: 0.5) : Renk.cizgi),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(simge, size: 15, color: Renk.vurgu),
                const SizedBox(width: 8),
                Expanded(child: Text(ad, style: Yazi.yardimci, maxLines: 1, overflow: TextOverflow.ellipsis)),
              ],
            ),
            const SizedBox(height: 8),
            Text(deger, style: Yazi.kartBasligi.copyWith(fontSize: 26, color: vurgulu ? Renk.uyari : Renk.yazi)),
            if (alt != null) Text(alt!, style: Yazi.yardimci.copyWith(fontSize: 12)),
          ],
        ),
      ),
    ),
  );
}

class _Satir extends StatelessWidget {
  const _Satir({required this.baslik, required this.alt, required this.ac, this.onde, this.sag});
  final String baslik;
  final String alt;
  final VoidCallback ac;
  final Widget? onde;
  final Widget? sag;

  @override
  Widget build(BuildContext context) => Dokunulabilir(
    onTap: ac,
    basincaKucul: false,
    builder: (context, uzerinde, _) => AnimatedContainer(
      duration: Hareket.hizli,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(color: uzerinde ? Renk.yuzey2 : Colors.transparent, borderRadius: BorderRadius.circular(8)),
      child: Row(
        children: [
          if (onde != null) ...[onde!, const SizedBox(width: 14)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(baslik, style: Yazi.govdeKalin, maxLines: 1, overflow: TextOverflow.ellipsis),
                if (alt.isNotEmpty) Text(alt, style: Yazi.yardimci, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          if (sag != null) ...[const SizedBox(width: 12), sag!],
        ],
      ),
    ),
  );
}

class _Uyari extends StatelessWidget {
  const _Uyari({required this.metin, required this.dugme});
  final String metin;
  final Widget dugme;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
    decoration: BoxDecoration(
      color: Renk.uyari.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(Olcu.kartKosesi),
      border: Border.all(color: Renk.uyari.withValues(alpha: 0.35)),
    ),
    child: Row(
      children: [
        const Icon(LucideIcons.info, size: 16, color: Renk.uyari),
        const SizedBox(width: 10),
        Expanded(child: Text(metin, style: Yazi.govde)),
        const SizedBox(width: 12),
        dugme,
      ],
    ),
  );
}
