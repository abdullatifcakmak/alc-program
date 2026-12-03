import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:html/parser.dart' as html;
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/saat.dart';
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
import '../basvurular/basvurular_ekrani.dart';
import '../basvurular/gonderim.dart';
import '../firmalar/firma_veri.dart';
import '../taslaklar/taslak_diyaloglari.dart';
import '../taslaklar/taslak_veri.dart';
import '../taslaklar/taslak_yazimi.dart';
import '../veri/kariyer_tablolari.dart';
import 'ilan_listesi.dart';
import 'ilan_veri.dart';
import 'ilan_bilesenleri.dart';
import 'kaynaklar/ilan_sayfasi.dart';
import 'kaynaklar/kaynak_temeli.dart';
import 'kaynaklar/kaynaklar.dart';
import 'metin_araclari.dart';
import 'tarama.dart';

/// İlanın tamamı: puanın nedeni, eksik beceriler, e-postalar, metin ve işlemler.
Future<void> ilanAyrintisi(BuildContext context, WidgetRef ref, PuanliIlan p) => showDialog<void>(
  context: context,
  builder: (context) => _IlanAyrintisi(p: p),
);

class _IlanAyrintisi extends ConsumerWidget {
  const _IlanAyrintisi({required this.p});
  final PuanliIlan p;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final i = p.ilan, s = p.sonuc;
    final simdi = ref.watch(saatProvider)();
    final depo = ref.read(ilanDeposuProvider);
    final firma = i.epostalar.isEmpty ? ref.watch(firmaDiziniProvider).bul(i.firma) : null;
    final basvuru = ref.watch(basvurulanIlanlarProvider)[i.id];

