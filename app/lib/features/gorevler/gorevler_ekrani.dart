import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/tema/olculer.dart';
import '../../core/tema/renkler.dart';
import '../../core/tema/yazi.dart';
import '../../core/veritabani/veritabani.dart';
import '../../shared/alan.dart';
import '../../shared/diyaloglar.dart';
import '../../shared/dugmeler.dart';
import '../../shared/hareket.dart';
import '../../shared/sayfa.dart';
import 'gorev_ayrintisi.dart';
import 'gorev_bilesenleri.dart';
import 'gorev_durumu.dart';
import 'gorev_islemleri.dart';
import 'gorev_kurallari.dart';
import 'hizli_ekleme.dart';
import 'liste_diyaloglari.dart';
import 'veri/gorev_deposu.dart';
import 'veri/gorev_tablolari.dart';

/// Görevler modülünün ekranı (bölüm 11). Açık görünüm adreste durur:
/// `/modul/gorevler?gorunum=bugun`, `?liste=3`, `?etiket=ev`.
class GorevlerEkrani extends ConsumerStatefulWidget {
  const GorevlerEkrani({super.key});

  /// Bu genişlikten itibaren ayrıntı sağda panel olarak açılır; altında diyalog.
  static const panelSiniri = 1080.0;

  /// Bu genişliğin altında sol sütun yerine açılır seçici.
  static const menuSiniri = 760.0;

  @override
  ConsumerState<GorevlerEkrani> createState() => _GorevlerEkraniState();
}

class _GorevlerEkraniState extends ConsumerState<GorevlerEkrani> {
  final _hizliOdak = FocusNode();
  final _aramaOdak = FocusNode();
  final _ekranOdak = FocusNode();
  final _arama = TextEditingController();
  bool _genis = true;

  @override
  void dispose() {
    _hizliOdak.dispose();
    _aramaOdak.dispose();
    _ekranOdak.dispose();
    _arama.dispose();
    super.dispose();
  }

  void _git(Gorunum g) {
    ref.read(seciliGorevProvider.notifier).sec(null);
    _aramayiTemizle();
    context.go(Uri(path: '/modul/gorevler', queryParameters: g.sorgu).toString());
  }

  void _aramayiTemizle() {
    _arama.clear();
    ref.read(gorevAramaProvider.notifier).yaz('');
  }

  void _sec(int id) {
    if (_genis) {
      final secili = ref.read(seciliGorevProvider);
      ref.read(seciliGorevProvider.notifier).sec(secili == id ? null : id);
    } else {
      ayrintiDiyalogu(context, id);
    }
  }

