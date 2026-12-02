import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/saat.dart';
import '../../../core/tema/olculer.dart';
import '../../../core/tema/renkler.dart';
import '../../../core/tema/yazi.dart';
import '../../../shared/alan.dart';
import '../../../shared/dugmeler.dart';
import '../../../shared/hareket.dart';
import '../../../shared/masaustu.dart';
import '../../../shared/sayfa.dart';
import '../profil/profil_veri.dart';
import '../veri/kariyer_tablolari.dart';
import 'ilan_bilesenleri.dart';
import 'ilan_diyaloglari.dart';
import 'ilan_listesi.dart';
import 'ilan_veri.dart';
import 'kaynaklar/kaynaklar.dart';
import 'tarama.dart';

/// İlanlar sekmesi (bölüm 4.2): bütün kaynaklardan gelen ilanlar tek listede, puanı ve nedeniyle.
class IlanlarEkrani extends ConsumerStatefulWidget {
  const IlanlarEkrani({super.key, required this.ustBolum});
  final Widget ustBolum;

  @override
  ConsumerState<IlanlarEkrani> createState() => _IlanlarEkraniState();
}

class _IlanlarEkraniState extends ConsumerState<IlanlarEkrani> {
  /// Sekme açılmadan önceki son bakış: "Yeni" işareti bu oturum boyunca buna göre.
  DateTime? _oncekiBakis;
  bool _bakisOkundu = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final onceki = await ref.read(sonBakisProvider.future);
      if (!mounted) return;
      setState(() {
        _oncekiBakis = onceki;
        _bakisOkundu = true;
      });
      await ref.read(sonBakisProvider.notifier).simdiBakildi(ref.read(saatProvider)());
    });
  }

  Future<void> _yenile() async {
    final ozet = await ref.read(taramaProvider.notifier).tara();
    if (ozet != null && mounted) bildir(context, ozet.metin);
  }

  @override
  Widget build(BuildContext context) {
    final tarama = ref.watch(taramaProvider);
    final liste = ref.watch(suzulmusIlanlarProvider);
    final tumu = ref.watch(puanliIlanlarProvider).value ?? const [];
    final suzgec = ref.watch(ilanSuzgeciProvider);
    final simdi = ref.watch(saatProvider)();
    final ilanlar = liste.value ?? const <PuanliIlan>[];
    final masaustu = ref.read(masaustuProvider);
    final depo = ref.read(ilanDeposuProvider);

    final ust = <Widget>[
      const _TaramaSatiri(),
      if (tumu.isNotEmpty) const _SuzgecCubugu(),
      if (liste.isLoading)
        const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
      else if (liste.hasError)
        Text('İlanlar okunamadı: ${liste.error}', style: Yazi.govde.copyWith(color: Renk.uyari))
      else if (tumu.isEmpty)
        _BosDurum(tarama: tarama.calisiyor, yenile: _yenile)
      else
        _SayiSatiri(gorunen: ilanlar.length, suzgec: suzgec),
    ];

    return SayfaIskeleti(
      baslik: 'Kariyer Masası',
      ustBolum: widget.ustBolum,
      islemler: [
        Dugme(metin: 'İlan ekle', simge: LucideIcons.plus, tur: DugmeTuru.ikincil, onPressed: () => ilanEkle(context)),
        Dugme(metin: 'Yenile', simge: LucideIcons.refreshCw, yukleniyor: tarama.calisiyor, onPressed: _yenile),
      ],
      icerik: ust,
      ogeSayisi: ilanlar.length,
      ogeOlustur: (context, n) {
        final p = ilanlar[n];
        return IlanKarti(
          key: ValueKey(p.ilan.id),
          p: p,
          simdi: simdi,
          yeni: _bakisOkundu && !p.ilan.gizli && (_oncekiBakis == null || p.ilan.bulunmaTarihi.isAfter(_oncekiBakis!)),
          ac: () => ilanAyrintisi(context, ref, p),
          kaynagindaAc: p.ilan.baglanti.isEmpty ? null : () => masaustu.ac(p.ilan.baglanti),
          gizle: () async {
            final gizlenecek = !p.ilan.gizli;
            await depo.gizle(p.ilan.id, gizli: gizlenecek);
            if (!context.mounted || !gizlenecek) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text('"${p.ilan.baslik}" gizlendi.'),
                  action: SnackBarAction(label: 'Geri al', onPressed: () => depo.gizle(p.ilan.id, gizli: false)),
                ),
              );
          },
        );
      },
    );
  }
}

