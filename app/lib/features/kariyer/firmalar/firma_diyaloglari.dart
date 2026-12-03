import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/tema/renkler.dart';
import '../../../core/tema/yazi.dart';
import '../../../core/veritabani/veritabani.dart';
import '../../../shared/alan.dart';
import '../../../shared/diyaloglar.dart';
import '../../../shared/dugmeler.dart';
import '../../../shared/etiket_girisi.dart';
import '../../../shared/masaustu.dart';
import '../../../shared/sayfa.dart';
import '../basvurular/basvuru_veri.dart';
import '../ilanlar/ilan_bilesenleri.dart';
import '../ilanlar/kaynaklar/kaynaklar.dart';
import '../taslaklar/taslak_diyaloglari.dart';
import '../taslaklar/taslak_veri.dart';
import '../taslaklar/taslak_yazimi.dart';
import '../veri/kariyer_tablolari.dart';
import 'firma_bilesenleri.dart';
import 'firma_listesi.dart';
import 'firma_tarama.dart';
import 'firma_veri.dart';

/// Firmanın ayrıntısı: puanın nedeni, e-postalar ve nereden bulundukları, teknolojiler, ilanlar.
Future<void> firmaAyrintisi(BuildContext context, int id) => showDialog<void>(
  context: context,
  builder: (_) => _FirmaAyrintisi(id: id),
);

class _FirmaAyrintisi extends ConsumerStatefulWidget {
  const _FirmaAyrintisi({required this.id});
  final int id;

  @override
  ConsumerState<_FirmaAyrintisi> createState() => _FirmaAyrintisiState();
}

class _FirmaAyrintisiState extends ConsumerState<_FirmaAyrintisi> {
  bool _inceleniyor = false;
  String? _sonuc;

  Future<void> _incele() async {
    setState(() {
      _inceleniyor = true;
      _sonuc = null;
    });
    final m = await ref.read(firmaTaramaProvider.notifier).tekFirmayiIncele(widget.id);
    if (mounted) {
      setState(() {
        _inceleniyor = false;
        _sonuc = m;
      });
    }
  }

  Future<void> _siteyiDuzenle(String eski) async {
    final c = TextEditingController(text: eski);
    final yeni = await showDialog<String>(
      context: context,
      builder: (context) => Diyalog(
        baslik: 'Web sitesi',
        genislik: 460,
        icerik: MetinAlani(etiket: 'Adres', controller: c, ipucu: 'firma.com.tr', otomatikOdak: true),
        islemler: [
          Dugme(metin: 'Vazgeç', tur: DugmeTuru.sade, onPressed: () => Navigator.pop(context)),
          Dugme(metin: 'Kaydet', onPressed: () => Navigator.pop(context, c.text)),
        ],
      ),
    );
    c.dispose();
    if (yeni == null || !mounted) return;
    await ref.read(firmaDeposuProvider).siteYaz(widget.id, yeni);
    if (yeni.trim().isNotEmpty) await _incele();
  }

  @override
  Widget build(BuildContext context) {
    final liste = ref.watch(puanliFirmalarProvider).value ?? const <PuanliFirma>[];
    final p = liste.where((x) => x.firma.id == widget.id).firstOrNull;
    if (p == null) return const SizedBox.shrink();
    final f = p.firma, s = p.sonuc;
    final depo = ref.read(firmaDeposuProvider);
    final masaustu = ref.read(masaustuProvider);
    final basvuru = ref.watch(basvurulanFirmalarProvider)[f.id];

    Widget baslik(String m) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(trBuyukHarf(m), style: Yazi.ustEtiket),
    );

