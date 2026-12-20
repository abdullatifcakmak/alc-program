import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

/// Modül sözleşmesi (bölüm 3). Kabuk bir modül hakkında yalnızca bunları bilir:
/// ana sayfadaki kart, sol menüdeki satır ve yönlendirme bu nesneden kurulur.
///
/// Yeni modül eklemek: `features/<modul>/` klasörü + `moduller.dart` listesine bir satır.
class AlcModulu {
  const AlcModulu({
    required this.kimlik,
    required this.ad,
    required this.aciklama,
    required this.simge,
    required this.anaEkran,
    this.ayarEkrani,
    this.ozet,
    this.katman,
  });

  /// Adresteki ad: `/modul/<kimlik>`. Küçük harf, boşluksuz.
  final String kimlik;
  final String ad;

  /// Ana sayfa kartındaki kısa açıklama.
  final String aciklama;
  final IconData simge;

  /// Modülün ana ekranı.
  final WidgetBuilder anaEkran;

  /// İsteğe bağlı ayar ekranı; genel Ayarlar sayfasında "Modül ayarları" altında listelenir.
  final WidgetBuilder? ayarEkrani;

  /// İsteğe bağlı kısa özet ("3 yeni ilan"); ana sayfa kartında rozet olarak görünür. Boşsa görünmez.
  final ProviderListenable<String?>? ozet;

  /// İsteğe bağlı: hangi sayfa açık olursa olsun bütün sayfaların üstünde duran parça (hatırlatma
  /// kartları gibi). Kendi yerini kendisi seçer; boşken yer kaplamamalı.
  final WidgetBuilder? katman;

  String get yol => '/modul/$kimlik';
  String get ayarYolu => '/modul/$kimlik/ayarlar';
}
