import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/saat.dart';
import '../../core/tema/olculer.dart';
import '../../core/tema/renkler.dart';
import '../../core/tema/yazi.dart';
import '../../core/veritabani/veritabani.dart';
import '../../shared/alan.dart';
import '../../shared/diyaloglar.dart';
import '../../shared/dugmeler.dart';
import '../../shared/hareket.dart';
import '../../shared/sayfa.dart';
import 'gorev_bilesenleri.dart';
import 'gorev_kurallari.dart';
import 'veri/gorev_deposu.dart';

/// Yeni liste ([liste] yoksa) ya da listeyi düzenleme; kaydedilen listenin kimliğini döner.
Future<int?> listeDiyalogu(BuildContext context, {GorevListesi? liste}) =>
    showDialog<int>(context: context, builder: (_) => _ListeDiyalogu(liste: liste));

class _ListeDiyalogu extends ConsumerStatefulWidget {
  const _ListeDiyalogu({this.liste});
  final GorevListesi? liste;

  @override
  ConsumerState<_ListeDiyalogu> createState() => _ListeDiyaloguState();
}

class _ListeDiyaloguState extends ConsumerState<_ListeDiyalogu> {
  final _form = GlobalKey<FormState>();
  late final _ad = TextEditingController(text: widget.liste?.ad ?? '');
  late int _renk = widget.liste?.renk ?? 0;
  late String _simge = widget.liste?.simge ?? 'liste';

  @override
  void dispose() {
    _ad.dispose();
    super.dispose();
  }

  Future<void> _kaydet() async {
    if (!_form.currentState!.validate()) return;
    final depo = ref.read(gorevDeposuProvider);
    final l = widget.liste;
    final int id;
    if (l == null) {
      id = await depo.listeEkle(ad: _ad.text, renk: _renk, simge: _simge);
    } else {
      await depo.listeGuncelle(l.id, ad: _ad.text, renk: _renk, simge: _simge);
      id = l.id;
    }
    if (mounted) Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) => Diyalog(
    baslik: widget.liste == null ? 'Yeni liste' : 'Listeyi düzenle',
    genislik: 480,
    icerik: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CallbackShortcuts(
            bindings: {const SingleActivator(LogicalKeyboardKey.enter): _kaydet},
            child: MetinAlani(etiket: 'Ad', controller: _ad, ipucu: 'Örn. İş, Ev, Alışveriş', dogrula: Dogrula.zorunlu, otomatikOdak: true),
          ),
          const SizedBox(height: 20),
          Text('Renk', style: Yazi.yardimci.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final (i, r) in Renk.listeRenkleri.indexed)
                Semantics(
                  button: true,
                  selected: i == _renk,
                  label: 'Renk ${i + 1}',
                  excludeSemantics: true,
                  child: Dokunulabilir(
                    onTap: () => setState(() => _renk = i),
                    builder: (context, uzerinde, _) => AnimatedContainer(
                      duration: Hareket.hizli,
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: r,
                        shape: BoxShape.circle,
                        border: Border.all(color: i == _renk ? Renk.yazi : (uzerinde ? Renk.soluk : Colors.transparent), width: 2.5),
                      ),
                      child: i == _renk ? Icon(LucideIcons.check, size: 15, color: Renk.zemin) : null,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Simge', style: Yazi.yardimci.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final MapEntry(key: k, value: s) in listeSimgeleri.entries)
                Semantics(
                  button: true,
                  selected: k == _simge,
                  label: 'Simge $k',
                  excludeSemantics: true,
                  child: Dokunulabilir(
                    onTap: () => setState(() => _simge = k),
                    builder: (context, uzerinde, _) {
                      final secili = k == _simge;
                      final r = Renk.listeRengi(_renk);
                      return AnimatedContainer(
                        duration: Hareket.hizli,
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: secili ? r.withValues(alpha: 0.18) : (uzerinde ? Renk.yuzey2 : Colors.transparent),
                          borderRadius: BorderRadius.circular(Olcu.dugmeKosesi),
                          border: Border.all(color: secili ? r : Renk.cizgi),
                        ),
                        child: Icon(s, size: 18, color: secili ? r : Renk.soluk),
                      );
                    },
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
    islemler: [
      Dugme(metin: 'Vazgeç', tur: DugmeTuru.sade, onPressed: () => Navigator.pop(context)),
      Dugme(metin: widget.liste == null ? 'Oluştur' : 'Kaydet', simge: LucideIcons.check, onPressed: _kaydet),
    ],
  );
}

/// Onay alıp listeyi görevleriyle birlikte siler; silindiyse true.
Future<bool> listeyiSil(BuildContext context, WidgetRef ref, GorevListesi liste, int gorevSayisi) async {
  final evet = await onayIste(
    context,
    baslik: '“${liste.ad}” silinsin mi?',
    metin: gorevSayisi == 0
        ? 'Liste boş. Silinince geri alınamaz.'
        : 'Listedeki $gorevSayisi görev de (tamamlananlar dahil) silinir. Bu işlem geri alınamaz.',
    onayMetni: 'Listeyi sil',
    tehlikeli: true,
  );
  if (!evet) return false;
  await ref.read(gorevDeposuProvider).listeSil(liste.id);
  return true;
}

/// Görünümü düz metin olarak panoya kopyalar (mesaja, nota yapıştırmak için).
Future<void> metinOlarakKopyala(BuildContext context, WidgetRef ref, String baslik, GorunumIcerigi icerik) async {
  final adimlar = ref.read(gorevAdimlariProvider).value ?? const {};
  final simdi = ref.read(saatProvider)();
  await Clipboard.setData(ClipboardData(text: gorunumMetni(baslik, icerik, adimlar, simdi)));
  if (context.mounted) bildir(context, 'Liste panoya kopyalandı.');
}

/// "☐ Faturayı öde (Yarın 15:00) #ev" satırlarıyla düz metin.
String gorunumMetni(String baslik, GorunumIcerigi icerik, Map<int, List<GorevAdimi>> adimlar, DateTime simdi) {
  final b = StringBuffer(baslik);
  void yaz(Gorev g) {
    final ek = [
      if (g.sonTarih != null) '(${tarihMetni(g.sonTarih!, g.saatVar, simdi)})',
      for (final e in g.etiketler) '#$e',
    ];
    b.write('\n${g.tamamlandi ? '☑' : '☐'} ${g.baslik}${ek.isEmpty ? '' : ' ${ek.join(' ')}'}');
    for (final a in adimlar[g.id] ?? const <GorevAdimi>[]) {
      b.write('\n    ${a.tamamlandi ? '☑' : '☐'} ${a.baslik}');
    }
  }

  for (final grup in icerik.gruplar.where((g) => g.gorevler.isNotEmpty)) {
    b.write('\n');
    if (grup.baslik.isNotEmpty) b.write('\n${grup.baslik}');
    grup.gorevler.forEach(yaz);
  }
  if (icerik.tamamlananlar.isNotEmpty) {
    b.write('\n\nTamamlananlar');
    icerik.tamamlananlar.forEach(yaz);
  }
  return b.toString();
}