    return Diyalog(
      baslik: f.ad,
      genislik: 760,
      icerik: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(firmaAltSatiri(f), style: Yazi.govde.copyWith(color: Renk.soluk)),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PuanRozeti(puan: s.puan, buyuk: true),
              const SizedBox(width: 14),
              Expanded(child: Text(s.neden, style: Yazi.govde)),
            ],
          ),
          baslik('Web sitesi'),
          Row(
            children: [
              Expanded(
                child: f.webSitesi.isEmpty
                    ? Text('Bilinmiyor. Biliyorsan ekle; program sitesini inceler.', style: Yazi.yardimci)
                    : SelectableText(f.webSitesi, style: Yazi.govdeKalin),
              ),
              Dugme(
                metin: f.webSitesi.isEmpty ? 'Ekle' : 'Değiştir',
                simge: LucideIcons.pencil,
                tur: DugmeTuru.sade,
                onPressed: () => _siteyiDuzenle(f.webSitesi),
              ),
            ],
          ),
          if (f.incelemeTarihi != null)
            Text(
              f.incelemeHatasi.isNotEmpty
                  ? 'Son inceleme ${DateFormat('d MMMM', 'tr').format(f.incelemeTarihi!.toLocal())}: ${f.incelemeHatasi}'
                  : 'Sitesi ${DateFormat('d MMMM', 'tr').format(f.incelemeTarihi!.toLocal())} tarihinde incelendi.',
              style: Yazi.yardimci.copyWith(color: f.incelemeHatasi.isNotEmpty ? Renk.uyari : Renk.soluk),
            ),
          if (_sonuc != null) Text(_sonuc!, style: Yazi.yardimci.copyWith(color: Renk.ikinci)),
          baslik('E-posta'),
          if (f.epostalar.isEmpty)
            Text(
              f.incelemeTarihi == null
                  ? 'Site henüz incelenmedi.'
                  : 'Sitesinde başvuru için uygun adres (ik@, kariyer@, info@ gibi) bulunamadı. Tahmin edilen adres kullanılmaz.',
              style: Yazi.yardimci,
            )
          else
            for (final e in f.epostalar)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Icon(LucideIcons.mail, size: 15, color: e.tur == EpostaTuru.kariyer.name ? Renk.ikinci : Renk.soluk),
                    const SizedBox(width: 8),
                    SelectableText(e.adres, style: Yazi.govdeKalin),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        e.tur == EpostaTuru.kariyer.name ? EpostaTuru.kariyer.ad : EpostaTuru.genel.ad,
                        style: Yazi.yardimci,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Dugme(metin: 'Bulunduğu sayfa', tur: DugmeTuru.sade, onPressed: () => masaustu.ac(e.sayfa)),
                    SimgeDugmesi(
                      simge: LucideIcons.copy,
                      ipucu: 'Kopyala',
                      boyut: 28,
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: e.adres));
                        bildir(context, 'Adres kopyalandı.');
                      },
                    ),
                  ],
                ),
              ),
          if (f.kariyerSayfasi.isNotEmpty) ...[
            baslik('Kariyer sayfası'),
            Row(
              children: [
                Expanded(
                  child: Text(f.kariyerSayfasi, style: Yazi.govde, overflow: TextOverflow.ellipsis),
                ),
                Dugme(metin: 'Aç', simge: LucideIcons.externalLink, tur: DugmeTuru.sade, onPressed: () => masaustu.ac(f.kariyerSayfasi)),
              ],
            ),
          ],
          if (f.teknolojiler.isNotEmpty) ...[
            baslik('Sitesinde geçen teknolojiler'),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [for (final t in f.teknolojiler) EtiketCipi(metin: t, vurgulu: s.eslesenler.contains(t))],
            ),
          ],
          if (p.ilanlar.isNotEmpty) ...[
            baslik('Açık ilanları'),
            for (final i in p.ilanlar)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Expanded(child: Text('${i.baslik} · ${kaynakAdi(i.kaynak)}', style: Yazi.govde)),
                    if (i.baglanti.isNotEmpty) Dugme(metin: 'Aç', tur: DugmeTuru.sade, onPressed: () => masaustu.ac(i.baglanti)),
                  ],
                ),
              ),
          ],
          if (f.aciklama.isNotEmpty) ...[baslik('Tanıtım'), SelectableText(f.aciklama, style: Yazi.govde.copyWith(height: 1.5))],
          if (basvuru != null) ...[
            const SizedBox(height: 18),
            Text(
              'Bu firmaya ${DateFormat('d MMMM y', 'tr').format(basvuru.tarih)} tarihinde başvurdun '
              '(${TaslakTuru.adindan(basvuru.tur).ad.toLowerCase()} · ${BasvuruDurumu.adindan(basvuru.durum).ad}).',
              style: Yazi.govde.copyWith(color: Renk.ikinci),
            ),
          ],
        ],
      ),
      solIslem: Row(
        children: [
          Dugme(
            metin: p.durum == FirmaDurumu.gecildi ? 'Geri getir' : 'Geç',
            simge: p.durum == FirmaDurumu.gecildi ? LucideIcons.undo2 : LucideIcons.x,
            tur: DugmeTuru.sade,
            onPressed: () async {
              await depo.durumYaz(f.id, p.durum == FirmaDurumu.gecildi ? FirmaDurumu.yeni : FirmaDurumu.gecildi);
              if (context.mounted) Navigator.pop(context);
            },
          ),
          if (f.kaynaklar.length == 1 && f.kaynaklar.single == elleKaynak)
            Dugme(
              metin: 'Sil',
              simge: LucideIcons.trash2,
              tur: DugmeTuru.sade,
              onPressed: () async {
                final evet = await onayIste(
                  context,
                  baslik: 'Firma silinsin mi?',
                  metin: '"${f.ad}" listeden silinecek.',
                  onayMetni: 'Sil',
                  tehlikeli: true,
                );
                if (!evet) return;
                await depo.sil(f.id);
                if (context.mounted) Navigator.pop(context);
              },
            ),
        ],
      ),
      islemler: [
        Dugme(metin: 'Kapat', tur: DugmeTuru.sade, onPressed: () => Navigator.pop(context)),
        if (f.webSitesi.isNotEmpty || f.rehberAyrintisi.isNotEmpty)
          Dugme(
            metin: 'Siteyi incele',
            simge: LucideIcons.scanSearch,
            tur: DugmeTuru.ikincil,
            yukleniyor: _inceleniyor,
            onPressed: _incele,
          ),
        Dugme(
          metin: p.durum == FirmaDurumu.ilgileniyorum ? 'İlgileniyorum ✓' : 'İlgileniyorum',
          simge: LucideIcons.star,
          tur: p.durum == FirmaDurumu.ilgileniyorum ? DugmeTuru.ikincil : DugmeTuru.ana,
          onPressed: () => depo.durumYaz(f.id, p.durum == FirmaDurumu.ilgileniyorum ? FirmaDurumu.yeni : FirmaDurumu.ilgileniyorum),
        ),
        // Açık başvuru taslağı ilgilenilen firmaya hazırlanır (bölüm 4.5).
        if (p.durum == FirmaDurumu.ilgileniyorum)
          TaslakDugmesi(
            anahtar: 'firma:${f.id}',
            metin: 'Açık başvuru taslağı',
            taslak: (ref.watch(taslaklarProvider).value ?? const <Taslak>[])
                .where((t) => t.firmaId == f.id && t.tur == TaslakTuru.acikBasvuru.name)
                .firstOrNull,
            yaz: () => ref.read(taslakYaziciProvider.notifier).firmaIcin(f.id),
          ),
      ],
    );
  }
}

