import 'package:flutter/material.dart';

import '../core/tema/olculer.dart';
import '../core/tema/yazi.dart';
import 'dugmeler.dart';

/// Onay sorusu; "evet" denirse true.
Future<bool> onayIste(
  BuildContext context, {
  required String baslik,
  required String metin,
  required String onayMetni,
  bool tehlikeli = false,
}) async {
  final sonuc = await showDialog<bool>(
    context: context,
    builder: (context) => Diyalog(
      baslik: baslik,
      genislik: 440,
      icerik: Text(metin, style: Yazi.govde),
      islemler: [
        Dugme(metin: 'Vazgeç', tur: DugmeTuru.sade, onPressed: () => Navigator.pop(context, false)),
        Dugme(
          metin: onayMetni,
          tur: tehlikeli ? DugmeTuru.tehlikeli : DugmeTuru.ana,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    ),
  );
  return sonuc ?? false;
}

/// Uygulamanın diyalog çerçevesi: başlık, kaydırılan içerik, sağda işlemler (solda isteğe bağlı bir işlem).
class Diyalog extends StatelessWidget {
  const Diyalog({
    super.key,
    required this.baslik,
    required this.icerik,
    required this.islemler,
    this.solIslem,
    this.genislik = 560,
  });

  final String baslik;
  final Widget icerik;
  final List<Widget> islemler;
  final Widget? solIslem;
  final double genislik;

  @override
  Widget build(BuildContext context) => Dialog(
    insetPadding: const EdgeInsets.all(32),
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: genislik),
      child: Padding(
        padding: const EdgeInsets.all(Olcu.kartIcBosluk + 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(header: true, child: Text(baslik, style: Yazi.kartBasligi)),
            const SizedBox(height: 16),
            Flexible(child: SingleChildScrollView(child: icerik)),
            const SizedBox(height: 22),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                ?solIslem,
                const SizedBox(width: 8),
                // Düğmeler sığmazsa alt satıra geçer.
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: islemler,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
