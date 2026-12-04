import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/moduller/alc_modulu.dart';
import 'basvurular/gelen_kutusu.dart';
import 'ilanlar/ilan_listesi.dart';
import 'kariyer_ekrani.dart';
import 'kariyer_ayarlari.dart';

/// Kariyer Masası (bölüm 4): ilan bul, başvuru maili hazırla, onayla gönder, takip et.
final kariyerModulu = AlcModulu(
  kimlik: 'kariyer',
  ad: 'Kariyer Masası',
  aciklama: 'İş ilanlarını ve firmaları bulur, başvuru maillerini hazırlar, onaylarsan CV ekiyle gönderir ve takip eder.',
  simge: LucideIcons.briefcase,
  anaEkran: (_) => const KariyerEkrani(),
  ayarEkrani: (_) => const KariyerAyarlari(),
  ozet: kariyerOzetiProvider,
);

/// Ana sayfadaki kartta: "2 yeni cevap · 12 yeni ilan".
final kariyerOzetiProvider = Provider<String?>((ref) => kariyerOzeti(ref.watch(yeniCevaplarProvider).length, ref.watch(yeniIlanOzetiProvider)));
