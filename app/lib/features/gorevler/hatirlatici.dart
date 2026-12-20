import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:window_manager/window_manager.dart';

import '../../core/tema/olculer.dart';
import '../../core/tema/renkler.dart';
import '../../core/tema/yazi.dart';
import '../../core/veritabani/veritabani.dart';
import '../../shared/dugmeler.dart';
import '../../shared/hareket.dart';
import '../../shared/pencere_cubugu.dart';
import 'gorev_bilesenleri.dart';
import 'gorev_durumu.dart';
import 'gorev_islemleri.dart';
import 'veri/gorev_deposu.dart';

/// Hatırlatma zamanı gelmiş, kapatılmamış görevler (en eskisi önce).
List<Gorev> zamaniGelenler(List<Gorev> gorevler, DateTime simdi) =>
    gorevler.where((g) => g.hatirlatma != null && !g.hatirlatildi && !g.tamamlandi && !g.hatirlatma!.isAfter(simdi)).toList()
      ..sort((a, b) => a.hatirlatma!.compareTo(b.hatirlatma!));

/// Yeni hatırlatma gelince: ses ve (küçültülmüşse) pencereyi geri getirme. Testlerde değiştirilir.
final hatirlatmaSinyaliProvider = Provider<Future<void> Function()>((ref) {
  final pencere = ref.watch(ozelPencereCubuguProvider);
  return () async {
    await SystemSound.play(SystemSoundType.alert);
    if (!pencere) return;
    try {
      if (await windowManager.isMinimized()) await windowManager.restore();
      await windowManager.show();
    } on Object {
      // Pencere işlemi olmazsa kart yine de görünür.
    }
  };
});

/// Bütün sayfaların üstünde, sağ altta hatırlatma kartları (bölüm 11). Program açıkken
/// 30 saniyede bir bakar; kapalıyken kaçan hatırlatmalar açılışta görünür.
class Hatirlatici extends ConsumerStatefulWidget {
  const Hatirlatici({super.key});

  static const aralik = Duration(seconds: 30);

  @override
  ConsumerState<Hatirlatici> createState() => _HatirlaticiState();
}

class _HatirlaticiState extends ConsumerState<Hatirlatici> {
  Timer? _zaman;
  final _bildirilen = <int>{};
  bool _hepsi = false;

  @override
  void initState() {
    super.initState();
    _zaman = Timer.periodic(Hatirlatici.aralik, (_) => ref.read(simdiProvider.notifier).tazele());
  }

  @override
  void dispose() {
    _zaman?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gorevler = ref.watch(gorevlerProvider).value ?? const <Gorev>[];
    final simdi = ref.watch(simdiProvider);
    final gelenler = zamaniGelenler(gorevler, simdi);

    // Yeni gelen hatırlatma için bir kez ses.
    final yeni = gelenler.map((g) => g.id).where((id) => !_bildirilen.contains(id)).toList();
    if (yeni.isNotEmpty) {
      _bildirilen.addAll(yeni);
      WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(ref.read(hatirlatmaSinyaliProvider)()));
    }
    _bildirilen.retainWhere((id) => gelenler.any((g) => g.id == id));
    if (gelenler.isEmpty) return const SizedBox.shrink();

    final gosterilen = _hepsi ? gelenler : gelenler.take(3).toList();
    return Positioned(
      right: 20,
      bottom: 20,
      width: 380,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (gelenler.length > 3)
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Dugme(
                  metin: _hepsi ? 'Daha az göster' : '+${gelenler.length - 3} hatırlatma daha',
                  tur: DugmeTuru.ikincil,
                  onPressed: () => setState(() => _hepsi = !_hepsi),
                ),
              ),
            ),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height - 120),
            child: SingleChildScrollView(
              reverse: true,
              child: Column(
                children: [
                  for (final g in gosterilen.reversed)
                    Padding(
                      key: ValueKey(g.id),
                      padding: const EdgeInsets.only(top: 10),
                      child: BelirerekGel(kayma: 16, child: _HatirlatmaKarti(gorev: g, simdi: simdi)),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HatirlatmaKarti extends ConsumerWidget {
  const _HatirlatmaKarti({required this.gorev, required this.simdi});
  final Gorev gorev;
  final DateTime simdi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = gorev;
    final depo = ref.read(gorevDeposuProvider);
    final gecikti = simdi.difference(g.hatirlatma!) > const Duration(minutes: 5);
    return Semantics(
      liveRegion: true,
      label: 'Hatırlatma: ${g.baslik}',
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 12),
          decoration: BoxDecoration(
            color: Renk.yuzey2,
            borderRadius: BorderRadius.circular(Olcu.kartKosesi),
            border: Border.all(color: Renk.vurgu.withValues(alpha: 0.6)),
            boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 24, offset: Offset(0, 8))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(LucideIcons.bellRing, size: 18, color: Renk.vurgu),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(g.baslik, style: Yazi.govdeKalin, maxLines: 3, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        Text(
                          [
                            gecikti ? 'Kaçırıldı: ${tarihMetni(g.hatirlatma!, true, simdi)}' : 'Hatırlatma · ${tarihMetni(g.hatirlatma!, true, simdi)}',
                            if (g.sonTarih != null) 'son tarih ${tarihMetni(g.sonTarih!, g.saatVar, simdi)}',
                          ].join(' · '),
                          style: Yazi.yardimci.copyWith(color: gecikti ? Renk.uyari : Renk.soluk),
                        ),
                      ],
                    ),
                  ),
                  SimgeDugmesi(simge: LucideIcons.x, ipucu: 'Kapat', boyut: 30, onPressed: () => depo.hatirlatildi(g.id)),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  Dugme(
                    metin: 'Tamamla',
                    simge: LucideIcons.check,
                    onPressed: () => GorevIslemleri.tamamla(context, ref, g, true),
                  ),
                  Dugme(metin: '10 dk', tur: DugmeTuru.sade, simge: LucideIcons.alarmClock, onPressed: () => depo.ertele(g.id, const Duration(minutes: 10))),
                  Dugme(metin: '1 saat', tur: DugmeTuru.sade, onPressed: () => depo.ertele(g.id, const Duration(hours: 1))),
                  Dugme(
                    metin: 'Aç',
                    tur: DugmeTuru.sade,
                    onPressed: () {
                      depo.hatirlatildi(g.id);
                      ref.read(seciliGorevProvider.notifier).sec(g.id);
                      context.go('/modul/gorevler?gorunum=tumu');
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
