import 'package:flutter/widgets.dart';

import '../core/tema/olculer.dart';

/// Ekrana ilk girişte hafifçe aşağıdan kayarak belirir; listelerde [gecikme] ile sırayla gelir.
class BelirerekGel extends StatefulWidget {
  const BelirerekGel({super.key, required this.child, this.gecikme = Duration.zero, this.kayma = 10});

  final Widget child;
  final Duration gecikme;
  final double kayma;

  @override
  State<BelirerekGel> createState() => _BelirerekGelState();
}

class _BelirerekGelState extends State<BelirerekGel> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: widget.gecikme + Hareket.yavas);
  late final _a = CurvedAnimation(
    parent: _c,
    curve: Interval(widget.gecikme.inMicroseconds / _c.duration!.inMicroseconds, 1, curve: Hareket.egri),
  );

  @override
  void initState() {
    super.initState();
    _c.forward();
  }

  @override
  void dispose() {
    _a.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _a,
    child: widget.child,
    builder: (context, child) => Opacity(
      opacity: _a.value,
      child: Transform.translate(offset: Offset(0, (1 - _a.value) * widget.kayma), child: child),
    ),
  );
}

/// Fare üzerinde mi, basılı mı: tıklanabilir her bileşenin tepki vermesi için ortak yapı taşı.
class Dokunulabilir extends StatefulWidget {
  const Dokunulabilir({super.key, required this.builder, this.onTap, this.basincaKucul = true});

  final Widget Function(BuildContext context, bool uzerinde, bool basili) builder;
  final VoidCallback? onTap;
  final bool basincaKucul;

  @override
  State<Dokunulabilir> createState() => _DokunulabilirState();
}

class _DokunulabilirState extends State<Dokunulabilir> {
  bool _uzerinde = false;
  bool _basili = false;

  @override
  Widget build(BuildContext context) {
    final etkin = widget.onTap != null;
    Widget icerik = widget.builder(context, etkin && _uzerinde, etkin && _basili);
    if (widget.basincaKucul) {
      icerik = AnimatedScale(scale: etkin && _basili ? 0.98 : 1, duration: Hareket.hizli, child: icerik);
    }
    return MouseRegion(
      cursor: etkin ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _uzerinde = true),
      onExit: (_) => setState(() {
        _uzerinde = false;
        _basili = false;
      }),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: etkin ? (_) => setState(() => _basili = true) : null,
        onTapUp: etkin ? (_) => setState(() => _basili = false) : null,
        onTapCancel: etkin ? () => setState(() => _basili = false) : null,
        onTap: widget.onTap,
        child: icerik,
      ),
    );
  }
}
