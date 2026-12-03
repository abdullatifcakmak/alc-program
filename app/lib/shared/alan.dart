import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/tema/olculer.dart';
import '../core/tema/renkler.dart';
import '../core/tema/yazi.dart';
import 'hareket.dart';

/// Başlığı üstünde duran metin alanı.
class MetinAlani extends StatelessWidget {
  const MetinAlani({
    super.key,
    required this.etiket,
    required this.controller,
    this.ipucu,
    this.dogrula,
    this.satir = 1,
    this.yardim,
    this.otomatikOdak = false,
    this.gizli = false,
  });

  final String etiket;
  final TextEditingController controller;
  final String? ipucu;
  final FormFieldValidator<String>? dogrula;

  /// 1'den büyükse çok satırlı alan.
  final int satir;

  /// Alanın altındaki küçük açıklama.
  final String? yardim;
  final bool otomatikOdak;

  /// Şifre gibi: yazılan görünmez.
  final bool gizli;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(etiket, style: Yazi.yardimci.copyWith(fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      TextFormField(
        controller: controller,
        validator: dogrula,
        autofocus: otomatikOdak,
        obscureText: gizli,
        enableSuggestions: !gizli,
        autocorrect: !gizli,
        minLines: satir,
        maxLines: satir == 1 ? 1 : satir + 6,
        style: Yazi.govde,
        decoration: InputDecoration(hintText: ipucu, helperText: yardim, helperStyle: Yazi.yardimci, helperMaxLines: 2),
      ),
    ],
  );
}

/// Açılıp kapanan seçim (ör. çalışma şekli).
class SecimCipi extends StatelessWidget {
  const SecimCipi({super.key, required this.metin, required this.secili, required this.degisti});

  final String metin;
  final bool secili;
  final ValueChanged<bool> degisti;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: secili,
    button: true,
    label: metin,
    excludeSemantics: true,
    child: Dokunulabilir(
      onTap: () => degisti(!secili),
      builder: (context, uzerinde, _) => AnimatedContainer(
        duration: Hareket.hizli,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: secili ? Renk.vurgu.withValues(alpha: 0.16) : (uzerinde ? Renk.yuzey2 : Colors.transparent),
          borderRadius: BorderRadius.circular(Olcu.dugmeKosesi),
          border: Border.all(color: secili ? Renk.vurgu : Renk.alanKenari),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: Hareket.hizli,
              child: secili
                  ? Padding(
                      key: const ValueKey(true),
                      padding: const EdgeInsets.only(right: 6),
                      child: Icon(LucideIcons.check, size: 15, color: Renk.vurgu),
                    )
                  : const SizedBox(key: ValueKey(false)),
            ),
            Text(metin, style: Yazi.govdeKalin.copyWith(color: secili ? Renk.vurgu : Renk.yazi)),
          ],
        ),
      ),
    ),
  );
}

/// Açılır seçim: "Kaynak: Hepsi ▾".
class AcilirSecici<T> extends StatelessWidget {
  const AcilirSecici({super.key, required this.etiket, required this.deger, required this.secenekler, required this.secildi});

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
          PopupMenuItem(
            value: i,
            child: Text(a, style: Yazi.govde.copyWith(fontWeight: a == ad ? FontWeight.w700 : null)),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Olcu.dugmeKosesi),
          border: Border.all(color: Renk.alanKenari),
        ),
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

/// Basit doğrulayıcılar.
abstract final class Dogrula {
  static String? zorunlu(String? s) => (s ?? '').trim().isEmpty ? 'Bu alan boş bırakılamaz.' : null;

  static final _eposta = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? eposta(String? s) {
    final d = (s ?? '').trim();
    if (d.isEmpty) return 'E-posta adresi gerekli.';
    return _eposta.hasMatch(d) ? null : 'Geçerli bir e-posta adresi yaz (ad@ornek.com).';
  }

  static final _adres = RegExp(r'^(https?://)?[^\s/]+\.[^\s]{2,}');

  /// Boş olabilir; doluysa bir web adresi gibi görünmeli.
  static String? adres(String? s) {
    final d = (s ?? '').trim();
    if (d.isEmpty) return null;
    return _adres.hasMatch(d) ? null : 'Geçerli bir adres yaz (ör. github.com/kullanici).';
  }

  /// "github.com/x" → "https://github.com/x"; boşsa boş.
  static String adresiTamamla(String s) {
    final d = s.trim();
    if (d.isEmpty || d.startsWith(RegExp('https?://'))) return d;
    return 'https://$d';
  }
}
