import 'package:flutter/material.dart';

import '../core/tema/olculer.dart';
import '../core/tema/renkler.dart';
import '../core/tema/yazi.dart';
import 'hareket.dart';

/// Türkçe büyük harf: "i" → "İ", "ı" → "I" (Dart'ın toUpperCase'i "i"yi "I" yapar).
String trBuyukHarf(String s) => s.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

/// İçerik, genişliği [Olcu.icerikGenisligi]'ne kadar doldurur ve ortalanır.
Widget icerikSiniri(Widget c) => Align(
  alignment: Alignment.topCenter,
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: Olcu.icerikGenisligi),
    child: SizedBox(width: double.infinity, child: c),
  ),
);

/// Sayfaların ortak iskeleti: başlık, açıklama, sağda işlemler ve kaydırılan içerik.
/// İçerik çok geniş ekranda [Olcu.icerikGenisligi]'ni aşmaz.
class SayfaIskeleti extends StatelessWidget {
  const SayfaIskeleti({
    super.key,
    required this.baslik,
    this.aciklama,
    this.islemler = const [],
    this.ustBolum,
    required this.icerik,
    this.altCubuk,
    this.ogeSayisi = 0,
    this.ogeOlustur,
  });

  final String baslik;
  final String? aciklama;
  final List<Widget> islemler;

  /// Başlığın altında, kaymayan bölüm (sekmeler gibi).
  final Widget? ustBolum;
  final List<Widget> icerik;

  /// Sayfanın altına yapışık çubuk ("Kaydet" gibi).
  final Widget? altCubuk;

  /// [icerik]'ten sonra gelen uzun liste (ilanlar gibi): yalnızca ekranda görünenler oluşturulur.
  final int ogeSayisi;
  final IndexedWidgetBuilder? ogeOlustur;

  @override
  Widget build(BuildContext context) {
    Widget ortala(Widget c) => icerikSiniri(c);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Olcu.sayfaYatay, Olcu.sayfaDikey, Olcu.sayfaYatay, 0),
          child: ortala(
            BelirerekGel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(header: true, child: Text(baslik, style: Yazi.sayfaBasligi)),
                            if (aciklama != null) ...[
                              const SizedBox(height: 6),
                              Text(aciklama!, style: Yazi.govde.copyWith(color: Renk.soluk)),
                            ],
                          ],
                        ),
                      ),
                      for (final (i, w) in islemler.indexed) ...[if (i > 0) const SizedBox(width: 10), w],
                    ],
                  ),
                  if (ustBolum != null) ...[const SizedBox(height: 22), ustBolum!],
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(Olcu.sayfaYatay, 24, Olcu.sayfaYatay, Olcu.sayfaDikey + 24),
            itemCount: icerik.length + (ogeOlustur == null ? 0 : ogeSayisi),
            itemBuilder: (context, i) {
              final w = i < icerik.length ? icerik[i] : ogeOlustur!(context, i - icerik.length);
              return ortala(
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : (i > icerik.length ? 12 : Olcu.ogeArasi)),
                  // Uzun listede yalnızca ilk öğeler belirerek gelir; kaydırınca gelenler hemen görünür.
                  child: i < 8 ? BelirerekGel(gecikme: Duration(milliseconds: 40 * i.clamp(0, 6)), child: w) : w,
                ),
              );
            },
          ),
        ),
        ?altCubuk,
      ],
    );
  }
}

/// Başlıklı kart: ayar ve profil bölümleri.
class BolumKarti extends StatelessWidget {
  const BolumKarti({super.key, required this.baslik, this.aciklama, this.sag, required this.child});

  final String baslik;
  final String? aciklama;
  final Widget? sag;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(Olcu.kartIcBosluk),
    decoration: BoxDecoration(
      color: Renk.yuzey,
      borderRadius: BorderRadius.circular(Olcu.kartKosesi),
      border: Border.all(color: Renk.cizgi),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(header: true, child: Text(baslik, style: Yazi.kartBasligi)),
                  if (aciklama != null) ...[const SizedBox(height: 4), Text(aciklama!, style: Yazi.yardimci)],
                ],
              ),
            ),
            ?sag,
          ],
        ),
        const SizedBox(height: 18),
        child,
      ],
    ),
  );
}

/// Ekranın altına kısa bir bilgi yazar; [islem] verilirse yanında düğmesi çıkar ("Geri al").
void bildir(BuildContext context, String mesaj, {(String, VoidCallback)? islem}) =>
    bildirIle(ScaffoldMessenger.of(context), mesaj, islem: islem);

/// [bildir] gibi; bileşen kapanacaksa (silinen görev gibi) ileti alanı önceden alınır.
void bildirIle(ScaffoldMessengerState ileti, String mesaj, {(String, VoidCallback)? islem}) {
  ileti
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(mesaj),
        duration: Duration(seconds: islem == null ? 4 : 6),
        action: islem == null ? null : SnackBarAction(label: islem.$1, textColor: Renk.vurgu, onPressed: islem.$2),
      ),
    );
}
