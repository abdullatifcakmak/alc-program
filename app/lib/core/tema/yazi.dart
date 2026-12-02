import 'package:flutter/widgets.dart';

import 'renkler.dart';

/// Yazı rolleri. Başlık Syne, gövde Schibsted Grotesk (alcsoftware.com.tr ile aynı).
abstract final class Yazi {
  static const baslikAilesi = 'Syne';
  static const govdeAilesi = 'SchibstedGrotesk';

  static const _tabular = [FontFeature.tabularFigures()];

  /// Ana sayfa karşılaması gibi büyük vitrin başlığı.
  static TextStyle get vitrin => TextStyle(
    fontFamily: baslikAilesi,
    fontSize: 40,
    fontWeight: FontWeight.w800,
    height: 1.08,
    letterSpacing: -0.6,
    color: Renk.yazi,
  );

  static TextStyle get sayfaBasligi => TextStyle(
    fontFamily: baslikAilesi,
    fontSize: 30,
    fontWeight: FontWeight.w700,
    height: 1.15,
    letterSpacing: -0.3,
    color: Renk.yazi,
  );

  static TextStyle get kartBasligi => TextStyle(
    fontFamily: baslikAilesi,
    fontSize: 19,
    fontWeight: FontWeight.w700,
    height: 1.25,
    color: Renk.yazi,
  );

  static TextStyle get bolumBasligi => TextStyle(
    fontFamily: govdeAilesi,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: Renk.yazi,
  );

  static TextStyle get govde => TextStyle(
    fontFamily: govdeAilesi,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: Renk.yazi,
  );

  static TextStyle get govdeKalin => TextStyle(
    fontFamily: govdeAilesi,
    fontSize: 14.5,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: Renk.yazi,
  );

  static TextStyle get yardimci => TextStyle(
    fontFamily: govdeAilesi,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: Renk.soluk,
  );

  /// Küçük büyük harfli bölüm etiketi ("MODÜLLER").
  static TextStyle get ustEtiket => TextStyle(
    fontFamily: govdeAilesi,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.1,
    color: Renk.soluk,
  );

  static TextStyle get dugme => const TextStyle(
    fontFamily: govdeAilesi,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );

  static TextStyle get sayi => TextStyle(
    fontFamily: baslikAilesi,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    fontFeatures: _tabular,
  );
}
