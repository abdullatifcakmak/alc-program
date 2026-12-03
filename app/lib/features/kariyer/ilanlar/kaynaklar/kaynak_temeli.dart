import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../../../../shared/logo.dart';

/// Kaynaktan okunmuş, henüz kaydedilmemiş ilan.
class HamIlan {
  const HamIlan({
    required this.kaynakIlanId,
    required this.baslik,
    this.firma = '',
    this.konum = '',
    this.calismaSekli = '',
    this.baglanti = '',
    this.aciklama = '',
    this.maas = '',
    this.etiketler = const [],
    this.yayinTarihi,
  });

  final String kaynakIlanId;
  final String baslik;
  final String firma;
  final String konum;

  /// [CalismaSekli] adı ya da boş.
  final String calismaSekli;
  final String baglanti;

  /// Düz metin.
  final String aciklama;
  final String maas;
  final List<String> etiketler;
  final DateTime? yayinTarihi;

  HamIlan copyWith({String? aciklama, String? calismaSekli, String? maas, List<String>? etiketler, DateTime? yayinTarihi}) => HamIlan(
    kaynakIlanId: kaynakIlanId,
    baslik: baslik,
    firma: firma,
    konum: konum,
    calismaSekli: calismaSekli ?? this.calismaSekli,
    baglanti: baglanti,
    aciklama: aciklama ?? this.aciklama,
    maas: maas ?? this.maas,
    etiketler: etiketler ?? this.etiketler,
    yayinTarihi: yayinTarihi ?? this.yayinTarihi,
  );
}

/// Taramada kaynağa verilenler.
class TaramaBaglami {
  TaramaBaglami({required this.istemci, required this.aramaKelimeleri, required this.bilinenIdler, required this.bekle, this.ilerleme});

  final http.Client istemci;

  /// Arama kullanan kaynaklar için (LinkedIn): profildeki hedef roller ve güçlü beceriler.
  final List<String> aramaKelimeleri;

  /// Bu kaynaktan daha önce kaydedilmiş ilan numaraları; ayrıntısı yeniden okunmaz.
  final Set<String> bilinenIdler;

  /// Sayfa istekleri arasında bekleme (testlerde beklemez).
  final Future<void> Function(Duration) bekle;
  final void Function(String)? ilerleme;

  final _rastgele = Random();

  /// Siteyi yormamak için istekler arasında [enAz]–[enCok] arası rastgele bekleme.
  Future<void> nazikBekle({int enAz = 1500, int enCok = 3000}) => bekle(Duration(milliseconds: enAz + _rastgele.nextInt(enCok - enAz)));
}

/// Taranan her yer (ilan kaynağı, firma rehberi): adı, açıklaması ve iki tarama arasındaki en kısa süre.
abstract class TaranabilirKaynak {
  const TaranabilirKaynak();

  /// Veritabanındaki ad (`remotive`); değişmez.
  String get kimlik;

  /// Ekrandaki ad ("Remotive").
  String get ad;

  /// Ayarlar'da görünen kısa açıklama.
  String get aciklama;

  /// İki tarama arasındaki en kısa süre (kaynağın koşulları).
  Duration get enAzAralik;
}

/// Bir ilan kaynağı (bölüm 4.3). Yeni kaynak: bu sınıftan bir tane + kaynak listesine bir satır.
abstract class IlanKaynagi extends TaranabilirKaynak {
  const IlanKaynagi();

  Future<List<HamIlan>> getir(TaramaBaglami b);
}

class KaynakHatasi implements Exception {
  const KaynakHatasi(this.mesaj);
  final String mesaj;

  @override
  String toString() => mesaj;
}

/// İsteklerde programın kendi adı: kaynaklar kimin istediğini görsün.
const kullaniciAjani = 'ALC-Software/$uygulamaSurumu (+https://github.com/abdullatifcakmak/alc-program)';

/// Sayfayı metin olarak indirir; 200 dışı yanıtta [KaynakHatasi].
Future<String> sayfaGetir(http.Client istemci, Uri adres, {Duration zamanAsimi = const Duration(seconds: 30)}) async {
  final http.Response y;
  try {
    y = await istemci.get(adres, headers: {'User-Agent': kullaniciAjani, 'Accept-Language': 'tr,en;q=0.8'}).timeout(zamanAsimi);
  } on Exception catch (e) {
    throw KaynakHatasi('Bağlanılamadı (${adres.host}): $e');
  }
  if (y.statusCode == 403 || y.statusCode == 429) {
    throw KaynakHatasi('${adres.host} isteği reddetti (${y.statusCode}); bir süre sonra yeniden denenecek.');
  }
  if (y.statusCode != 200) throw KaynakHatasi('${adres.host} beklenmeyen yanıt verdi (${y.statusCode}).');
  return utf8.decode(y.bodyBytes, allowMalformed: true);
}

/// Dizi ya da "['a', 'b']" biçiminde gelen etiketleri listeye çevirir.
List<String> etiketListesi(Object? v) {
  if (v is List) return v.map((e) => '$e'.trim()).where((e) => e.isNotEmpty).toList();
  if (v is String && v.trim().isNotEmpty) {
    return v.replaceAll(RegExp(r"[\[\]']"), '').split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }
  return const [];
}

/// "40000" → "40k"; boş ya da 0 ise null.
String? binlik(Object? v) {
  final n = num.tryParse('${v ?? ''}'.replaceAll(RegExp(r'[^0-9.]'), ''));
  if (n == null || n <= 0) return null;
  return n >= 1000 ? '${(n / 1000).round()}k' : '${n.round()}';
}

/// "$40k–$50k / yıl" gibi maaş metni.
String maasMetni(Object? enAz, Object? enCok, {String para = r'$', String donem = 'yıl'}) {
  final a = binlik(enAz), b = binlik(enCok);
  if (a == null && b == null) return '';
  final aralik = a != null && b != null && a != b ? '$para$a–$para$b' : '$para${a ?? b}';
  return '$aralik / $donem';
}

/// ISO tarih; okunamazsa null.
DateTime? isoTarih(Object? v) => v == null ? null : DateTime.tryParse('$v'.replaceFirst(' ', 'T'));
