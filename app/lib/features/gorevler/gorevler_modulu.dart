import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/moduller/alc_modulu.dart';
import 'gorev_durumu.dart';
import 'gorevler_ekrani.dart';
import 'hatirlatici.dart';

/// Görevler (bölüm 11): listeler, Bugün, tarihler, tekrarlar, adımlar ve hatırlatmalar.
final gorevlerModulu = AlcModulu(
  kimlik: 'gorevler',
  ad: 'Görevler',
  aciklama: 'Yapılacaklar: listeler, Bugün planı, son tarih, tekrar, adımlar ve hatırlatma. "Yarın 15:00 faturayı öde #ev" yazman yeter.',
  simge: LucideIcons.listTodo,
  anaEkran: (_) => const GorevlerEkrani(),
  ozet: gorevOzetiProvider,
  katman: (_) => const Hatirlatici(),
);