    Widget baslik(String m) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(trBuyukHarf(m), style: Yazi.ustEtiket),
    );

    return Diyalog(
      baslik: i.baslik,
      genislik: 780,
      icerik: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(ilanAltSatiri(i, s), style: Yazi.govde.copyWith(color: Renk.soluk)),
          const SizedBox(height: 4),
          Text('${kaynakAdi(i.kaynak)} · ${tarihMetni(i, simdi)}', style: Yazi.yardimci),
          if (basvuru != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(LucideIcons.circleCheck, size: 16, color: Renk.ikinci),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Başvuruldu: ${DateFormat('d MMMM y', 'tr').format(basvuru.tarih)} · '
                    '${BasvuruYontemi.adindan(basvuru.yontem).ad.toLowerCase()} · ${BasvuruDurumu.adindan(basvuru.durum).ad}',
                    style: Yazi.govdeKalin.copyWith(color: Renk.ikinci),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PuanRozeti(puan: s.puan, buyuk: true),
              const SizedBox(width: 14),
              Expanded(child: Text(s.neden, style: Yazi.govde)),
            ],
          ),
          if (s.eslesenler.isNotEmpty) ...[
            baslik('Eşleşen beceriler'),
            Wrap(spacing: 6, runSpacing: 6, children: [for (final e in s.eslesenler) EtiketCipi(metin: e, vurgulu: true)]),
          ],
          if (s.eksikler.isNotEmpty) ...[
            baslik('İlanda geçen, profilde olmayan'),
            Wrap(spacing: 6, runSpacing: 6, children: [for (final e in s.eksikler) EtiketCipi(metin: e)]),
          ],
          if (i.maas.isNotEmpty) ...[baslik('Ücret'), Text(i.maas, style: Yazi.govde)],
          baslik('E-posta'),
          if (i.epostalar.isNotEmpty)
            for (final e in i.epostalar) _EpostaSatiri(adres: e, aciklama: 'İlan metninde')
          else if (firma != null && firma.epostalar.isNotEmpty) ...[
            for (final e in firma.epostalar)
              _EpostaSatiri(
                adres: e.adres,
                aciklama: e.tur == EpostaTuru.kariyer.name
                    ? 'Firmanın sitesinde · kariyer adresi'
                    : 'Firmanın sitesinde · genel adres (son çare)',
                kariyer: e.tur == EpostaTuru.kariyer.name,
                sayfa: e.sayfa,
              ),
            const SizedBox(height: 4),
            Text('İlan metninde adres yok; bu adres "${firma.ad}" firmasının sitesinden.', style: Yazi.yardimci),
          ] else
            Row(
              children: [
                Icon(LucideIcons.link, size: 15, color: Renk.soluk),
                const SizedBox(width: 8),
                Text('Linkten başvur', style: Yazi.govdeKalin),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'İlanda da firmanın sitesinde de e-posta adresi bulunmadı; başvuru kaynağındaki bağlantıdan yapılır.',
                    style: Yazi.yardimci,
                  ),
                ),
              ],
            ),
          if (i.etiketler.isNotEmpty) ...[
            baslik('Etiketler'),
            Wrap(spacing: 6, runSpacing: 6, children: [for (final e in i.etiketler) EtiketCipi(metin: e)]),
          ],
          baslik('İlan metni'),
          SelectableText(
            i.aciklama.isEmpty ? 'Kaynak ilan metnini vermedi; tamamı kaynağındaki sayfada.' : i.aciklama,
            style: Yazi.govde.copyWith(height: 1.55, color: i.aciklama.isEmpty ? Renk.soluk : Renk.yazi),
          ),
        ],
      ),
      solIslem: Row(
        children: [
          Dugme(
            metin: i.gizli ? 'Geri getir' : 'Gizle',
            simge: i.gizli ? LucideIcons.eye : LucideIcons.eyeOff,
            tur: DugmeTuru.sade,
            onPressed: () async {
              await depo.gizle(i.id, gizli: !i.gizli);
              if (context.mounted) Navigator.pop(context);
            },
          ),
          if (i.kaynak == elleKaynak)
            Dugme(
              metin: 'Sil',
              simge: LucideIcons.trash2,
              tur: DugmeTuru.sade,
              onPressed: () async {
                final evet = await onayIste(
                  context,
                  baslik: 'İlan silinsin mi?',
                  metin: '"${i.baslik}" listeden kalıcı olarak silinecek.',
                  onayMetni: 'Sil',
                  tehlikeli: true,
                );
                if (!evet) return;
                await depo.sil(i.id);
                if (context.mounted) Navigator.pop(context);
              },
            ),
        ],
      ),
      islemler: [
        Dugme(metin: 'Kapat', tur: DugmeTuru.sade, onPressed: () => Navigator.pop(context)),
        if (i.baglanti.isNotEmpty)
          Dugme(
            metin: 'Kaynağında aç',
            simge: LucideIcons.externalLink,
            tur: DugmeTuru.ikincil,
            onPressed: () => ref.read(masaustuProvider).ac(i.baglanti),
          ),
        if (basvuru != null)
          Dugme(metin: 'Başvuruyu aç', simge: LucideIcons.send, onPressed: () => basvuruAyrintisi(context, basvuru.id))
        else ...[
          Dugme(
            metin: 'Başvurdum',
            simge: LucideIcons.circleCheck,
            tur: DugmeTuru.sade,
            onPressed: () async {
              final evet = await onayIste(
                context,
                baslik: 'Başvurunu kaydedeyim mi?',
                metin: 'Bu ilana kaynağındaki bağlantıdan başvurduğunu Başvurularım\'a kaydeder. '
                    'İlanın taslağı varsa metni ön yazı olarak saklanır, taslak listeden kalkar.',
                onayMetni: 'Başvurdum',
              );
              if (!evet) return;
              final (_, mesaj) = await ref.read(gonderimKuyruguProvider.notifier).linktenBasvuruKaydet(ilan: i);
              if (context.mounted) bildir(context, mesaj);
            },
          ),
          TaslakDugmesi(
            anahtar: 'ilan:${i.id}',
            taslak: (ref.watch(taslaklarProvider).value ?? const <Taslak>[])
                .where((t) => t.ilanId == i.id && t.tur == TaslakTuru.ilan.name)
                .firstOrNull,
            yaz: () => ref.read(taslakYaziciProvider.notifier).ilanIcin(i.id),
          ),
        ],
      ],
    );
  }
}

/// "İlan ekle": Kariyer.net gibi taranamayan sitelerden ya da başka yerden ilan.
/// Bağlantı verilirse sayfadaki ilan bilgisiyle doldurulabilir; metin elle de yapıştırılabilir.
Future<void> ilanEkle(BuildContext context) => showDialog<void>(context: context, builder: (_) => const _IlanEkle());

class _IlanEkle extends ConsumerStatefulWidget {
  const _IlanEkle();

  @override
  ConsumerState<_IlanEkle> createState() => _IlanEkleState();
}

