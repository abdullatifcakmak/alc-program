import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firmalar/firma_tarama.dart';
import 'ilanlar/tarama.dart';

/// Açılışta ve açık kaldıkça [otomatikTaramaAraligi]'nda bir: önce ilan kaynakları, sonra firmalar
/// (rehberler ve sırası gelen firma siteleri). main() dinler; testlerde dinlenmediği için çalışmaz.
final otomatikTaramaProvider = Provider<void>((ref) {
  Future<void> tara() async {
    await ref.read(taramaProvider.notifier).tara();
    await ref.read(firmaTaramaProvider.notifier).tara();
  }

  void baslat() => unawaited(tara());
  final ilk = Timer(const Duration(seconds: 8), baslat);
  final duzenli = Timer.periodic(otomatikTaramaAraligi, (_) => baslat());
  ref.onDispose(() {
    ilk.cancel();
    duzenli.cancel();
  });
});
