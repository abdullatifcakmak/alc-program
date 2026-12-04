import 'package:flutter/widgets.dart';

import '../core/tema/renkler.dart';

const uygulamaAdi = 'ALC Software';
const uygulamaSurumu = '0.7.0';

/// ALC logosu: alcsoftware.com.tr `favicon.svg` ile aynı çizim (64×64 tuval),
/// renkler etkin paletten gelir.
class AlcLogo extends StatelessWidget {
  const AlcLogo({super.key, this.boyut = 32});
  final double boyut;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$uygulamaAdi logosu',
    child: CustomPaint(
      size: Size.square(boyut),
      painter: _LogoCizeri(zemin: Renk.yuzey, kenar: Renk.yazi, vurgu: Renk.vurgu),
    ),
  );
}

class _LogoCizeri extends CustomPainter {
  const _LogoCizeri({required this.zemin, required this.kenar, required this.vurgu});
  final Color zemin;
  final Color kenar;
  final Color vurgu;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64);
    final kutu = RRect.fromRectAndRadius(const Rect.fromLTWH(3, 3, 58, 58), const Radius.circular(14));
    canvas.drawRRect(kutu, Paint()..color = zemin);
    canvas.drawRRect(
      kutu,
      Paint()
        ..color = kenar
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    final cizgi = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeJoin = StrokeJoin.miter;
    // Köşeli parantezler: M22 16H14V48H22  M42 16H50V48H42
    canvas.drawPath(
      Path()
        ..moveTo(22, 16)
        ..lineTo(14, 16)
        ..lineTo(14, 48)
        ..lineTo(22, 48)
        ..moveTo(42, 16)
        ..lineTo(50, 16)
        ..lineTo(50, 48)
        ..lineTo(42, 48),
      cizgi..color = kenar,
    );
    // A: M24 42L32 21L40 42
    canvas.drawPath(
      Path()
        ..moveTo(24, 42)
        ..lineTo(32, 21)
        ..lineTo(40, 42),
      cizgi..color = vurgu,
    );
  }

  @override
  bool shouldRepaint(_LogoCizeri eski) => eski.zemin != zemin || eski.kenar != kenar || eski.vurgu != vurgu;
}
