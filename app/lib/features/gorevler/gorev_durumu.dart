import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/saat.dart';
import '../../core/veritabani/veritabani.dart';
import '../../core/veritabani/veritabani_saglayici.dart';
import 'gorev_kurallari.dart';
import 'veri/gorev_deposu.dart';

/// Görevler için "şimdi": hatırlatıcı 30 saniyede bir tazeler; gece yarısı Bugün kendiliğinden değişir.
class Simdi extends Notifier<DateTime> {
  @override
  DateTime build() => ref.watch(saatProvider)();
  void tazele() => state = ref.read(saatProvider)();
}

final simdiProvider = NotifierProvider<Simdi, DateTime>(Simdi.new);

/// Ayrıntısı açık görev (hatırlatma kartındaki "Aç" da bunu seçer).
class SeciliGorev extends Notifier<int?> {
  @override
  int? build() => null;
  void sec(int? id) => state = id;
}

final seciliGorevProvider = NotifierProvider<SeciliGorev, int?>(SeciliGorev.new);

/// Görevlerde arama yazısı.
class GorevArama extends Notifier<String> {
  @override
  String build() => '';
  void yaz(String s) => state = s;
}

final gorevAramaProvider = NotifierProvider<GorevArama, String>(GorevArama.new);

/// Görünümün altındaki "Tamamlananlar" açık mı.
class TamamlananlarAcik extends Notifier<bool> {
  @override
  bool build() => false;
  void degistir() => state = !state;
}

final tamamlananlarAcikProvider = NotifierProvider<TamamlananlarAcik, bool>(TamamlananlarAcik.new);

/// Sıralama; ayarlarda saklanır.
class GorevSiralamasi extends AsyncNotifier<Siralama> {
  static const anahtar = 'gorev.siralama';

  @override
  Future<Siralama> build() async => Siralama.adindan(await ref.watch(veritabaniProvider).ayarOku(anahtar));

  Future<void> sec(Siralama s) async {
    state = AsyncData(s);
    await ref.read(veritabaniProvider).ayarYaz(anahtar, s.name);
  }
}

final gorevSiralamasiProvider = AsyncNotifierProvider<GorevSiralamasi, Siralama>(GorevSiralamasi.new);

/// Ana sayfa kartındaki özet: "2 gecikmiş · 5 bugün".
final gorevOzetiProvider = Provider<String?>((ref) {
  final gorevler = ref.watch(gorevlerProvider).value;
  if (gorevler == null) return null;
  final simdi = ref.watch(simdiProvider);
  return gorevOzeti(gorevler.where((g) => !g.tamamlandi).toList(), simdi);
});

/// Gecikmiş (bugünden önceki) ve bugünkü açık görevlerin sayısı.
String? gorevOzeti(List<Gorev> acikGorevler, DateTime simdi) {
  var gecikmis = 0, bugun = 0;
  for (final g in acikGorevler) {
    if (g.gecikmis(simdi) && !g.bugunMu(simdi)) {
      gecikmis++;
    } else if (g.bugununMu(simdi)) {
      bugun++;
    }
  }
  final parcalar = [if (gecikmis > 0) '$gecikmis gecikmiş', if (bugun > 0) '$bugun bugün'];
  return parcalar.isEmpty ? null : parcalar.join(' · ');
}