/// Tarama sürüyorsa ne yapıldığı, bittiyse özeti ve sorunlu kaynaklar.
class _TaramaSatiri extends ConsumerWidget {
  const _TaramaSatiri();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(taramaProvider);
    final durumlar = ref.watch(kaynakDurumlariProvider).value ?? const {};
    final simdi = ref.watch(saatProvider)();

    final String metin;
    Widget simge;
    if (t.calisiyor) {
      metin = t.mesaj;
      simge = SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: Renk.vurgu));
    } else {
      final son = durumlar.values.map((d) => d.sonTarama).whereType<DateTime>().fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
      metin = t.sonOzet?.metin ??
          (son == null ? 'Kaynaklar henüz taranmadı. Program açıkken 6 saatte bir kendisi tarar.' : 'Son tarama: ${_once(son, simdi)}. Program açıkken 6 saatte bir kendisi tarar.');
      simge = Icon(LucideIcons.radar, size: 16, color: Renk.soluk);
    }
    final hatalar = t.calisiyor ? const <String, String>{} : (t.sonOzet?.hatalar ?? const {});

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            simge,
            const SizedBox(width: 10),
            Expanded(child: Text(metin, style: Yazi.yardimci)),
            Dugme(
              metin: 'Kaynaklar',
              simge: LucideIcons.slidersHorizontal,
              tur: DugmeTuru.sade,
              onPressed: () => context.go('/modul/kariyer?sekme=ayarlar'),
            ),
          ],
        ),
        for (final MapEntry(key: ad, value: hata) in hatalar.entries)
          Padding(
            padding: const EdgeInsets.only(left: 26, top: 4),
            child: Text('$ad: $hata', style: Yazi.yardimci.copyWith(color: Renk.uyari)),
          ),
      ],
    );
  }

  static String _once(DateTime t, DateTime simdi) {
    final d = simdi.difference(t);
    if (d.inMinutes < 1) return 'az önce';
    if (d.inHours < 1) return '${d.inMinutes} dakika önce';
    if (d.inDays < 1) return '${d.inHours} saat önce';
    return '${d.inDays} gün önce';
  }
}

class _SuzgecCubugu extends ConsumerStatefulWidget {
  const _SuzgecCubugu();

  @override
  ConsumerState<_SuzgecCubugu> createState() => _SuzgecCubuguState();
}

class _SuzgecCubuguState extends ConsumerState<_SuzgecCubugu> {
  late final _arama = TextEditingController(text: ref.read(ilanSuzgeciProvider).arama);

  @override
  void dispose() {
    _arama.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(ilanSuzgeciProvider);
    final y = ref.read(ilanSuzgeciProvider.notifier);
    if (s.arama.isEmpty && _arama.text.isNotEmpty) _arama.clear();

    return Wrap(
      spacing: 8,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 260,
          child: TextField(
            controller: _arama,
            style: Yazi.govde,
            onChanged: (v) => y.degistir((s) => s.copyWith(arama: v)),
            decoration: InputDecoration(
              hintText: 'Ara: başlık, firma, metin',
              isDense: true,
              prefixIcon: Icon(LucideIcons.search, size: 16, color: Renk.soluk),
            ),
          ),
        ),
        for (final c in [CalismaSekli.uzaktan, CalismaSekli.hibrit, CalismaSekli.yerinde])
          SecimCipi(
            metin: c.ad,
            secili: s.sekiller.contains(c),
            degisti: (v) => y.degistir((s) => s.copyWith(sekiller: v ? {...s.sekiller, c} : ({...s.sekiller}..remove(c)))),
          ),
        _Secici<String?>(
          etiket: 'Kaynak',
          deger: s.kaynak,
          secenekler: [(null, 'Hepsi'), for (final k in tumKaynaklar) (k.kimlik, k.ad), (elleKaynak, kaynakAdi(elleKaynak))],
          secildi: (v) => y.degistir((s) => s.copyWith(kaynak: () => v)),
        ),
        _Secici<int>(
          etiket: 'En az puan',
          deger: s.enAzPuan,
          secenekler: const [(0, 'Hepsi'), (40, '40+'), (60, '60+'), (75, '75+')],
          secildi: (v) => y.degistir((s) => s.copyWith(enAzPuan: v)),
        ),
        SecimCipi(metin: 'E-postası olan', secili: s.epostalilar, degisti: (v) => y.degistir((s) => s.copyWith(epostalilar: v))),
        SecimCipi(metin: 'Gizlenenler', secili: s.gizlenenler, degisti: (v) => y.degistir((s) => s.copyWith(gizlenenler: v))),
        _Secici<IlanSiralamasi>(
          etiket: 'Sıra',
          deger: s.siralama,
          secenekler: [for (final o in IlanSiralamasi.values) (o, o.ad)],
          secildi: (v) => y.degistir((s) => s.copyWith(siralama: v)),
        ),
      ],
    );
  }
}

