import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/tema/olculer.dart';
import '../../../core/tema/renkler.dart';
import '../../../core/tema/yazi.dart';
import '../../../core/veritabani/veritabani.dart';
import '../../../shared/alan.dart';
import '../../../shared/diyaloglar.dart';
import '../../../shared/dugmeler.dart';
import '../../../shared/etiket_girisi.dart';
import '../../../shared/hareket.dart';
import '../veri/kariyer_tablolari.dart';
import 'profil_veri.dart';

/// Beceri ekleme ([beceri] boşsa) ya da düzenleme.
Future<void> beceriDiyalogu(BuildContext context, {Beceri? beceri}) =>
    showDialog(context: context, builder: (_) => _BeceriDiyalogu(beceri: beceri));

/// Proje ekleme ([proje] boşsa) ya da düzenleme.
Future<void> projeDiyalogu(BuildContext context, {Proje? proje}) =>
    showDialog(context: context, builder: (_) => _ProjeDiyalogu(proje: proje));

class _BeceriDiyalogu extends ConsumerStatefulWidget {
  const _BeceriDiyalogu({this.beceri});
  final Beceri? beceri;

  @override
  ConsumerState<_BeceriDiyalogu> createState() => _BeceriDiyaloguState();
}

class _BeceriDiyaloguState extends ConsumerState<_BeceriDiyalogu> {
  final _form = GlobalKey<FormState>();
  late final _ad = TextEditingController(text: widget.beceri?.ad);
  late int _seviye = widget.beceri?.seviye ?? BeceriSeviyesi.iyi.deger;
  late List<String> _es = [...?widget.beceri?.esAnlamlilar];
  String? _adHatasi;
  bool _kaydediliyor = false;

  @override
  void dispose() {
    _ad.dispose();
    super.dispose();
  }

  Future<void> _kaydet() async {
    setState(() => _adHatasi = null);
    if (!(_form.currentState?.validate() ?? false)) return;
    final depo = ref.read(profilDeposuProvider);
    setState(() => _kaydediliyor = true);
    try {
      if (await depo.beceriVarMi(_ad.text, haricId: widget.beceri?.id)) {
        setState(() => _adHatasi = 'Bu beceri zaten listede.');
        _form.currentState?.validate();
        return;
      }
      await depo.beceriKaydet(id: widget.beceri?.id, ad: _ad.text, seviye: _seviye, esAnlamlilar: _es);
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _kaydediliyor = false);
    }
  }

  Future<void> _sil() async {
    final b = widget.beceri!;
    final onay = await onayIste(context, baslik: '"${b.ad}" silinsin mi?', metin: 'Beceri profilden kaldırılır.', onayMetni: 'Sil', tehlikeli: true);
    if (!onay) return;
    await ref.read(profilDeposuProvider).beceriSil(b.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Diyalog(
      baslik: widget.beceri == null ? 'Beceri ekle' : 'Beceriyi düzenle',
      genislik: 500,
      icerik: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MetinAlani(
            etiket: 'Ad',
            controller: _ad,
            ipucu: 'ör. Flutter',
            otomatikOdak: widget.beceri == null,
            dogrula: (s) => Dogrula.zorunlu(s) ?? _adHatasi,
          ),
          const SizedBox(height: Olcu.ogeArasi),
          Text('Seviye', style: Yazi.yardimci.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          SeviyeSecici(secili: _seviye, degisti: (s) => setState(() => _seviye = s)),
          const SizedBox(height: Olcu.ogeArasi),
          EtiketGirisi(
            etiket: 'Başka yazılışlar',
            etiketler: _es,
            ipucu: 'ör. Nest.js, Enter\'a bas',
            degisti: (l) => setState(() => _es = l),
          ),
          const SizedBox(height: 6),
          Text('İlanlarda bu biçimlerde geçerse de eşleşir.', style: Yazi.yardimci),
        ],
      ),
      solIslem: widget.beceri == null
          ? null
          : Dugme(metin: 'Sil', simge: LucideIcons.trash2, tur: DugmeTuru.tehlikeli, onPressed: _kaydediliyor ? null : _sil),
      islemler: [
        Dugme(metin: 'Vazgeç', tur: DugmeTuru.sade, onPressed: () => Navigator.pop(context)),
        Dugme(metin: 'Kaydet', simge: LucideIcons.check, yukleniyor: _kaydediliyor, onPressed: _kaydet),
      ],
    ),
  );
}

/// Temel · İyi · Çok iyi seçimi.
class SeviyeSecici extends StatelessWidget {
  const SeviyeSecici({super.key, required this.secili, required this.degisti});

