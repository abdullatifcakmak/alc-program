import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/moduller/moduller.dart';
import '../../core/saat.dart';
import '../../core/tema/olculer.dart';
import '../../core/tema/palet_secimi.dart';
import '../../core/tema/renkler.dart';
import '../../core/tema/yazi.dart';
import '../../core/veritabani/veritabani_saglayici.dart';
import '../../core/yedek/yedek.dart';
import '../../shared/diyaloglar.dart';
import '../../shared/dugmeler.dart';
import '../../shared/hareket.dart';
import '../../shared/logo.dart';
import '../../shared/masaustu.dart';
import '../../shared/sayfa.dart';

/// Genel ayarlar (bölüm 3): renk paleti, yedek, modül ayarları, hakkında.
class AyarlarSayfasi extends ConsumerWidget {
  const AyarlarSayfasi({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moduller = ref.watch(modullerProvider).where((m) => m.ayarEkrani != null).toList();
    return SayfaIskeleti(
      baslik: 'Ayarlar',
      aciklama: 'Görünüm, veriler ve modüllerin ayarları.',
      icerik: [
        const _PaletBolumu(),
        const _YedekBolumu(),
        if (moduller.isNotEmpty)
          BolumKarti(
            baslik: 'Modül ayarları',
            child: Column(
              children: [
                for (final m in moduller)
                  _GecisSatiri(simge: m.simge, ad: '${m.ad} ayarları', onTap: () => context.go(m.ayarYolu)),
              ],
            ),
          ),
        const _Hakkinda(),
      ],
    );
  }
}

class _PaletBolumu extends ConsumerWidget {
  const _PaletBolumu();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final secili = ref.watch(paletProvider);
    return BolumKarti(
      baslik: 'Renk paleti',
      aciklama: 'alcsoftware.com.tr ile aynı üç palet.',
      child: Wrap(
        spacing: 14,
        runSpacing: 14,
        children: [
          for (final p in PaletAdi.values)
            _PaletKarti(palet: p, secili: p == secili, onTap: () => ref.read(paletProvider.notifier).sec(p)),
        ],
      ),
    );
  }
}

class _PaletKarti extends StatelessWidget {
  const _PaletKarti({required this.palet, required this.secili, required this.onTap});

