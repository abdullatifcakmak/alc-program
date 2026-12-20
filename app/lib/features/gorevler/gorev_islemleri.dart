import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/saat.dart';
import '../../core/veritabani/veritabani.dart';
import '../../shared/sayfa.dart';
import 'gorev_bilesenleri.dart';
import 'gorev_durumu.dart';
import 'veri/gorev_deposu.dart';

/// Ekranlarda ortak görev işlemleri: bildirim ve "Geri al" ile.
abstract final class GorevIslemleri {
  /// Tamamlar ya da geri alır; tamamlanınca "Geri al" çıkar, tekrarlıysa sonraki tarih yazılır.
  static Future<void> tamamla(BuildContext context, WidgetRef ref, Gorev g, bool tamam) async {
    final ileti = ScaffoldMessenger.of(context);
    final depo = ref.read(gorevDeposuProvider);
    final yeniId = await depo.tamamla(g.id, tamam);
    if (!tamam) return;
    final yeni = yeniId == null ? null : await depo.bul(yeniId);
    final simdi = ref.read(saatProvider)();
    final ek = yeni?.sonTarih == null ? '' : ' · sonraki: ${tarihMetni(yeni!.sonTarih!, yeni.saatVar, simdi)}';
    bildirIle(ileti, '“${g.baslik}” tamamlandı$ek', islem: ('Geri al', () => depo.tamamla(g.id, false)));
  }

  /// Siler; "Geri al" ile adımlarıyla birlikte geri gelir.
  static Future<void> sil(BuildContext context, WidgetRef ref, Gorev g) async {
    final ileti = ScaffoldMessenger.of(context);
    final depo = ref.read(gorevDeposuProvider);
    if (ref.read(seciliGorevProvider) == g.id) ref.read(seciliGorevProvider.notifier).sec(null);
    final silinen = await depo.gorevSil(g.id);
    if (silinen == null) return;
    bildirIle(ileti, '“${g.baslik}” silindi.', islem: ('Geri al', () => depo.geriYukle(silinen)));
  }
}
