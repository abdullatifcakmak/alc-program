import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../veritabani/veritabani_saglayici.dart';
import 'renkler.dart';

/// Seçili renk paleti; veritabanındaki `palet` ayarında saklanır (yedekle birlikte taşınır).
class PaletSecimi extends Notifier<PaletAdi> {
  static const ayarAnahtari = 'palet';

  @override
  PaletAdi build() {
    // Yedekten geri yüklenince veritabanı değişir; palet de yeniden okunur.
    ref.watch(veritabaniProvider);
    yukle();
    return PaletAdi.petrol;
  }

  /// main() ilk kareden önce bekler; böylece açılışta yanlış renk görünmez.
  Future<void> yukle() async {
    final db = ref.read(veritabaniProvider);
    final ad = await db.ayarOku(ayarAnahtari);
    if (ref.mounted) state = PaletAdi.adindan(ad);
  }

  Future<void> sec(PaletAdi palet) async {
    state = palet;
    await ref.read(veritabaniProvider).ayarYaz(ayarAnahtari, palet.name);
  }
}

final paletProvider = NotifierProvider<PaletSecimi, PaletAdi>(PaletSecimi.new);
