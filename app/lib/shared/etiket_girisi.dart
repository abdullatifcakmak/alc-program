import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/tema/olculer.dart';
import '../core/tema/renkler.dart';
import '../core/tema/yazi.dart';
import 'hareket.dart';

/// Etiket listesi girişi: yazıp Enter'a (ya da virgüle) basınca etiket eklenir, × ile silinir.
/// Aynı etiket (büyük/küçük harf farkı gözetmeden) iki kez eklenmez.
class EtiketGirisi extends StatefulWidget {
  const EtiketGirisi({
    super.key,
    required this.etiketler,
    required this.degisti,
    required this.ipucu,
    this.etiket,
  });

  final List<String> etiketler;
  final ValueChanged<List<String>> degisti;
  final String ipucu;

  /// Alanın üstündeki ad (ör. "Hedef roller").
  final String? etiket;

  @override
  State<EtiketGirisi> createState() => _EtiketGirisiState();
}

class _EtiketGirisiState extends State<EtiketGirisi> {
  final _yazi = TextEditingController();
  final _odak = FocusNode();

  @override
  void dispose() {
    _yazi.dispose();
    _odak.dispose();
    super.dispose();
  }

  void _ekle() {
    final yeni = _yazi.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty);
    final liste = [...widget.etiketler];
    for (final y in yeni) {
      if (!liste.any((e) => e.toLowerCase() == y.toLowerCase())) liste.add(y);
    }
    _yazi.clear();
    if (liste.length != widget.etiketler.length) widget.degisti(liste);
    _odak.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.etiket != null) ...[
          Text(widget.etiket!, style: Yazi.yardimci.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
        ],
        Container(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
          decoration: BoxDecoration(
            color: Renk.zemin,
            borderRadius: BorderRadius.circular(Olcu.dugmeKosesi),
            border: Border.all(color: Renk.alanKenari),
          ),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final e in widget.etiketler)
                EtiketCipi(
                  metin: e,
                  silindi: () => widget.degisti([...widget.etiketler]..remove(e)),
                ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 160, maxWidth: 260),
                child: IntrinsicWidth(
                  child: TextField(
                    controller: _yazi,
                    focusNode: _odak,
                    style: Yazi.govde,
                    inputFormatters: [FilteringTextInputFormatter.deny('\n')],
                    onSubmitted: (_) => _ekle(),
                    onChanged: (s) {
                      if (s.contains(',')) _ekle();
                    },
                    onTapOutside: (_) {
                      if (_yazi.text.trim().isNotEmpty) _ekle();
                    },
                    decoration: InputDecoration(
                      hintText: widget.ipucu,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Tek etiket; [silindi] verilirse yanında × çıkar.
class EtiketCipi extends StatelessWidget {
  const EtiketCipi({super.key, required this.metin, this.silindi, this.vurgulu = false});

  final String metin;
  final VoidCallback? silindi;
  final bool vurgulu;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.fromLTRB(10, 5, silindi == null ? 10 : 4, 5),
    decoration: BoxDecoration(
      color: vurgulu ? Renk.ikinci.withValues(alpha: 0.16) : Renk.yuzey2,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(metin, style: Yazi.yardimci.copyWith(color: vurgulu ? Renk.ikinci : Renk.yazi, fontWeight: FontWeight.w500)),
        if (silindi != null) ...[
          const SizedBox(width: 2),
          Semantics(
            button: true,
            label: '$metin etiketini sil',
            excludeSemantics: true,
            child: Dokunulabilir(
              onTap: silindi,
              builder: (context, uzerinde, _) => Padding(
                padding: const EdgeInsets.all(2),
                child: Icon(LucideIcons.x, size: 14, color: uzerinde ? Renk.yazi : Renk.soluk),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}
