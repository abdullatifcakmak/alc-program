import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'core/tema/palet_secimi.dart';
import 'core/tema/renkler.dart';
import 'core/tema/tema.dart';
import 'core/veritabani/veritabani_saglayici.dart';
import 'core/yonlendirme/router.dart';
import 'features/kariyer/otomatik_tarama.dart';
import 'shared/logo.dart';
import 'shared/pencere_cubugu.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await turkceyiHazirla();

  final klasor = await getApplicationSupportDirectory();
  await klasor.create(recursive: true);
  final kapsayici = ProviderContainer(
    overrides: [
      veritabaniYoluProvider.overrideWithValue(p.join(klasor.path, 'alc_program.sqlite')),
      ozelPencereCubuguProvider.overrideWithValue(Platform.isWindows),
    ],
  );
  // Palet ilk kareden önce okunur; açılışta yanlış renk görünmez.
  await kapsayici.read(paletProvider.notifier).yukle();
  Renk.palet = kapsayici.read(paletProvider).palet;

  if (Platform.isWindows) await pencereyiHazirla();
  // İlan kaynakları ve firmalar açılışta ve açık kaldıkça 6 saatte bir taranır.
  kapsayici.listen(otomatikTaramaProvider, (_, _) {});
  runApp(UncontrolledProviderScope(container: kapsayici, child: const AlcUygulamasi()));
}

/// Tarihler Türkçe yazılsın ("2 Aralık 2026, Çarşamba").
Future<void> turkceyiHazirla() async {
  Intl.defaultLocale = 'tr_TR';
  await initializeDateFormatting('tr_TR');
}

class AlcUygulamasi extends ConsumerStatefulWidget {
  const AlcUygulamasi({super.key});

  @override
  ConsumerState<AlcUygulamasi> createState() => _AlcUygulamasiState();
}

class _AlcUygulamasiState extends ConsumerState<AlcUygulamasi> {
  PaletAdi? _onceki;

  /// Renkler `Renk` üzerinden okunduğu için palet değişince bütün ağaç yeniden kurulur.
  /// Sabit (const) parçalar kendiliğinden kurulmadığından hepsi işaretlenir; açık sayfa ve
  /// formlardaki yazılar korunur.
  void _hepsiniYenile() {
    void isaretle(Element e) {
      e.markNeedsBuild();
      e.visitChildren(isaretle);
    }

    (context as Element).visitChildren(isaretle);
  }

  @override
  Widget build(BuildContext context) {
    final palet = ref.watch(paletProvider);
    Renk.palet = palet.palet;
    if (_onceki != null && _onceki != palet) WidgetsBinding.instance.addPostFrameCallback((_) => _hepsiniYenile());
    _onceki = palet;

    return MaterialApp.router(
      title: uygulamaAdi,
      debugShowCheckedModeBanner: false,
      theme: uygulamaTemasi(),
      routerConfig: ref.watch(routerProvider),
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => PencereCercevesi(child: child ?? const SizedBox.shrink()),
    );
  }
}
