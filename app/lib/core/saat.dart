import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Şimdiki zaman; testlerde sabit bir zaman verilir.
final saatProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Saate göre selamlama.
String selamlama(DateTime t) => switch (t.hour) {
  >= 5 && < 11 => 'Günaydın',
  >= 11 && < 17 => 'İyi günler',
  >= 17 && < 22 => 'İyi akşamlar',
  _ => 'İyi geceler',
};