/// Elle firma ekleme: ad zorunlu; web sitesi verilirse hemen incelenir.
Future<void> firmaEkle(BuildContext context) => showDialog<void>(context: context, builder: (_) => const _FirmaEkle());

class _FirmaEkle extends ConsumerStatefulWidget {
  const _FirmaEkle();

  @override
  ConsumerState<_FirmaEkle> createState() => _FirmaEkleState();
}

class _FirmaEkleState extends ConsumerState<_FirmaEkle> {
  final _form = GlobalKey<FormState>();
  final _ad = TextEditingController();
  final _site = TextEditingController();
  final _sehir = TextEditingController();

  @override
  void dispose() {
    _ad.dispose();
    _site.dispose();
    _sehir.dispose();
    super.dispose();
  }

  Future<void> _ekle() async {
    if (!_form.currentState!.validate()) return;
    final r = await ref.read(firmaDeposuProvider).elleEkle(ad: _ad.text, webSitesi: _site.text, sehir: _sehir.text);
    if (!mounted) return;
    Navigator.pop(context);
    bildir(context, r.yeni ? 'Firma eklendi.' : 'Bu firma zaten listede.');
    if (r.yeni && _site.text.trim().isNotEmpty) {
      final m = await ref.read(firmaTaramaProvider.notifier).tekFirmayiIncele(r.id);
      if (mounted) bildir(context, m);
    }
  }

  @override
  Widget build(BuildContext context) => Diyalog(
    baslik: 'Firma ekle',
    genislik: 520,
    icerik: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MetinAlani(etiket: 'Firma adı', controller: _ad, dogrula: Dogrula.zorunlu, otomatikOdak: true),
          const SizedBox(height: 14),
          MetinAlani(
            etiket: 'Web sitesi',
            controller: _site,
            ipucu: 'firma.com.tr',
            dogrula: Dogrula.adres,
            yardim: 'Verirsen program sitesindeki kariyer e-postasını ve teknolojileri arar.',
          ),
          const SizedBox(height: 14),
          MetinAlani(etiket: 'Şehir', controller: _sehir, ipucu: 'İstanbul'),
        ],
      ),
    ),
    islemler: [
      Dugme(metin: 'Vazgeç', tur: DugmeTuru.sade, onPressed: () => Navigator.pop(context)),
      Dugme(metin: 'Ekle', simge: LucideIcons.plus, onPressed: _ekle),
    ],
  );
}