class _IlanEkleState extends ConsumerState<_IlanEkle> {
  final _form = GlobalKey<FormState>();
  final _baglanti = TextEditingController();
  final _baslik = TextEditingController();
  final _firma = TextEditingController();
  final _konum = TextEditingController();
  final _aciklama = TextEditingController();
  CalismaSekli? _sekil;
  String _maas = '';
  List<String> _etiketler = const [];
  DateTime? _yayin;
  bool _okunuyor = false;
  String? _bilgi;

  @override
  void dispose() {
    for (final c in [_baglanti, _baslik, _firma, _konum, _aciklama]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _doldur() async {
    final adres = Dogrula.adresiTamamla(_baglanti.text);
    if (Dogrula.adres(adres) != null || adres.isEmpty) {
      setState(() => _bilgi = 'Önce ilanın bağlantısını yaz.');
      return;
    }
    setState(() {
      _okunuyor = true;
      _bilgi = null;
    });
    String bilgi;
    try {
      final h = await baglantidanOku(ref.read(httpIstemciProvider), adres);
      if (!mounted) return;
      void yaz(TextEditingController c, String v) {
        if (v.trim().isNotEmpty) c.text = v.trim();
      }

      yaz(_baslik, h.baslik);
      yaz(_firma, h.firma);
      yaz(_konum, h.konum);
      yaz(_aciklama, h.aciklama);
      _sekil = CalismaSekli.values.where((s) => s.name == h.calismaSekli).firstOrNull ?? _sekil;
      _maas = h.maas;
      _etiketler = h.etiketler;
      _yayin = h.yayinTarihi;
      bilgi = h.aciklama.isEmpty
          ? 'Sayfada yalnızca başlık bulundu. İlan metnini sayfadan kopyalayıp aşağıya yapıştır.'
          : 'Sayfadaki ilan bilgisi dolduruldu; kontrol edip "Ekle"ye bas.';
    } on KaynakHatasi catch (e) {
      bilgi =
          '${e.mesaj}\nBazı siteler (Kariyer.net gibi) programların okumasına izin vermiyor: ilanı tarayıcıda aç, metni kopyalayıp aşağıya yapıştır.';
    }
    if (mounted) {
      setState(() {
        _okunuyor = false;
        _bilgi = bilgi;
      });
    }
  }

  Future<void> _ekle() async {
    if (!_form.currentState!.validate()) return;
    final baglanti = Dogrula.adresiTamamla(_baglanti.text);
    final sonuc = await ref
        .read(ilanDeposuProvider)
        .elleEkle(
          HamIlan(
            kaynakIlanId: baglanti,
            baslik: _baslik.text,
            firma: _firma.text,
            konum: _konum.text,
            calismaSekli: _sekil?.name ?? '',
            baglanti: baglanti,
            aciklama: _aciklama.text,
            maas: _maas,
            etiketler: _etiketler,
            yayinTarihi: _yayin,
          ),
        );
    if (!mounted) return;
    Navigator.pop(context);
    bildir(context, sonuc.yeni ? 'İlan eklendi.' : 'Bu bağlantıdaki ilan zaten listede.');
  }

  @override
  Widget build(BuildContext context) => Diyalog(
    baslik: 'İlan ekle',
    genislik: 680,
    icerik: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Taranmayan sitelerdeki (Kariyer.net, yenibiris, Indeed…) ya da başka yerden gördüğün ilanları buradan ekle. '
            'Bağlantıyı yazıp "Bağlantıdan doldur"a basarsan program sayfadaki bilgiyi okumayı dener.',
            style: Yazi.yardimci,
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: MetinAlani(
                  etiket: 'Bağlantı',
                  controller: _baglanti,
                  ipucu: 'https://…',
                  dogrula: Dogrula.adres,
                  otomatikOdak: true,
                ),
              ),
              const SizedBox(width: 10),
              Dugme(
                metin: 'Bağlantıdan doldur',
                simge: LucideIcons.download,
                tur: DugmeTuru.ikincil,
                yukleniyor: _okunuyor,
                onPressed: _doldur,
              ),
            ],
          ),
          if (_bilgi != null) ...[const SizedBox(height: 10), Text(_bilgi!, style: Yazi.yardimci.copyWith(color: Renk.ikinci))],
          const SizedBox(height: 16),
          MetinAlani(etiket: 'Pozisyon', controller: _baslik, dogrula: Dogrula.zorunlu, ipucu: 'Flutter Developer'),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: MetinAlani(etiket: 'Firma', controller: _firma),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: MetinAlani(etiket: 'Konum', controller: _konum, ipucu: 'İstanbul'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text('Çalışma şekli', style: Yazi.yardimci.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final s in CalismaSekli.values)
                SecimCipi(metin: s.ad, secili: _sekil == s, degisti: (v) => setState(() => _sekil = v ? s : null)),
            ],
          ),
          const SizedBox(height: 14),
          MetinAlani(
            etiket: 'İlan metni',
            controller: _aciklama,
            satir: 6,
            ipucu: 'İlanın metnini buraya yapıştır; puan ve e-posta adresi buradan çıkarılır.',
          ),
        ],
      ),
    ),
    islemler: [
      Dugme(metin: 'Vazgeç', tur: DugmeTuru.sade, onPressed: () => Navigator.pop(context)),
      Dugme(metin: 'Ekle', simge: LucideIcons.plus, onPressed: _ekle),
    ],
  );
}

