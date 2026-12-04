import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'basvurular/gelen_kutusu.dart';
import 'firmalar/firma_tarama.dart';
import 'ilanlar/tarama.dart';

/// Açılışta ve açık kaldıkça [otomatikTaramaAraligi]'nda bir: önce ilan kaynakları, sonra firmalar
/// (rehberler ve sırası gelen firma siteleri). Gelen kutusu ayrıca 15 dakikada bir cevaplar için
/// kontrol edilir. main() dinler; testlerde dinlenmediği için çalışmaz.
final otomatikTaramaProvider = Provider<void>((ref) {
  Future<void> tara() async {
    await ref.read(taramaProvider.notifier).tara();
    await ref.read(firmaTaramaProvider.notifier).tara();
  }

  void baslat() => unawaited(tara());
  final ilk = Timer(const Duration(seconds: 8), baslat);
  final duzenli = Timer.periodic(otomatikTaramaAraligi, (_) => baslat());

  void gelenKutusu() => unawaited(ref.read(gelenKutusuIzleyiciProvider.notifier).kontrolEt(otomatik: true));
  final ilkKontrol = Timer(const Duration(seconds: 30), gelenKutusu);
  final kontrol = Timer.periodic(GelenKutusuIzleyici.aralik, (_) => gelenKutusu());
  ref.onDispose(() {
    ilk.cancel();
    duzenli.cancel();
    ilkKontrol.cancel();
    kontrol.cancel();
  });
});
