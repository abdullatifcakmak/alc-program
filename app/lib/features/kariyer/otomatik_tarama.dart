import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'basvurular/gelen_kutusu.dart';
import 'firmalar/firma_tarama.dart';
import 'ilanlar/tarama.dart';
import 'taslaklar/sabah_taslaklari.dart';

/// Açılışta ve açık kaldıkça [otomatikTaramaAraligi]'nda bir: önce ilan kaynakları, sonra firmalar
/// (rehberler ve sırası gelen firma siteleri). Gelen kutusu ayrıca 15 dakikada bir cevaplar için
/// kontrol edilir. Sabah taslakları her taramadan sonra ve 15 dakikada bir denenir; günde bir kez,
/// saat 08.00'den sonra yazılır. main() dinler; testlerde dinlenmediği için çalışmaz.
final otomatikTaramaProvider = Provider<void>((ref) {
  Future<void> tara() async {
    await ref.read(taramaProvider.notifier).tara();
    await ref.read(firmaTaramaProvider.notifier).tara();
    await ref.read(sabahTaslaklariProvider.notifier).calistir();
  }

  void baslat() => unawaited(tara());
  final ilk = Timer(const Duration(seconds: 8), baslat);
  final duzenli = Timer.periodic(otomatikTaramaAraligi, (_) => baslat());

  void gelenKutusu() {
    unawaited(ref.read(gelenKutusuIzleyiciProvider.notifier).kontrolEt(otomatik: true));
    // Program gece açık kaldıysa sabah 08.00'i geçince; tarama sürüyorsa onun bitişini bekler.
    if (!ref.read(taramaProvider).calisiyor) unawaited(ref.read(sabahTaslaklariProvider.notifier).calistir());
  }
  final ilkKontrol = Timer(const Duration(seconds: 30), gelenKutusu);
  final kontrol = Timer.periodic(GelenKutusuIzleyici.aralik, (_) => gelenKutusu());
  ref.onDispose(() {
    ilk.cancel();
    duzenli.cancel();
    ilkKontrol.cancel();
    kontrol.cancel();
  });
});
