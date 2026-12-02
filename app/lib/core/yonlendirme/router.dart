import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/ana_sayfa/ana_sayfa.dart';
import '../../features/ayarlar/ayarlar_sayfasi.dart';
import '../../features/kabuk/kabuk.dart';
import '../../shared/dugmeler.dart';
import '../../shared/sayfa.dart';
import '../moduller/alc_modulu.dart';
import '../moduller/moduller.dart';

/// Adresler: `/` ana sayfa, `/ayarlar`, `/modul/<kimlik>`, `/modul/<kimlik>/ayarlar`.
final routerProvider = Provider<GoRouter>((ref) {
  final moduller = ref.watch(modullerProvider);
  AlcModulu? bul(GoRouterState s) => moduller.where((m) => m.kimlik == s.pathParameters['kimlik']).firstOrNull;

  Page<void> sayfa(GoRouterState s, Widget w) => NoTransitionPage(key: s.pageKey, child: w);

  return GoRouter(
    initialLocation: '/',
    routes: [
      ShellRoute(
        builder: (context, s, child) => Kabuk(konum: s.uri.path, child: child),
        routes: [
          GoRoute(path: '/', pageBuilder: (c, s) => sayfa(s, const AnaSayfa())),
          GoRoute(path: '/ayarlar', pageBuilder: (c, s) => sayfa(s, const AyarlarSayfasi())),
          GoRoute(
            path: '/modul/:kimlik',
            pageBuilder: (c, s) {
              final m = bul(s);
              return sayfa(s, m == null ? const BulunamadiSayfasi() : Builder(builder: m.anaEkran));
            },
            routes: [
              GoRoute(
                path: 'ayarlar',
                pageBuilder: (c, s) {
                  final m = bul(s);
                  if (m?.ayarEkrani == null) return sayfa(s, const BulunamadiSayfasi());
                  return sayfa(s, SayfaIskeleti(baslik: '${m!.ad} ayarları', icerik: [Builder(builder: m.ayarEkrani!)]));
                },
              ),
            ],
          ),
        ],
      ),
    ],
    errorPageBuilder: (c, s) => sayfa(s, Kabuk(konum: s.uri.path, child: const BulunamadiSayfasi())),
  );
});

class BulunamadiSayfasi extends StatelessWidget {
  const BulunamadiSayfasi({super.key});

  @override
  Widget build(BuildContext context) => SayfaIskeleti(
    baslik: 'Sayfa bulunamadı',
    aciklama: 'Aradığın sayfa ya da modül yok.',
    icerik: [
      Align(
        alignment: Alignment.centerLeft,
        child: Dugme(metin: 'Ana sayfaya dön', onPressed: () => context.go('/')),
      ),
    ],
  );
}