/// Açılır seçim: "Kaynak: Hepsi ▾".
class _Secici<T> extends StatelessWidget {
  const _Secici({required this.etiket, required this.deger, required this.secenekler, required this.secildi});

  final String etiket;
  final T deger;
  final List<(T, String)> secenekler;
  final ValueChanged<T> secildi;

  @override
  Widget build(BuildContext context) {
    final ad = secenekler.where((s) => s.$1 == deger).map((s) => s.$2).firstOrNull ?? '';
    return PopupMenuButton<int>(
      tooltip: etiket,
      onSelected: (i) => secildi(secenekler[i].$1),
      color: Renk.yuzey2,
      itemBuilder: (_) => [
        for (final (i, (_, a)) in secenekler.indexed)
          PopupMenuItem(value: i, child: Text(a, style: Yazi.govde.copyWith(fontWeight: a == ad ? FontWeight.w700 : null))),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(Olcu.dugmeKosesi), border: Border.all(color: Renk.alanKenari)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$etiket: ', style: Yazi.govde.copyWith(color: Renk.soluk)),
            Text(ad, style: Yazi.govdeKalin),
            const SizedBox(width: 4),
            Icon(LucideIcons.chevronDown, size: 15, color: Renk.soluk),
          ],
        ),
      ),
    );
  }
}

class _SayiSatiri extends ConsumerWidget {
  const _SayiSatiri({required this.gorunen, required this.suzgec});
  final int gorunen;
  final IlanSuzgeci suzgec;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Row(
    children: [
      Text(
        gorunen == 0 ? 'Süzgece uyan ilan yok.' : '$gorunen ilan',
        style: Yazi.govdeKalin.copyWith(color: gorunen == 0 ? Renk.soluk : Renk.yazi),
      ),
      if (!suzgec.varsayilanMi) ...[
        const SizedBox(width: 8),
        Dugme(metin: 'Süzgeci temizle', tur: DugmeTuru.sade, onPressed: ref.read(ilanSuzgeciProvider.notifier).temizle),
      ],
    ],
  );
}

class _BosDurum extends ConsumerWidget {
  const _BosDurum({required this.tarama, required this.yenile});
  final bool tarama;
  final VoidCallback yenile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final beceriYok = (ref.watch(becerilerProvider).value ?? const []).isEmpty;
    return BelirerekGel(
      child: Container(
        padding: const EdgeInsets.all(36),
        decoration: BoxDecoration(
          color: Renk.yuzey,
          borderRadius: BorderRadius.circular(Olcu.kartKosesi),
          border: Border.all(color: Renk.cizgi),
        ),
        child: Column(
          children: [
            Icon(LucideIcons.listChecks, size: 34, color: Renk.vurgu),
            const SizedBox(height: 14),
            Text(tarama ? 'Kaynaklar taranıyor…' : 'Henüz ilan yok', style: Yazi.kartBasligi),
            const SizedBox(height: 8),
            Text(
              beceriYok
                  ? 'Önce Profil\'e becerilerini ve hedef rollerini yaz: ilanlar bunlarla aranır ve puanlanır.'
                  : '"Yenile" ile kaynakları tara ya da gördüğün bir ilanı "İlan ekle" ile ekle.',
              style: Yazi.govde.copyWith(color: Renk.soluk),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            beceriYok
                ? Dugme(metin: 'Profili düzenle', simge: LucideIcons.user, onPressed: () => context.go('/modul/kariyer?sekme=profil'))
                : Dugme(metin: 'Şimdi tara', simge: LucideIcons.refreshCw, yukleniyor: tarama, onPressed: yenile),
          ],
        ),
      ),
    );
  }
}
