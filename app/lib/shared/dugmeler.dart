import 'package:flutter/material.dart';

import '../core/tema/olculer.dart';
import '../core/tema/renkler.dart';
import '../core/tema/yazi.dart';
import 'hareket.dart';

enum DugmeTuru {
  /// Vurgu zeminli: sayfadaki asıl işlem.
  ana,

  /// Kenarlı: ikincil işlem.
  ikincil,

  /// Yalnızca yazı: vazgeç, küçük işlemler.
  sade,

  /// Silme gibi geri alınamaz işlemler (uyarı renginde kenar).
  tehlikeli,
}

class Dugme extends StatelessWidget {
  const Dugme({
    super.key,
    required this.metin,
    required this.onPressed,
    this.simge,
    this.tur = DugmeTuru.ana,
    this.yukleniyor = false,
  });

  final String metin;
  final VoidCallback? onPressed;
  final IconData? simge;
  final DugmeTuru tur;
  final bool yukleniyor;

  @override
  Widget build(BuildContext context) {
    final etkin = onPressed != null && !yukleniyor;
    return Semantics(
      button: true,
      enabled: etkin,
      label: metin,
      excludeSemantics: true,
      child: Dokunulabilir(
        onTap: etkin ? onPressed : null,
        builder: (context, uzerinde, _) {
          final (zemin, yazi, kenar) = switch (tur) {
            DugmeTuru.ana => (uzerinde ? Color.lerp(Renk.vurgu, Renk.yazi, 0.25)! : Renk.vurgu, Renk.vurguUstu, Colors.transparent),
            DugmeTuru.ikincil => (uzerinde ? Renk.yuzey2 : Colors.transparent, Renk.yazi, Renk.alanKenari),
            DugmeTuru.sade => (uzerinde ? Renk.yuzey2 : Colors.transparent, Renk.yazi, Colors.transparent),
            DugmeTuru.tehlikeli => (uzerinde ? Renk.uyari.withValues(alpha: 0.12) : Colors.transparent, Renk.uyari, Renk.uyari.withValues(alpha: 0.6)),
          };
          return AnimatedOpacity(
            duration: Hareket.hizli,
            opacity: etkin || yukleniyor ? 1 : 0.45,
            child: AnimatedContainer(
              duration: Hareket.hizli,
              height: Olcu.dugmeYuksekligi,
              padding: EdgeInsets.symmetric(horizontal: tur == DugmeTuru.sade ? 12 : 18),
              decoration: BoxDecoration(
                color: zemin,
                borderRadius: BorderRadius.circular(Olcu.dugmeKosesi),
                border: Border.all(color: kenar),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (yukleniyor)
                    SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2, color: yazi))
                  else if (simge != null)
                    Icon(simge, size: 17, color: yazi),
                  if (yukleniyor || simge != null) const SizedBox(width: 8),
                  Text(metin, style: Yazi.dugme.copyWith(color: yazi)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Yalnızca simgeli küçük düğme (sil, düzenle); [ipucu] fareyle üzerine gelince görünür.
class SimgeDugmesi extends StatelessWidget {
  const SimgeDugmesi({super.key, required this.simge, required this.ipucu, required this.onPressed, this.boyut = 34});

  final IconData simge;
  final String ipucu;
  final VoidCallback? onPressed;
  final double boyut;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: ipucu,
    child: Semantics(
      button: true,
      label: ipucu,
      excludeSemantics: true,
      child: Dokunulabilir(
        onTap: onPressed,
        builder: (context, uzerinde, _) => AnimatedContainer(
          duration: Hareket.hizli,
          width: boyut,
          height: boyut,
          decoration: BoxDecoration(
            color: uzerinde ? Renk.yuzey2 : Colors.transparent,
            borderRadius: BorderRadius.circular(Olcu.dugmeKosesi - 2),
          ),
          child: Icon(simge, size: 17, color: uzerinde ? Renk.yazi : Renk.soluk),
        ),
      ),
    ),
  );
}