  void _esc() {
    if (ref.read(seciliGorevProvider) != null) {
      ref.read(seciliGorevProvider.notifier).sec(null);
    } else if (_arama.text.isNotEmpty) {
      _aramayiTemizle();
    }
    _ekranOdak.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final gorunum = Gorunum.sorgudan(GoRouterState.of(context).uri.queryParameters);
    final gorevler = ref.watch(gorevlerProvider).value ?? const <Gorev>[];
    final listeler = ref.watch(gorevListeleriProvider).value ?? const <GorevListesi>[];
    final simdi = ref.watch(simdiProvider);
    final secili = ref.watch(seciliGorevProvider);

    // Dar pencerede hatırlatmadan "Aç" denince ayrıntı diyalogda açılır.
    ref.listen(seciliGorevProvider, (_, id) {
      if (id != null && !_genis) {
        ref.read(seciliGorevProvider.notifier).sec(null);
        ayrintiDiyalogu(context, id);
      }
    });

    final secilenVar = secili != null && gorevler.any((g) => g.id == secili);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): _hizliOdak.requestFocus,
        const SingleActivator(LogicalKeyboardKey.keyF, control: true): _aramaOdak.requestFocus,
        const SingleActivator(LogicalKeyboardKey.escape): _esc,
      },
      child: Focus(
        focusNode: _ekranOdak,
        autofocus: true,
        child: LayoutBuilder(
          builder: (context, k) {
            _genis = k.maxWidth >= GorevlerEkrani.panelSiniri;
            final menulu = k.maxWidth >= GorevlerEkrani.menuSiniri;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (menulu) ...[
                  SizedBox(
                    width: 250,
                    child: _GorunumMenusu(gorunum: gorunum, gorevler: gorevler, listeler: listeler, simdi: simdi, git: _git),
                  ),
                  VerticalDivider(width: 1, color: Renk.cizgi),
                ],
                Expanded(
                  child: _OrtaBolum(
                    gorunum: gorunum,
                    gorevler: gorevler,
                    listeler: listeler,
                    simdi: simdi,
                    secili: _genis ? secili : null,
                    hizliOdak: _hizliOdak,
                    aramaOdak: _aramaOdak,
                    arama: _arama,
                    sec: _sec,
                    git: _git,
                    menulu: menulu,
                  ),
                ),
                if (_genis)
                  AnimatedSize(
                    duration: Hareket.orta,
                    curve: Hareket.egri,
                    alignment: Alignment.centerLeft,
                    child: secilenVar
                        ? Row(
                            children: [
                              VerticalDivider(width: 1, color: Renk.cizgi),
                              SizedBox(
                                width: 400,
                                child: GorevAyrintisi(
                                  key: ValueKey(secili),
                                  gorevId: secili,
                                  kapat: () => ref.read(seciliGorevProvider.notifier).sec(null),
                                ),
                              ),
                            ],
                          )
                        : const SizedBox(width: 0),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Sol sütun

class _GorunumMenusu extends ConsumerWidget {
  const _GorunumMenusu({required this.gorunum, required this.gorevler, required this.listeler, required this.simdi, required this.git});

  final Gorunum gorunum;
  final List<Gorev> gorevler;
  final List<GorevListesi> listeler;
  final DateTime simdi;
  final ValueChanged<Gorunum> git;

  static const akillilar = [
    GorunumTuru.bugun,
    GorunumTuru.yaklasan,
    GorunumTuru.onemli,
    GorunumTuru.planli,
    GorunumTuru.tumu,
    GorunumTuru.gelenKutusu,
    GorunumTuru.tamamlanan,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final etiketler = GorunumHesabi.etiketler(gorevler);
    int sayi(Gorunum g) => GorunumHesabi.sayi(gorevler, g, simdi);
    final gecikmis = gorevler.where((g) => !g.tamamlandi && g.gecikmis(simdi) && !g.bugunMu(simdi)).length;

    return ColoredBox(
      color: Renk.zemin,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 26, 12, 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 14),
            child: Text('Görevler', style: Yazi.kartBasligi),
          ),
          for (final t in akillilar)
            _MenuSatiri(
              simge: gorunumSimgesi(t),
              ad: t.ad,
              sayi: t == GorunumTuru.tamamlanan ? 0 : sayi(Gorunum(t)),
              uyariSayisi: t == GorunumTuru.bugun ? gecikmis : 0,
              secili: gorunum == Gorunum(t),
              onTap: () => git(Gorunum(t)),
            ),
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 0, 6),
            child: Row(
              children: [
                Expanded(child: Text('LİSTELER', style: Yazi.ustEtiket)),
                SimgeDugmesi(
                  simge: LucideIcons.plus,
                  ipucu: 'Yeni liste',
                  boyut: 28,
                  onPressed: () async {
                    final id = await listeDiyalogu(context);
                    if (id != null) git(Gorunum.liste(id));
                  },
                ),
              ],
            ),
          ),
          if (listeler.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 2, 10, 4),
              child: Text('İş, Ev, Alışveriş gibi listeler oluştur.', style: Yazi.yardimci),
            ),
          for (final (i, l) in listeler.indexed)
            _MenuSatiri(
              rozet: ListeRozeti(renk: l.renk, simge: l.simge, boyut: 24),
              ad: l.ad,
              sayi: sayi(Gorunum.liste(l.id)),
              secili: gorunum == Gorunum.liste(l.id),
              onTap: () => git(Gorunum.liste(l.id)),
              menu: (konum) => listeMenusu(context, ref, l, konum, ilk: i == 0, son: i == listeler.length - 1, sonra: () {
                if (gorunum == Gorunum.liste(l.id)) git(const Gorunum(GorunumTuru.bugun));
              }),
            ),
          if (etiketler.isNotEmpty) ...[
            const SizedBox(height: 22),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
              child: Text('ETİKETLER', style: Yazi.ustEtiket),
            ),
            for (final (e, n) in etiketler)
              _MenuSatiri(
                simge: LucideIcons.hash,
                ad: e,
                sayi: n,
                secili: gorunum.tur == GorunumTuru.etiket && gorunum.etiket?.toLowerCase() == e.toLowerCase(),
                onTap: () => git(Gorunum.etiketli(e)),
              ),
          ],
        ],
      ),
    );
  }
}

/// Listeye sağ tıklayınca (ya da başlıktaki ⋯ menüsünden): düzenle, taşı, sil.
Future<void> listeMenusu(
  BuildContext context,
  WidgetRef ref,
  GorevListesi l,
  Offset konum, {
  required bool ilk,
  required bool son,
  required VoidCallback sonra,
}) async {
  final depo = ref.read(gorevDeposuProvider);
  final secim = await showMenu<String>(
    context: context,
    color: Renk.yuzey2,
    position: RelativeRect.fromLTRB(konum.dx, konum.dy, konum.dx + 1, konum.dy + 1),
    items: [
      _menuOgesi('duzenle', LucideIcons.pencil, 'Listeyi düzenle'),
      if (!ilk) _menuOgesi('yukari', LucideIcons.arrowUp, 'Yukarı taşı'),
      if (!son) _menuOgesi('asagi', LucideIcons.arrowDown, 'Aşağı taşı'),
      _menuOgesi('sil', LucideIcons.trash2, 'Listeyi sil', uyari: true),
    ],
  );
  if (!context.mounted) return;
  switch (secim) {
    case 'duzenle':
      await listeDiyalogu(context, liste: l);
    case 'yukari':
      await depo.listeTasi(l.id, -1);
    case 'asagi':
      await depo.listeTasi(l.id, 1);
    case 'sil':
      final sayi = (ref.read(gorevlerProvider).value ?? const <Gorev>[]).where((g) => g.listeId == l.id).length;
      if (await listeyiSil(context, ref, l, sayi)) sonra();
  }
}

