import 'package:flutter/animation.dart';

/// Ölçüler: ekranlar boşluk ve köşeleri yalnızca buradan alır.
abstract final class Olcu {
  /// Bu genişliğin altında sol menü simgelere küçülür.
  static const darPencereSiniri = 1000.0;

  static const yanMenuGenisligi = 232.0;
  static const darYanMenuGenisligi = 68.0;
  static const pencereCubuguYuksekligi = 38.0;

  static const kartKosesi = 16.0;
  static const kartIcBosluk = 22.0;
  static const dugmeYuksekligi = 40.0;
  static const dugmeKosesi = 10.0;

  static const sayfaDikey = 32.0;
  static const sayfaYatay = 40.0;
  static const ogeArasi = 16.0;

  /// İçeriğin en geniş hali; çok geniş ekranda satırlar uzamasın.
  static const icerikGenisligi = 1120.0;
}

/// Hareket: kısa, yumuşak geçişler; zıplama yok.
abstract final class Hareket {
  static const hizli = Duration(milliseconds: 150);
  static const orta = Duration(milliseconds: 250);
  static const yavas = Duration(milliseconds: 420);
  static const egri = Curves.easeOutCubic;
}