/// Bağlantıdaki sayfadan ilan bilgisi: önce sayfadaki JobPosting bilgisi, yoksa sayfa başlığı.
/// LinkedIn ilan sayfaları misafir ayrıntı adresinden okunur.
Future<HamIlan> baglantidanOku(http.Client istemci, String adres) async {
  final li = RegExp(r'linkedin\.com/jobs/view/(?:[^/?#]*-)?(\d{6,})').firstMatch(adres);
  final okunacak = li != null ? Uri.parse('https://www.linkedin.com/jobs-guest/jobs/api/jobPosting/${li.group(1)}') : Uri.parse(adres);
  final govde = await sayfaGetir(istemci, okunacak);

  final ld = jsonLdIlani(govde, baglanti: adres);
  if (ld != null && ld.baslik.isNotEmpty) return ld;

  final belge = html.parse(govde);
  String meta(String ad) =>
      belge.querySelector('meta[property="$ad"]')?.attributes['content'] ??
      belge.querySelector('meta[name="$ad"]')?.attributes['content'] ??
      '';

  if (li != null) {
    String yazi(String secici) => MetinAraclari.htmlMetne(belge.querySelector(secici)?.innerHtml ?? '').replaceAll('\n', ' ');
    return HamIlan(
      kaynakIlanId: adres,
      baslik: yazi('.top-card-layout__title'),
      firma: yazi('.topcard__org-name-link'),
      konum: yazi('.topcard__flavor--bullet'),
      baglanti: adres,
      aciklama: MetinAraclari.htmlMetne(belge.querySelector('.show-more-less-html__markup')?.innerHtml ?? ''),
    );
  }

  final baslik = meta('og:title').isNotEmpty ? meta('og:title') : (belge.querySelector('title')?.text ?? '');
  return HamIlan(kaynakIlanId: adres, baslik: MetinAraclari.htmlMetne(baslik), baglanti: adres);
}

/// Bir e-posta adresi: nereden bulunduğu, kopyalama ve bulunduğu sayfayı açma.
class _EpostaSatiri extends ConsumerWidget {
  const _EpostaSatiri({required this.adres, required this.aciklama, this.kariyer = true, this.sayfa = ''});
  final String adres;
  final String aciklama;
  final bool kariyer;
  final String sayfa;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.only(bottom: 2),
    child: Row(
      children: [
        Icon(LucideIcons.mail, size: 15, color: kariyer ? Renk.ikinci : Renk.soluk),
        const SizedBox(width: 8),
        SelectableText(adres, style: Yazi.govdeKalin),
        const SizedBox(width: 4),
        SimgeDugmesi(
          simge: LucideIcons.copy,
          ipucu: 'Kopyala',
          boyut: 28,
          onPressed: () {
            Clipboard.setData(ClipboardData(text: adres));
            bildir(context, 'Adres kopyalandı.');
          },
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(aciklama, style: Yazi.yardimci, overflow: TextOverflow.ellipsis),
        ),
        if (sayfa.isNotEmpty) Dugme(metin: 'Bulunduğu sayfa', tur: DugmeTuru.sade, onPressed: () => ref.read(masaustuProvider).ac(sayfa)),
      ],
    ),
  );
}
