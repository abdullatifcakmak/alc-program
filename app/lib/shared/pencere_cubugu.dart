import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:window_manager/window_manager.dart';

import '../core/tema/olculer.dart';
import '../core/tema/renkler.dart';
import '../core/tema/yazi.dart';
import 'hareket.dart';
import 'logo.dart';

/// Windows'ta özel başlık çubuğu açık mı (main() açar; testlerde kapalı).
final ozelPencereCubuguProvider = Provider<bool>((ref) => false);

/// Başlık çubuğu: solda logo ve ad, sağda küçült / büyüt / kapat.
/// Sürükleyince pencere taşınır, çift tıklayınca büyür ya da önceki boyutuna döner.
class PencereCubugu extends StatefulWidget {
  const PencereCubugu({super.key});

  @override
  State<PencereCubugu> createState() => _PencereCubuguState();
}

class _PencereCubuguState extends State<PencereCubugu> with WindowListener {
  bool _buyuk = false;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    windowManager.isMaximized().then((v) {
      if (mounted) setState(() => _buyuk = v);
    }).catchError((_) {});
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  @override
  void onWindowMaximize() => setState(() => _buyuk = true);

  @override
  void onWindowUnmaximize() => setState(() => _buyuk = false);

  Future<void> _buyutKucult() async => _buyuk ? windowManager.unmaximize() : windowManager.maximize();

  @override
  Widget build(BuildContext context) {
    // Material: çubuk sayfaların dışında; yoksa yazıların altında sarı uyarı çizgileri çıkar.
    return Material(
      color: Renk.cubuk,
      child: SizedBox(
        height: Olcu.pencereCubuguYuksekligi,
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onPanStart: (_) => windowManager.startDragging(),
                onDoubleTap: _buyutKucult,
                child: Padding(
                  padding: const EdgeInsets.only(left: 14),
                  child: Row(
                    children: [
                      const AlcLogo(boyut: 20),
                      const SizedBox(width: 10),
                      Text(uygulamaAdi, style: Yazi.ustEtiket.copyWith(color: Renk.yazi, letterSpacing: 0.4, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),
            _PencereDugmesi(simge: LucideIcons.minus, ipucu: 'Küçült', onTap: () => windowManager.minimize()),
            _PencereDugmesi(
              simge: _buyuk ? LucideIcons.copy : LucideIcons.square,
              ipucu: _buyuk ? 'Önceki boyut' : 'Büyüt',
              onTap: _buyutKucult,
              kucukSimge: true,
            ),
            _PencereDugmesi(simge: LucideIcons.x, ipucu: 'Kapat', kapat: true, onTap: () => windowManager.close()),
          ],
        ),
      ),
    );
  }
}

class _PencereDugmesi extends StatelessWidget {
  const _PencereDugmesi({required this.simge, required this.ipucu, required this.onTap, this.kapat = false, this.kucukSimge = false});

  final IconData simge;
  final String ipucu;
  final VoidCallback onTap;
  final bool kapat;
  final bool kucukSimge;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: ipucu,
    child: Dokunulabilir(
      onTap: onTap,
      basincaKucul: false,
      builder: (context, uzerinde, _) => AnimatedContainer(
        duration: Hareket.hizli,
        width: 46,
        height: Olcu.pencereCubuguYuksekligi,
        color: uzerinde ? (kapat ? Renk.uyari.withValues(alpha: 0.18) : Renk.yuzey) : Colors.transparent,
        child: Icon(simge, size: kucukSimge ? 13 : 16, color: uzerinde ? (kapat ? Renk.uyari : Renk.yazi) : Renk.soluk),
      ),
    ),
  );
}

/// main(): pencereyi Windows'un kendi başlık çubuğu olmadan açar.
Future<void> pencereyiHazirla() async {
  await windowManager.ensureInitialized();
  final secenekler = WindowOptions(
    title: uygulamaAdi,
    titleBarStyle: TitleBarStyle.hidden,
    minimumSize: const Size(820, 560),
    backgroundColor: Renk.zemin,
  );
  // Pencere ilk kare çizilince büyütülmüş açılır (windows/runner/flutter_window.cpp).
  await windowManager.waitUntilReadyToShow(secenekler);
}

/// Uygulamanın en dışı: Windows'ta üstte [PencereCubugu], altında sayfalar.
/// Çubuk sayfaların Navigator'ının dışında kaldığı için ipuçları için kendi Overlay'i vardır.
class PencereCercevesi extends ConsumerStatefulWidget {
  const PencereCercevesi({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<PencereCercevesi> createState() => _PencereCercevesiState();
}

class _PencereCercevesiState extends ConsumerState<PencereCercevesi> {
  late final _giris = OverlayEntry(
    builder: (context) => Column(
      children: [
        const PencereCubugu(),
        Expanded(child: widget.child),
      ],
    ),
  );

  @override
  void didUpdateWidget(PencereCercevesi eski) {
    super.didUpdateWidget(eski);
    if (eski.child != widget.child) _giris.markNeedsBuild();
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(ozelPencereCubuguProvider)) return widget.child;
    return Overlay(initialEntries: [_giris]);
  }
}