PopupMenuItem<String> _menuOgesi(String deger, IconData simge, String ad, {bool uyari = false}) => PopupMenuItem(
  value: deger,
  height: 40,
  child: Row(
    children: [
      Icon(simge, size: 16, color: uyari ? Renk.uyari : Renk.soluk),
      const SizedBox(width: 12),
      Flexible(
        child: Text(ad, overflow: TextOverflow.ellipsis, style: Yazi.govde.copyWith(color: uyari ? Renk.uyari : Renk.yazi)),
      ),
    ],
  ),
);

class _MenuSatiri extends StatelessWidget {
  const _MenuSatiri({
    this.simge,
    this.rozet,
    required this.ad,
    required this.sayi,
    required this.secili,
    required this.onTap,
    this.uyariSayisi = 0,
    this.menu,
  });

  final IconData? simge;
  final Widget? rozet;
  final String ad;
  final int sayi;

  /// Bugün'ün yanında gecikmişlerin sayısı (uyarı renginde).
  final int uyariSayisi;
  final bool secili;
  final VoidCallback onTap;
  final void Function(Offset konum)? menu;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: secili,
    label: [ad, if (sayi > 0) '$sayi', if (uyariSayisi > 0) '$uyariSayisi gecikmiş'].join(', '),
    excludeSemantics: true,
    child: GestureDetector(
      onSecondaryTapUp: menu == null ? null : (d) => menu!(d.globalPosition),
      child: Dokunulabilir(
        onTap: onTap,
        basincaKucul: false,
        builder: (context, uzerinde, _) => AnimatedContainer(
          duration: Hareket.hizli,
          margin: const EdgeInsets.only(bottom: 2),
          padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
          decoration: BoxDecoration(
            color: secili ? Renk.vurgu.withValues(alpha: 0.13) : (uzerinde ? Renk.yuzey2 : Colors.transparent),
            borderRadius: BorderRadius.circular(Olcu.dugmeKosesi),
          ),
          child: Row(
            children: [
              rozet ?? Icon(simge, size: 17, color: secili ? Renk.vurgu : Renk.soluk),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  ad,
                  overflow: TextOverflow.ellipsis,
                  style: Yazi.govde.copyWith(color: secili ? Renk.yazi : Renk.yazi.withValues(alpha: 0.88), fontWeight: secili ? FontWeight.w600 : null),
                ),
              ),
              if (uyariSayisi > 0) ...[
                Tooltip(
                  message: '$uyariSayisi gecikmiş',
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(color: Renk.uyari.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(10)),
                    child: Text('$uyariSayisi', style: Yazi.sayi.copyWith(color: Renk.uyari, fontSize: 11.5)),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              if (sayi > 0) Text('$sayi', style: Yazi.sayi.copyWith(color: secili ? Renk.vurgu : Renk.soluk)),
              if (menu != null && uzerinde) ...[
                const SizedBox(width: 4),
                Builder(
                  builder: (c) => SimgeDugmesi(
                    simge: LucideIcons.ellipsis,
                    ipucu: 'Liste işlemleri',
                    boyut: 24,
                    onPressed: () {
                      final kutu = c.findRenderObject()! as RenderBox;
                      menu!(kutu.localToGlobal(Offset(0, kutu.size.height)));
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------- Orta bölüm

/// Görünümün ekranda gösterilen bir satırı (grup başlığı, görev, tamamlananlar düğmesi).
sealed class _Oge {
  const _Oge();
}

class _BaslikOgesi extends _Oge {
  const _BaslikOgesi(this.grup);
  final GorevGrubu grup;
}

class _GorevOgesi extends _Oge {
  const _GorevOgesi(this.gorev);
  final Gorev gorev;
}

class _TamamlananlarOgesi extends _Oge {
  const _TamamlananlarOgesi(this.sayi);
  final int sayi;
}

class _OrtaBolum extends ConsumerWidget {
  const _OrtaBolum({
    required this.gorunum,
    required this.gorevler,
    required this.listeler,
    required this.simdi,
    required this.secili,
    required this.hizliOdak,
    required this.aramaOdak,
    required this.arama,
    required this.sec,
    required this.git,
    required this.menulu,
  });

  final Gorunum gorunum;
  final List<Gorev> gorevler;
  final List<GorevListesi> listeler;
  final DateTime simdi;
  final int? secili;
  final FocusNode hizliOdak;
  final FocusNode aramaOdak;
  final TextEditingController arama;
  final ValueChanged<int> sec;
  final ValueChanged<Gorunum> git;
  final bool menulu;

  String _baslik(GorevListesi? liste) => switch (gorunum.tur) {
    GorunumTuru.liste => liste?.ad ?? 'Liste',
    GorunumTuru.etiket => '#${gorunum.etiket}',
    _ => gorunum.tur.ad,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liste = gorunum.tur == GorunumTuru.liste ? listeler.where((l) => l.id == gorunum.listeId).firstOrNull : null;
    final aramaMetni = ref.watch(gorevAramaProvider);
    final siralama = ref.watch(gorevSiralamasiProvider).value ?? Siralama.akilli;
    final adimlar = ref.watch(gorevAdimlariProvider).value ?? const <int, List<GorevAdimi>>{};
    final tamamlananlarAcik = ref.watch(tamamlananlarAcikProvider);
    final icerik = GorunumHesabi.hesapla(
      gorevler: gorevler,
      gorunum: gorunum,
      simdi: simdi,
      siralama: siralama,
      arama: aramaMetni,
      adimlar: adimlar,
    );
    final listeAdi = {for (final l in listeler) l.id: l};
    final baslik = aramaMetni.trim().isEmpty ? _baslik(liste) : 'Arama: “${aramaMetni.trim()}”';
    final ekleyebilir = gorunum.tur != GorunumTuru.tamamlanan && aramaMetni.trim().isEmpty;

    // Bugün ilerlemesi: bugünkü açıklar + bugün tamamlananlar.
    final bugunAcik = gorunum.tur == GorunumTuru.bugun ? icerik.acikSayisi : 0;
    final bugunBiten = gorunum.tur == GorunumTuru.bugun ? icerik.tamamlananlar.length : 0;

    final ogeler = <_Oge>[
      for (final g in icerik.gruplar)
        if (g.gorevler.isNotEmpty) ...[if (g.baslik.isNotEmpty) _BaslikOgesi(g), for (final x in g.gorevler) _GorevOgesi(x)],
      if (icerik.tamamlananlar.isNotEmpty) ...[
        _TamamlananlarOgesi(icerik.tamamlananlar.length),
        if (tamamlananlarAcik) for (final x in icerik.tamamlananlar) _GorevOgesi(x),
      ],
    ];
    final bos = icerik.acikSayisi == 0 && (gorunum.tur != GorunumTuru.tamamlanan || icerik.gruplar.isEmpty);

    Widget satir(Gorev g) => GorevSatiri(
      key: ValueKey(g.id),
      gorev: g,
      simdi: simdi,
      secili: g.id == secili,
      liste: gorunum.tur == GorunumTuru.liste ? null : listeAdi[g.listeId],
      adimlar: adimlar[g.id] ?? const [],
      tamamla: (t) => GorevIslemleri.tamamla(context, ref, g, t),
      sec: () => sec(g.id),
      onemDegisti: (o) => ref.read(gorevDeposuProvider).guncelle(
        g.id,
        GorevlerCompanion(oncelik: Value(o ? Oncelik.yuksek.index : Oncelik.yok.index)),
      ),
      menu: (konum) => _gorevMenusu(context, ref, g, konum),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Başlık ve araçlar
        Padding(
          padding: const EdgeInsets.fromLTRB(32, 26, 32, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, k) {
                  final baslikBolumu = Row(
                    children: [
                      if (liste != null) ...[ListeRozeti(renk: liste.renk, simge: liste.simge, boyut: 34), const SizedBox(width: 14)],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(baslik, style: Yazi.sayfaBasligi, maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              gorunum.tur == GorunumTuru.bugun && aramaMetni.isEmpty
                                  ? DateFormat('d MMMM EEEE', 'tr').format(simdi)
                                  : (gorunum.tur == GorunumTuru.tamamlanan
                                        ? '${icerik.gruplar.fold(0, (t, g) => t + g.gorevler.length)} tamamlanmış görev'
                                        : '${icerik.acikSayisi} açık görev'),
                              style: Yazi.govde.copyWith(color: Renk.soluk),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                  final araclar = [
                    if (!menulu) _DarGorunumSecici(gorunum: gorunum, listeler: listeler, git: git),
                    _AramaKutusu(denetleyici: arama, odak: aramaOdak),
                    if (gorunum.tur != GorunumTuru.tamamlanan)
                      AcilirSecici<Siralama>(
                        etiket: 'Sırala',
                        deger: siralama,
                        secenekler: [for (final s in Siralama.values) (s, s.ad)],
                        secildi: (s) => ref.read(gorevSiralamasiProvider.notifier).sec(s),
                      ),
                    Builder(
                      builder: (c) => SimgeDugmesi(
                        simge: LucideIcons.ellipsisVertical,
                        ipucu: 'Diğer işlemler',
                        onPressed: () => _digerIslemler(c, ref, baslik, icerik, liste),
                      ),
                    ),
                  ];
                  // Geniş alanda araçlar başlığın sağında; dar alanda altında.
                  if (k.maxWidth >= 860 && menulu) {
                    return Row(
                      children: [
                        Expanded(child: baslikBolumu),
                        for (final w in araclar) ...[const SizedBox(width: 8), w],
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      baslikBolumu,
                      const SizedBox(height: 14),
                      Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: araclar),
                    ],
                  );
                },
              ),
              if (gorunum.tur == GorunumTuru.bugun && aramaMetni.isEmpty && bugunAcik + bugunBiten > 0) ...[
                const SizedBox(height: 16),
                _Ilerleme(biten: bugunBiten, toplam: bugunAcik + bugunBiten),
              ],
              if (ekleyebilir) ...[
                const SizedBox(height: 18),
                _HizliEkle(gorunum: gorunum, listeler: listeler, odak: hizliOdak, liste: liste),
              ],
              const SizedBox(height: 6),
            ],
          ),
        ),

        // Görevler
        Expanded(
          child: bos && ogeler.isEmpty
              ? _BosDurum(gorunum: gorunum, arama: aramaMetni.trim().isNotEmpty)
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(32, 4, 32, 40),
                  itemCount: ogeler.length + (bos ? 1 : 0),
                  itemBuilder: (context, i) {
                    if (bos && i == 0) return _BosDurum(gorunum: gorunum, arama: aramaMetni.trim().isNotEmpty, kucuk: true);
                    final o = ogeler[i - (bos ? 1 : 0)];
                    return switch (o) {
                      _BaslikOgesi(:final grup) => GrupBasligi(baslik: grup.baslik, sayi: grup.gorevler.length, uyari: grup.uyari),
                      _GorevOgesi(:final gorev) => Padding(padding: const EdgeInsets.only(bottom: 6), child: satir(gorev)),
                      _TamamlananlarOgesi(:final sayi) => _TamamlananlarDugmesi(sayi: sayi, acik: tamamlananlarAcik),
                    };
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _digerIslemler(BuildContext c, WidgetRef ref, String baslik, GorunumIcerigi icerik, GorevListesi? liste) async {
    final kutu = c.findRenderObject()! as RenderBox;
    final konum = kutu.localToGlobal(Offset(0, kutu.size.height));
    final tamamlananSayi = icerik.tamamlananlar.length + (gorunum.tur == GorunumTuru.tamamlanan ? icerik.gruplar.fold(0, (t, g) => t + g.gorevler.length) : 0);
    final secim = await showMenu<String>(
      context: c,
      color: Renk.yuzey2,
      position: RelativeRect.fromLTRB(konum.dx - 200, konum.dy, konum.dx, konum.dy + 1),
      items: [
        _menuOgesi('kopyala', LucideIcons.copy, 'Metin olarak kopyala'),
        if (tamamlananSayi > 0) _menuOgesi('temizle', LucideIcons.eraser, 'Tamamlananları sil ($tamamlananSayi)'),
        if (liste != null) ...[
          _menuOgesi('duzenle', LucideIcons.pencil, 'Listeyi düzenle'),
          _menuOgesi('sil', LucideIcons.trash2, 'Listeyi sil', uyari: true),
        ],
      ],
    );
    if (!c.mounted) return;
    switch (secim) {
      case 'kopyala':
        await metinOlarakKopyala(c, ref, baslik, icerik);
      case 'temizle':
        final evet = await onayIste(
          c,
          baslik: 'Tamamlananlar silinsin mi?',
          metin: 'Bu görünümdeki $tamamlananSayi tamamlanmış görev silinir. Bu işlem geri alınamaz.',
          onayMetni: 'Sil',
          tehlikeli: true,
        );
        if (!evet) return;
        final ids = [...icerik.tamamlananlar, for (final g in icerik.gruplar) ...g.gorevler].map((g) => g.id);
        final n = await ref.read(gorevDeposuProvider).tamamlananlariSil(ids);
        if (c.mounted) bildir(c, '$n tamamlanmış görev silindi.');
      case 'duzenle':
        await listeDiyalogu(c, liste: liste);
      case 'sil':
        final sayi = gorevler.where((g) => g.listeId == liste!.id).length;
        if (await listeyiSil(c, ref, liste!, sayi)) git(const Gorunum(GorunumTuru.bugun));
    }
  }

  Future<void> _gorevMenusu(BuildContext context, WidgetRef ref, Gorev g, Offset konum) async {
    final depo = ref.read(gorevDeposuProvider);
    final bugun = Gun.basi(simdi);
    final planli = g.bugunePlanlandi(simdi);
    final secim = await showMenu<String>(
      context: context,
      color: Renk.yuzey2,
      position: RelativeRect.fromLTRB(konum.dx, konum.dy, konum.dx + 1, konum.dy + 1),
      items: [
        if (!g.tamamlandi) ...[
          _menuOgesi('bugun', LucideIcons.sun, planli ? 'Bugünüm\'den çıkar' : 'Bugünüm\'e ekle'),
          _menuOgesi('bugunTarih', LucideIcons.calendar, 'Son tarih: bugün'),
          _menuOgesi('yarin', LucideIcons.calendarClock, 'Son tarih: yarın'),
          if (g.sonTarih != null) _menuOgesi('tarihsiz', LucideIcons.calendarX, 'Tarihi kaldır'),
          const PopupMenuDivider(),
          for (final o in Oncelik.values.reversed)
            if (o.index != g.oncelik) _menuOgesi('oncelik${o.index}', LucideIcons.flag, 'Öncelik: ${o.ad}'),
          const PopupMenuDivider(),
        ],
        _menuOgesi('ac', LucideIcons.squarePen, 'Ayrıntıları aç'),
        _menuOgesi('sil', LucideIcons.trash2, 'Sil', uyari: true),
      ],
    );
    if (!context.mounted || secim == null) return;
    DateTime saatiKoru(DateTime d) => g.saatVar && g.sonTarih != null ? DateTime(d.year, d.month, d.day, g.sonTarih!.hour, g.sonTarih!.minute) : d;
    switch (secim) {
      case 'bugun':
        await depo.bugune(g.id, !planli);
      case 'bugunTarih':
        await depo.tarihYaz(g.id, saatiKoru(bugun), saatVar: g.saatVar);
      case 'yarin':
        await depo.tarihYaz(g.id, saatiKoru(Gun.ekle(bugun, 1)), saatVar: g.saatVar);
      case 'tarihsiz':
        await depo.tarihYaz(g.id, null, saatVar: false);
      case 'ac':
        sec(g.id);
      case 'sil':
        await GorevIslemleri.sil(context, ref, g);
      default:
        if (secim.startsWith('oncelik')) {
          await depo.guncelle(g.id, GorevlerCompanion(oncelik: Value(int.parse(secim.substring(7)))));
        }
    }
  }
}

/// Dar pencerede sol sütun yerine.
class _DarGorunumSecici extends StatelessWidget {
  const _DarGorunumSecici({required this.gorunum, required this.listeler, required this.git});
  final Gorunum gorunum;
  final List<GorevListesi> listeler;
  final ValueChanged<Gorunum> git;

  @override
  Widget build(BuildContext context) {
    final secenekler = <(Gorunum, String)>[
      for (final t in _GorunumMenusu.akillilar) (Gorunum(t), t.ad),
      for (final l in listeler) (Gorunum.liste(l.id), l.ad),
      if (gorunum.tur == GorunumTuru.etiket) (gorunum, '#${gorunum.etiket}'),
    ];
    return AcilirSecici<Gorunum>(etiket: 'Görünüm', deger: gorunum, secenekler: secenekler, secildi: git);
  }
}

class _AramaKutusu extends ConsumerStatefulWidget {
  const _AramaKutusu({required this.denetleyici, required this.odak});
  final TextEditingController denetleyici;
  final FocusNode odak;

  @override
  ConsumerState<_AramaKutusu> createState() => _AramaKutusuState();
}

class _AramaKutusuState extends ConsumerState<_AramaKutusu> {
  @override
  void initState() {
    super.initState();
    widget.odak.addListener(_yenile);
  }

  @override
  void dispose() {
    widget.odak.removeListener(_yenile);
    super.dispose();
  }

  void _yenile() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final acik = widget.odak.hasFocus || widget.denetleyici.text.isNotEmpty;
    return AnimatedContainer(
      duration: Hareket.orta,
      curve: Hareket.egri,
      width: acik ? 240 : 150,
      child: TextField(
        controller: widget.denetleyici,
        focusNode: widget.odak,
        style: Yazi.govde,
        onChanged: (s) {
          ref.read(gorevAramaProvider.notifier).yaz(s);
          setState(() {});
        },
        decoration: InputDecoration(
          hintText: 'Ara (Ctrl+F)',
          prefixIcon: Icon(LucideIcons.search, size: 16, color: Renk.soluk),
          prefixIconConstraints: const BoxConstraints(minWidth: 38),
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          suffixIcon: widget.denetleyici.text.isEmpty
              ? null
              : SimgeDugmesi(
                  simge: LucideIcons.x,
                  ipucu: 'Aramayı temizle',
                  boyut: 28,
                  onPressed: () {
                    widget.denetleyici.clear();
                    ref.read(gorevAramaProvider.notifier).yaz('');
                    setState(() {});
                  },
                ),
        ),
      ),
    );
  }
}

class _Ilerleme extends StatelessWidget {
  const _Ilerleme({required this.biten, required this.toplam});
  final int biten;
  final int toplam;

  @override
  Widget build(BuildContext context) {
    final oran = toplam == 0 ? 0.0 : biten / toplam;
    return Semantics(
      label: 'Bugün: $toplam görevden $biten tamamlandı',
      excludeSemantics: true,
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: oran),
                duration: Hareket.yavas,
                curve: Hareket.egri,
                builder: (_, v, _) => LinearProgressIndicator(
                  value: v,
                  minHeight: 6,
                  backgroundColor: Renk.yuzey2,
                  color: oran >= 1 ? Renk.ikinci : Renk.vurgu,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Text(oran >= 1 ? 'Hepsi bitti!' : '$biten / $toplam tamamlandı', style: Yazi.yardimci.copyWith(color: oran >= 1 ? Renk.ikinci : Renk.soluk)),
        ],
      ),
    );
  }
}

class _TamamlananlarDugmesi extends ConsumerWidget {
  const _TamamlananlarDugmesi({required this.sayi, required this.acik});
  final int sayi;
  final bool acik;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 8),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        button: true,
        expanded: acik,
        label: 'Tamamlananlar, $sayi',
        excludeSemantics: true,
        child: Dokunulabilir(
          onTap: ref.read(tamamlananlarAcikProvider.notifier).degistir,
          builder: (context, uzerinde, _) => AnimatedContainer(
            duration: Hareket.hizli,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: uzerinde ? Renk.yuzey2 : Colors.transparent, borderRadius: BorderRadius.circular(8)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedRotation(
                  turns: acik ? 0.25 : 0,
                  duration: Hareket.orta,
                  child: Icon(LucideIcons.chevronRight, size: 16, color: Renk.soluk),
                ),
                const SizedBox(width: 6),
                Text('Tamamlananlar', style: Yazi.govdeKalin.copyWith(color: Renk.soluk)),
                const SizedBox(width: 8),
                Text('$sayi', style: Yazi.sayi.copyWith(color: Renk.soluk)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _BosDurum extends StatelessWidget {
  const _BosDurum({required this.gorunum, required this.arama, this.kucuk = false});
  final Gorunum gorunum;
  final bool arama;
  final bool kucuk;

  @override
  Widget build(BuildContext context) {
    final (simge, baslik, metin) = arama
        ? (LucideIcons.search, 'Bulunamadı', 'Başlık, not, etiket ve adımlarda arandı.')
        : switch (gorunum.tur) {
            GorunumTuru.bugun => (LucideIcons.sunrise, 'Bugün için görev yok', 'Yukarıya yazıp ekle ya da başka bir listeden Bugünüm\'e ekle.'),
            GorunumTuru.yaklasan => (LucideIcons.calendarDays, 'Önümüzdeki 7 gün boş', 'Son tarihli görevler burada günlere göre görünür.'),
            GorunumTuru.onemli => (LucideIcons.star, 'Önemli görev yok', 'Bir görevin yıldızına bas ya da yazarken !yüksek ekle.'),
            GorunumTuru.planli => (LucideIcons.calendarClock, 'Planlanmış görev yok', 'Son tarihi olan görevler burada toplanır.'),
            GorunumTuru.tamamlanan => (LucideIcons.circleCheckBig, 'Henüz tamamlanan yok', 'Bitirdiğin görevler tarihleriyle burada görünür.'),
            _ => (LucideIcons.listTodo, 'Burada görev yok', 'Yukarıya yazıp Enter\'a bas.'),
          };
    final govde = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(simge, size: kucuk ? 28 : 40, color: Renk.soluk.withValues(alpha: 0.7)),
        const SizedBox(height: 14),
        Text(baslik, style: Yazi.bolumBasligi, textAlign: TextAlign.center),
        const SizedBox(height: 6),
        Text(metin, style: Yazi.yardimci, textAlign: TextAlign.center),
        if (!arama && !kucuk && gorunum.tur != GorunumTuru.tamamlanan) ...[
          const SizedBox(height: 18),
          Text('İpucu: “yarın 15:00 faturayı öde #ev !yüksek” · “her pazartesi spor”', style: Yazi.yardimci.copyWith(color: Renk.ikinci)),
        ],
      ],
    );
    return kucuk ? Padding(padding: const EdgeInsets.symmetric(vertical: 28), child: govde) : Center(child: Padding(padding: const EdgeInsets.all(32), child: govde));
  }
}

// ---------------------------------------------------------------- Hızlı ekleme

class _HizliEkle extends ConsumerStatefulWidget {
  const _HizliEkle({required this.gorunum, required this.listeler, required this.odak, this.liste});
  final Gorunum gorunum;
  final List<GorevListesi> listeler;
  final FocusNode odak;
  final GorevListesi? liste;

  @override
  ConsumerState<_HizliEkle> createState() => _HizliEkleState();
}

class _HizliEkleState extends ConsumerState<_HizliEkle> {
  final _yazi = TextEditingController();
  final _yoksay = <int>{};

  @override
  void initState() {
    super.initState();
    widget.odak.addListener(_yenile);
  }

  @override
  void dispose() {
    widget.odak.removeListener(_yenile);
    _yazi.dispose();
    super.dispose();
  }

  void _yenile() => setState(() {});

  HizliGorev _coz() => HizliEkleme.coz(
    _yazi.text,
    ref.read(simdiProvider),
    listeler: [for (final l in widget.listeler) l.ad],
    yoksay: _yoksay,
  );

  Future<void> _ekle() async {
    final h = _coz();
    if (h.baslik.trim().isEmpty) return;
    final g = widget.gorunum;
    // Etiket görünümündeyken o etiket kendiliğinden eklenir.
    final etiketler = [...h.etiketler, if (g.tur == GorunumTuru.etiket && !h.etiketler.any((e) => e.toLowerCase() == g.etiket!.toLowerCase())) g.etiket!];
    final gorev = HizliGorev(
      baslik: h.baslik,
      tarih: h.tarih,
      saatVar: h.saatVar,
      oncelik: h.oncelik,
      etiketler: etiketler,
      liste: h.liste,
      tekrar: h.tekrar,
    );
    _yazi.clear();
    _yoksay.clear();
    setState(() {});
    widget.odak.requestFocus();
    await ref.read(gorevDeposuProvider).hizliEkle(
      gorev,
      varsayilanListe: g.tur == GorunumTuru.liste ? g.listeId : null,
      bugune: g.tur == GorunumTuru.bugun,
      onemli: g.tur == GorunumTuru.onemli,
    );
  }

  String _cipMetni(Taninan t, HizliGorev h, DateTime simdi) => switch (t.tur) {
    TaninanTuru.tarih || TaninanTuru.saat => h.tarih == null ? t.metin : tarihMetni(h.tarih!, h.saatVar, simdi),
    TaninanTuru.tekrar => h.tekrar?.ad ?? t.metin,
    TaninanTuru.oncelik => 'Öncelik: ${h.oncelik.ad}',
    TaninanTuru.etiket => t.metin,
    TaninanTuru.liste => h.liste ?? t.metin,
  };

  IconData _cipSimgesi(TaninanTuru t) => switch (t) {
    TaninanTuru.tarih => LucideIcons.calendar,
    TaninanTuru.saat => LucideIcons.clock,
    TaninanTuru.tekrar => LucideIcons.repeat,
    TaninanTuru.oncelik => LucideIcons.flag,
    TaninanTuru.etiket => LucideIcons.hash,
    TaninanTuru.liste => LucideIcons.list,
  };

  @override
  Widget build(BuildContext context) {
    final simdi = ref.watch(simdiProvider);
    final h = _coz();
    // Tarih ve saat tek çip: ikisi de tanındıysa yalnız ilki gösterilir.
    final cipler = <Taninan>[];
    for (final t in h.taninanlar) {
      final zaman = t.tur == TaninanTuru.tarih || t.tur == TaninanTuru.saat;
      if (zaman && cipler.any((c) => c.tur == TaninanTuru.tarih || c.tur == TaninanTuru.saat)) continue;
      cipler.add(t);
    }
    final hedef = switch (widget.gorunum.tur) {
      GorunumTuru.liste => widget.liste?.ad,
      GorunumTuru.bugun => 'Bugün',
      _ => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedContainer(
          duration: Hareket.hizli,
          decoration: BoxDecoration(
            color: Renk.yuzey,
            borderRadius: BorderRadius.circular(Olcu.dugmeKosesi + 2),
            border: Border.all(color: widget.odak.hasFocus ? Renk.vurgu : Renk.cizgi, width: widget.odak.hasFocus ? 1.4 : 1),
          ),
          child: Row(
            children: [
              const SizedBox(width: 14),
              Icon(LucideIcons.plus, size: 19, color: Renk.vurgu),
              Expanded(
                child: TextField(
                  controller: _yazi,
                  focusNode: widget.odak,
                  style: Yazi.govde,
                  onChanged: (_) => setState(() {
                    // Yazı değişince yok sayılanların yeri kayabilir: yalnız hâlâ aynı yerde tanınanlar korunur.
                    final yerler = HizliEkleme.coz(_yazi.text, simdi, listeler: [for (final l in widget.listeler) l.ad]).taninanlar.map((t) => t.baslangic).toSet();
                    _yoksay.retainWhere(yerler.contains);
                  }),
                  onSubmitted: (_) => _ekle(),
                  decoration: InputDecoration(
                    hintText: hedef == null ? 'Görev ekle (Ctrl+N)' : 'Görev ekle: $hedef (Ctrl+N)',
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.fromLTRB(12, 15, 12, 15),
                  ),
                ),
              ),
              if (_yazi.text.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Dugme(metin: 'Ekle', onPressed: h.baslik.trim().isEmpty ? null : _ekle),
                ),
            ],
          ),
        ),
        AnimatedSize(
          duration: Hareket.orta,
          curve: Hareket.egri,
          alignment: Alignment.topLeft,
          child: _yazi.text.trim().isEmpty
              ? (widget.odak.hasFocus
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                        child: Text(
                          'Yazarken anlar: yarın, cuma, 25 Aralık, 3 gün sonra, 15:00, her pazartesi, hafta içi, #etiket, !yüksek'
                          '${widget.listeler.isEmpty ? '' : ', @${widget.listeler.first.ad}'}',
                          style: Yazi.yardimci,
                        ),
                      )
                    : const SizedBox(width: double.infinity))
              : Padding(
                  padding: const EdgeInsets.fromLTRB(2, 8, 2, 0),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (final t in cipler)
                        _TaninanCipi(
                          simge: _cipSimgesi(t.tur),
                          metin: _cipMetni(t, h, simdi),
                          kaynak: t.metin,
                          yoksay: () => setState(() => _yoksay.add(t.baslangic)),
                        ),
                      if (h.baslik.trim().isEmpty && cipler.isNotEmpty)
                        Text('Görevin adını da yaz.', style: Yazi.yardimci.copyWith(color: Renk.uyari)),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

/// Hızlı eklemede tanınan parça; × ile yok sayılır ve yazı olarak başlıkta kalır.
class _TaninanCipi extends StatelessWidget {
  const _TaninanCipi({required this.simge, required this.metin, required this.kaynak, required this.yoksay});
  final IconData simge;
  final String metin;
  final String kaynak;
  final VoidCallback yoksay;

  @override
  Widget build(BuildContext context) => BelirerekGel(
    kayma: 4,
    child: Container(
      padding: const EdgeInsets.fromLTRB(10, 4, 4, 4),
      decoration: BoxDecoration(color: Renk.vurgu.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(simge, size: 13, color: Renk.vurgu),
          const SizedBox(width: 6),
          Text(metin, style: Yazi.yardimci.copyWith(color: Renk.vurgu, fontWeight: FontWeight.w600)),
          const SizedBox(width: 2),
          SimgeDugmesi(simge: LucideIcons.x, ipucu: '“$kaynak” yazı olarak kalsın', boyut: 22, onPressed: yoksay),
        ],
      ),
    ),
  );
}
