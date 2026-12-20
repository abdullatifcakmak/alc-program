import 'package:flutter/painting.dart';

/// Paletler (docs/PROJE_BRIFI.md bölüm 7). Değerler alcsoftware.com.tr `assets/css/temel.css`
/// ile birebir aynıdır; birini değiştirirken siteyle karşılaştırın.
enum PaletAdi {
  petrol('Petrol'),
  murdum('Mürdüm'),
  gece('Gece');

  const PaletAdi(this.ad);
  final String ad;

  Palet get palet => switch (this) {
    PaletAdi.petrol => petrolPaleti,
    PaletAdi.murdum => murdumPaleti,
    PaletAdi.gece => gecePaleti,
  };

  static PaletAdi adindan(String? ad) => PaletAdi.values.where((p) => p.name == ad).firstOrNull ?? PaletAdi.petrol;
}

class Palet {
  const Palet({
    required this.zemin,
    required this.yuzey,
    required this.yuzey2,
    required this.yazi,
    required this.soluk,
    required this.vurgu,
    required this.vurguUstu,
    required this.ikinci,
    required this.cizgi,
  });

  /// Sayfa zemini (`--zemin`).
  final Color zemin;

  /// Kartlar ve paneller (`--yuzey`).
  final Color yuzey;

  /// Kartın içindeki ikinci katman, üzerine gelme (`--yuzey-2`).
  final Color yuzey2;

  /// Ana yazı (`--yazi`).
  final Color yazi;

  /// İkincil yazı (`--soluk`).
  final Color soluk;

  /// Ana vurgu: seçili menü, ana düğme (`--vurgu`).
  final Color vurgu;

  /// Vurgu zemininin üstündeki yazı (`--vurgu-ustu`).
  final Color vurguUstu;

  /// İkinci vurgu: rozetler, başarılı durum (`--ikinci`).
  final Color ikinci;

  /// İnce çizgiler ve kenarlar (`--cizgi`).
  final Color cizgi;
}

const petrolPaleti = Palet(
  zemin: Color(0xFF0D2B2F),
  yuzey: Color(0xFF123A3F),
  yuzey2: Color(0xFF184A50),
  yazi: Color(0xFFF1ECE2),
  soluk: Color(0xFFA3BDB9),
  vurgu: Color(0xFFC3B5FF),
  vurguUstu: Color(0xFF0D2B2F),
  ikinci: Color(0xFF9FD3C7),
  cizgi: Color(0x21F1ECE2), // rgba(241, 236, 226, 0.13)
);

const murdumPaleti = Palet(
  zemin: Color(0xFF24121F),
  yuzey: Color(0xFF301A2B),
  yuzey2: Color(0xFF3D2337),
  yazi: Color(0xFFF3ECE6),
  soluk: Color(0xFFC3ADBB),
  vurgu: Color(0xFFB9E3A8),
  vurguUstu: Color(0xFF24121F),
  ikinci: Color(0xFFF2B8A0),
  cizgi: Color(0x21F3ECE6),
);

const gecePaleti = Palet(
  zemin: Color(0xFF0F1A33),
  yuzey: Color(0xFF16244A),
  yuzey2: Color(0xFF1E2F5C),
  yazi: Color(0xFFEEF0F7),
  soluk: Color(0xFFA3AECB),
  vurgu: Color(0xFFFFB59A),
  vurguUstu: Color(0xFF0F1A33),
  ikinci: Color(0xFF9EC5FF),
  cizgi: Color(0x21EEF0F7),
);

/// Ekranlar renkleri yalnızca buradan okur (bölüm 7: ekranlarda sabit renk yok).
/// Etkin palet uygulama kökünde ayarlanır; palet değişince bütün ağaç yeniden kurulur.
abstract final class Renk {
  static Palet palet = petrolPaleti;

  static Color get zemin => palet.zemin;
  static Color get yuzey => palet.yuzey;
  static Color get yuzey2 => palet.yuzey2;
  static Color get yazi => palet.yazi;
  static Color get soluk => palet.soluk;
  static Color get vurgu => palet.vurgu;
  static Color get vurguUstu => palet.vurguUstu;
  static Color get ikinci => palet.ikinci;
  static Color get cizgi => palet.cizgi;

  /// Başlık çubuğu: zeminden bir ton koyu, sayfadan ayrılsın.
  static Color get cubuk => Color.lerp(palet.zemin, const Color(0xFF000000), 0.28)!;

  /// Alan kenarı: çizgiden biraz belirgin.
  static Color get alanKenari => palet.yazi.withValues(alpha: 0.22);

  /// Uyarı ve form hatası. Sitede kırmızı yok; üç koyu zeminde de okunan sıcak sarı.
  static const uyari = Color(0xFFF0C674);

  /// Görev listelerinin renkleri: önce paletin vurguları, sonra üç koyu zeminde de okunan açık tonlar.
  static List<Color> get listeRenkleri => [
    palet.vurgu,
    palet.ikinci,
    uyari,
    const Color(0xFF8FD3FF),
    const Color(0xFFFF9FB2),
    const Color(0xFFB8E986),
    const Color(0xFFFFC48A),
    const Color(0xFFD6B4FC),
  ];

  static Color listeRengi(int i) => listeRenkleri[i.abs() % listeRenkleri.length];

  /// Görev önceliği: 3 yüksek, 2 orta, 1 düşük, 0 yok.
  static Color oncelikRengi(int o) => switch (o) {
    3 => uyari,
    2 => palet.vurgu,
    1 => palet.ikinci,
    _ => palet.soluk,
  };
}