  final PaletAdi palet;
  final bool secili;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = palet.palet;
    return Semantics(
      button: true,
      selected: secili,
      label: '${palet.ad} paleti',
      excludeSemantics: true,
      child: Dokunulabilir(
        onTap: onTap,
        builder: (context, uzerinde, _) => AnimatedContainer(
          duration: Hareket.orta,
          width: 200,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Renk.zemin,
            borderRadius: BorderRadius.circular(Olcu.kartKosesi - 2),
            border: Border.all(
              color: secili ? Renk.vurgu : (uzerinde ? Renk.alanKenari : Renk.cizgi),
              width: secili ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Küçük önizleme: paletin kendi renkleriyle bir sayfa ve kart.
              Container(
                height: 84,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: r.zemin, borderRadius: BorderRadius.circular(10)),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: r.yuzey,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: r.cizgi),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(width: 70, height: 7, decoration: BoxDecoration(color: r.yazi, borderRadius: BorderRadius.circular(4))),
                      const SizedBox(height: 6),
                      Container(width: 46, height: 5, decoration: BoxDecoration(color: r.soluk, borderRadius: BorderRadius.circular(4))),
                      const Spacer(),
                      Row(
                        children: [
                          Container(width: 34, height: 10, decoration: BoxDecoration(color: r.vurgu, borderRadius: BorderRadius.circular(4))),
                          const SizedBox(width: 6),
                          Container(width: 10, height: 10, decoration: BoxDecoration(color: r.ikinci, shape: BoxShape.circle)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: Text(palet.ad, style: Yazi.govdeKalin)),
                  if (secili) Icon(LucideIcons.check, size: 17, color: Renk.vurgu),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _YedekBolumu extends ConsumerStatefulWidget {
  const _YedekBolumu();

  @override
  ConsumerState<_YedekBolumu> createState() => _YedekBolumuState();
}

class _YedekBolumuState extends ConsumerState<_YedekBolumu> {
  bool _aliniyor = false;
  bool _yukleniyor = false;

  static const _tur = 'ALC Software yedeği';
  static const _uzantilar = ['sqlite', 'db'];

  Future<void> _yedekAl() async {
    final hedef = await ref.read(masaustuProvider).kaydetmeYeriSor(
      oneriAd: YedekServisi.oneriAdi(ref.read(saatProvider)()),
      turAdi: _tur,
      uzantilar: _uzantilar,
    );
    if (hedef == null || !mounted) return;
    setState(() => _aliniyor = true);
    try {
      await ref.read(yedekServisiProvider).yedekAl(hedef);
      if (mounted) bildir(context, 'Yedek kaydedildi: $hedef');
    } on YedekHatasi catch (e) {
      if (mounted) bildir(context, e.mesaj);
    } finally {
      if (mounted) setState(() => _aliniyor = false);
    }
  }

  Future<void> _geriYukle() async {
    final kaynak = await ref.read(masaustuProvider).dosyaSec(turAdi: _tur, uzantilar: _uzantilar);
    if (kaynak == null || !mounted) return;
    final hata = YedekServisi.yedegiDenetle(kaynak);
    if (hata != null) {
      bildir(context, hata);
      return;
    }
    final onay = await onayIste(
      context,
      baslik: 'Yedekten geri yüklensin mi?',
      metin:
          'Programdaki bütün veriler seçtiğin yedektekilerle değişecek. Şu anki veriler önce '
          '"${YedekServisi.oncekiDosyaAdi}" adıyla veritabanının yanına kaydedilir.',
      onayMetni: 'Geri yükle',
      tehlikeli: true,
    );
    if (!onay || !mounted) return;
    setState(() => _yukleniyor = true);
    try {
      await ref.read(yedekServisiProvider).geriYukle(kaynak);
      if (mounted) bildir(context, 'Yedek geri yüklendi.');
    } on YedekHatasi catch (e) {
      if (mounted) bildir(context, e.mesaj);
    } finally {
      if (mounted) setState(() => _yukleniyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final yol = ref.watch(veritabaniYoluProvider);
    final mesgul = _aliniyor || _yukleniyor;
    return BolumKarti(
      baslik: 'Veriler ve yedek',
      aciklama: 'Bütün veriler bu bilgisayarda tek bir dosyada tutulur; internete gönderilmez.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (yol != null) ...[
            Text('Veritabanı dosyası', style: Yazi.yardimci.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            SelectableText(yol, style: Yazi.yardimci.copyWith(color: Renk.yazi)),
            const SizedBox(height: 16),
          ],
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              Dugme(metin: 'Yedek al', simge: LucideIcons.download, yukleniyor: _aliniyor, onPressed: mesgul ? null : _yedekAl),
              Dugme(
                metin: 'Yedekten geri yükle',
                simge: LucideIcons.upload,
                tur: DugmeTuru.ikincil,
                yukleniyor: _yukleniyor,
                onPressed: mesgul ? null : _geriYukle,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GecisSatiri extends StatelessWidget {
  const _GecisSatiri({required this.simge, required this.ad, required this.onTap});

  final IconData simge;
  final String ad;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: ad,
    excludeSemantics: true,
    child: Dokunulabilir(
      onTap: onTap,
      basincaKucul: false,
      builder: (context, uzerinde, _) => AnimatedContainer(
        duration: Hareket.hizli,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: uzerinde ? Renk.yuzey2 : Colors.transparent,
          borderRadius: BorderRadius.circular(Olcu.dugmeKosesi),
        ),
        child: Row(
          children: [
            Icon(simge, size: 18, color: Renk.vurgu),
            const SizedBox(width: 12),
            Expanded(child: Text(ad, style: Yazi.govdeKalin)),
            Icon(LucideIcons.chevronRight, size: 17, color: Renk.soluk),
          ],
        ),
      ),
    ),
  );
}

class _Hakkinda extends ConsumerWidget {
  const _Hakkinda();

  @override
  Widget build(BuildContext context, WidgetRef ref) => BolumKarti(
    baslik: 'Hakkında',
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AlcLogo(boyut: 52),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(uygulamaAdi, style: Yazi.bolumBasligi),
              Text('Sürüm $uygulamaSurumu', style: Yazi.yardimci),
              const SizedBox(height: 10),
              Text('Abdullatif Çakmak tarafından kendi işleri için geliştirildi.', style: Yazi.govde),
              const SizedBox(height: 4),
              Text(
                'Yazı tipleri: Syne ve Schibsted Grotesk (SIL Open Font License). Simgeler: Lucide (ISC).',
                style: Yazi.yardimci,
              ),
              const SizedBox(height: 12),
              Dugme(
                metin: 'alcsoftware.com.tr',
                simge: LucideIcons.externalLink,
                tur: DugmeTuru.ikincil,
                onPressed: () => ref.read(masaustuProvider).ac('https://alcsoftware.com.tr'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
