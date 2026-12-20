import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/gorevler/gorevler_modulu.dart';
import '../../features/kariyer/kariyer_modulu.dart';
import 'alc_modulu.dart';

/// Programdaki modüller; ana sayfada ve sol menüde bu sırayla görünür.
/// Yeni modül = buraya bir satır.
final modullerProvider = Provider<List<AlcModulu>>(
  (ref) => [
    kariyerModulu,
    gorevlerModulu,
  ],
);