  final int secili;
  final ValueChanged<int> degisti;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: Renk.zemin,
      borderRadius: BorderRadius.circular(Olcu.dugmeKosesi + 2),
      border: Border.all(color: Renk.alanKenari),
    ),
    child: Row(
      children: [
        for (final s in BeceriSeviyesi.values)
          Expanded(
            child: Semantics(
              button: true,
              selected: s.deger == secili,
              label: s.ad,
              excludeSemantics: true,
              child: Dokunulabilir(
                onTap: () => degisti(s.deger),
                basincaKucul: false,
                builder: (context, uzerinde, _) {
                  final bu = s.deger == secili;
                  return AnimatedContainer(
                    duration: Hareket.hizli,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: bu ? Renk.vurgu : (uzerinde ? Renk.yuzey2 : Colors.transparent),
                      borderRadius: BorderRadius.circular(Olcu.dugmeKosesi - 2),
                    ),
                    child: Text(s.ad, style: Yazi.dugme.copyWith(color: bu ? Renk.vurguUstu : Renk.yazi)),
                  );
                },
              ),
            ),
          ),
      ],
    ),
  );
}

class _ProjeDiyalogu extends ConsumerStatefulWidget {
  const _ProjeDiyalogu({this.proje});
  final Proje? proje;

  @override
  ConsumerState<_ProjeDiyalogu> createState() => _ProjeDiyaloguState();
}

class _ProjeDiyaloguState extends ConsumerState<_ProjeDiyalogu> {
  final _form = GlobalKey<FormState>();
  late final _ad = TextEditingController(text: widget.proje?.ad);
  late final _baglanti = TextEditingController(text: widget.proje?.baglanti);
  late final _tr = TextEditingController(text: widget.proje?.anlatimTr);
  late final _en = TextEditingController(text: widget.proje?.anlatimEn);
  late List<String> _teknolojiler = [...?widget.proje?.teknolojiler];
  bool _kaydediliyor = false;

  @override
  void dispose() {
    for (final c in [_ad, _baglanti, _tr, _en]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _kaydet() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _kaydediliyor = true);
    try {
      await ref.read(profilDeposuProvider).projeKaydet(
        id: widget.proje?.id,
        ad: _ad.text,
        baglanti: Dogrula.adresiTamamla(_baglanti.text),
        teknolojiler: _teknolojiler,
        anlatimTr: _tr.text,
        anlatimEn: _en.text,
      );
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _kaydediliyor = false);
    }
  }

  Future<void> _sil() async {
    final p = widget.proje!;
    final onay = await onayIste(context, baslik: '"${p.ad}" silinsin mi?', metin: 'Proje profilden kaldırılır.', onayMetni: 'Sil', tehlikeli: true);
    if (!onay) return;
    await ref.read(profilDeposuProvider).projeSil(p.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Diyalog(
      baslik: widget.proje == null ? 'Proje ekle' : 'Projeyi düzenle',
      genislik: 640,
      icerik: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MetinAlani(etiket: 'Ad', controller: _ad, dogrula: Dogrula.zorunlu, otomatikOdak: widget.proje == null),
          const SizedBox(height: Olcu.ogeArasi),
          MetinAlani(etiket: 'Bağlantı (isteğe bağlı)', controller: _baglanti, ipucu: 'ör. paketbilgisi.com', dogrula: Dogrula.adres),
          const SizedBox(height: Olcu.ogeArasi),
          EtiketGirisi(
            etiket: 'Teknolojiler',
            etiketler: _teknolojiler,
            ipucu: 'ör. Flutter, Enter\'a bas',
            degisti: (l) => setState(() => _teknolojiler = l),
          ),
          const SizedBox(height: 6),
          Text('Mailde, ilandaki teknolojilerle en çok örtüşen projeler seçilir.', style: Yazi.yardimci),
          const SizedBox(height: Olcu.ogeArasi),
          MetinAlani(etiket: 'Türkçe anlatım', controller: _tr, satir: 3),
          const SizedBox(height: Olcu.ogeArasi),
          MetinAlani(etiket: 'İngilizce anlatım', controller: _en, satir: 3),
        ],
      ),
      solIslem: widget.proje == null
          ? null
          : Dugme(metin: 'Sil', simge: LucideIcons.trash2, tur: DugmeTuru.tehlikeli, onPressed: _kaydediliyor ? null : _sil),
      islemler: [
        Dugme(metin: 'Vazgeç', tur: DugmeTuru.sade, onPressed: () => Navigator.pop(context)),
        Dugme(metin: 'Kaydet', simge: LucideIcons.check, yukleniyor: _kaydediliyor, onPressed: _kaydet),
      ],
    ),
  );
}
