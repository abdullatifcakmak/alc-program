import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/tema/renkler.dart';
import '../../../core/tema/yazi.dart';
import '../../../core/veritabani/veritabani.dart';
import '../../../shared/diyaloglar.dart';
import '../../../shared/dugmeler.dart';
import '../../../shared/masaustu.dart';
import '../../../shared/sayfa.dart';
import '../veri/kariyer_tablolari.dart';
import 'gelen_kutusu.dart';
import 'gonderim_ayarlari.dart';

/// Gmail'de bu maili açan adres (hesap seçili gelsin diye `authuser` ile). Kimliği olmayan mailde null.
String? gmailAdresi(String hesap, String mesajKimligi) {
  if (mesajKimligi.isEmpty || mesajKimligi.startsWith('uid:')) return null;
  final kimlik = mesajKimligi.replaceAll(RegExp(r'^<|>$'), '');
  return 'https://mail.google.com/mail/?authuser=${Uri.encodeComponent(hesap)}#search/rfc822msgid%3A${Uri.encodeComponent(kimlik)}';
}

/// "Gelen kutusu 14:05'te kontrol edildi" ve "Şimdi kontrol et". Gmail ayarlı değilse görünmez.
class GelenKutusuCubugu extends ConsumerWidget {
  const GelenKutusuCubugu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(gonderimAyarlariProvider).value;
    if (a == null || !a.hazir) return const SizedBox.shrink();
    final d = ref.watch(gelenKutusuIzleyiciProvider);
    final String metin;
    if (d.kontrolEdiliyor) {
      metin = 'Gelen kutusu kontrol ediliyor…';
    } else if (d.hata.isNotEmpty) {
      metin = d.hata;
    } else if (d.sonKontrol == null) {
      metin = 'Gelen kutusu henüz kontrol edilmedi.';
    } else {
      final saat = DateFormat('d MMM HH:mm', 'tr').format(d.sonKontrol!);
      metin = [
        'Gelen kutusu $saat\'te kontrol edildi',
        if (d.sonBulunan > 0) '${d.sonBulunan} yeni cevap',
        if (!a.gelenKutusunuIzle) 'otomatik kontrol kapalı',
      ].join(' · ');
    }
    return Row(
      children: [
        if (d.kontrolEdiliyor)
          SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Renk.vurgu))
        else
          Icon(d.hata.isNotEmpty ? LucideIcons.triangleAlert : LucideIcons.inbox, size: 15, color: d.hata.isNotEmpty ? Renk.uyari : Renk.soluk),
        const SizedBox(width: 8),
        Expanded(child: Text(metin, style: Yazi.yardimci.copyWith(color: d.hata.isNotEmpty ? Renk.uyari : Renk.soluk))),
        Dugme(
          metin: 'Şimdi kontrol et',
          simge: LucideIcons.refreshCw,
          tur: DugmeTuru.sade,
          yukleniyor: d.kontrolEdiliyor,
          onPressed: () async {
            final n = await ref.read(gelenKutusuIzleyiciProvider.notifier).kontrolEt();
            if (!context.mounted || n == null) return;
            bildir(context, n == 0 ? 'Yeni cevap yok.' : '$n yeni cevap bulundu.');
          },
        ),
      ],
    );
  }
}

/// Başvuruya gelen bir cevap: kimden, ne zaman, konu, neden bu başvuruya bağlandığı.
class CevapSatiri extends ConsumerWidget {
  const CevapSatiri({super.key, required this.c, this.ac});
  final Cevap c;

  /// Verilirse satıra dokununca (Özet'te başvuruyu açar).
  final VoidCallback? ac;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hesap = ref.watch(gonderimAyarlariProvider).value?.eposta ?? '';
    final adres = gmailAdresi(hesap, c.mesajKimligi);
    final kimden = c.kimdenAdi.isEmpty ? c.kimden : '${c.kimdenAdi} <${c.kimden}>';
    final icerik = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(LucideIcons.mailOpen, size: 16, color: c.goruldu ? Renk.soluk : Renk.ikinci),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(c.konu.isEmpty ? '(konusuz)' : c.konu, style: Yazi.govdeKalin, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(
                '$kimden · ${DateFormat('d MMM HH:mm', 'tr').format(c.tarih)} · ${CevapEslesmesi.adindan(c.eslesme).ad}',
                style: Yazi.yardimci,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (!c.goruldu) ...[
          const SizedBox(width: 8),
          Text('Yeni', style: Yazi.yardimci.copyWith(color: Renk.ikinci, fontWeight: FontWeight.w700)),
        ],
        if (adres != null)
          SimgeDugmesi(simge: LucideIcons.externalLink, ipucu: 'Gmail\'de aç', boyut: 28, onPressed: () => ref.read(masaustuProvider).ac(adres)),
        if (ac == null)
          SimgeDugmesi(
            simge: LucideIcons.unlink,
            ipucu: 'Bu başvuruya ait değil',
            boyut: 28,
            onPressed: () async {
              final evet = await onayIste(
                context,
                baslik: 'Cevap bu başvurudan ayrılsın mı?',
                metin: '"${c.konu}" bu başvurunun cevabı sayılmaz. Durumu bu cevap değiştirdiyse "Gönderildi"ye döner.',
                onayMetni: 'Ayır',
              );
              if (evet) await ref.read(gelenKutusuIzleyiciProvider.notifier).yanlisEslesme(c);
            },
          ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ac == null ? icerik : InkWell(onTap: ac, borderRadius: BorderRadius.circular(8), child: icerik),
    );
  }
}
