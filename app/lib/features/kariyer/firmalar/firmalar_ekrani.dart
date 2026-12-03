import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../basvurular/basvuru_veri.dart';
import '../../../core/tema/olculer.dart';
import '../../../core/tema/renkler.dart';
import '../../../core/tema/yazi.dart';
import '../../../shared/alan.dart';
import '../../../shared/dugmeler.dart';
import '../../../shared/hareket.dart';
import '../../../shared/masaustu.dart';
import '../../../shared/sayfa.dart';
import '../veri/kariyer_tablolari.dart';
import 'firma_bilesenleri.dart';
import 'firma_diyaloglari.dart';
import 'firma_listesi.dart';
import 'firma_tarama.dart';
import 'firma_veri.dart';

/// Firmalar sekmesi (bölüm 4.5): teknopark rehberlerinden, ilanlardan ve elle eklenen firmalar,
/// uygunluk puanı, kariyer e-postası ve nereden bulunduğu.
class FirmalarEkrani extends ConsumerWidget {
  const FirmalarEkrani({super.key, required this.ustBolum});
  final Widget ustBolum;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tarama = ref.watch(firmaTaramaProvider);
    final liste = ref.watch(suzulmusFirmalarProvider);
    final tumu = ref.watch(puanliFirmalarProvider).value ?? const [];
    final suzgec = ref.watch(firmaSuzgeciProvider);
    final firmalar = liste.value ?? const <PuanliFirma>[];
    final depo = ref.read(firmaDeposuProvider);
    final masaustu = ref.read(masaustuProvider);
    final basvurulan = ref.watch(basvurulanFirmalarProvider);

    Future<void> tara() async {
      final ozet = await ref.read(firmaTaramaProvider.notifier).tara();
      if (ozet != null && context.mounted) bildir(context, ozet);
    }

    return SayfaIskeleti(
      baslik: 'Kariyer Masası',
      ustBolum: ustBolum,
      islemler: [
        Dugme(metin: 'Firma ekle', simge: LucideIcons.plus, tur: DugmeTuru.ikincil, onPressed: () => firmaEkle(context)),
        Dugme(metin: 'Tara', simge: LucideIcons.refreshCw, yukleniyor: tarama.calisiyor, onPressed: tara),
      ],
      icerik: [
        _TaramaSatiri(durum: tarama),
        if (tumu.isNotEmpty) const _SuzgecCubugu(),
        if (liste.isLoading)
          const Padding(
            padding: EdgeInsets.all(40),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (liste.hasError)
          Text('Firmalar okunamadı: ${liste.error}', style: Yazi.govde.copyWith(color: Renk.uyari))
        else if (tumu.isEmpty)
          _BosDurum(tarama: tarama.calisiyor, tara: tara)
        else
          Row(
            children: [
              Text(
                firmalar.isEmpty ? 'Süzgece uyan firma yok.' : '${firmalar.length} firma',
                style: Yazi.govdeKalin.copyWith(color: firmalar.isEmpty ? Renk.soluk : Renk.yazi),
              ),
              const SizedBox(width: 8),
              Text(
                '· ${tumu.where((p) => p.firma.incelemeTarihi != null).length}/${tumu.length} firmanın sitesi incelendi',
                style: Yazi.yardimci,
              ),
              if (!suzgec.varsayilanMi) ...[
                const SizedBox(width: 8),
                Dugme(metin: 'Süzgeci temizle', tur: DugmeTuru.sade, onPressed: ref.read(firmaSuzgeciProvider.notifier).temizle),
              ],
            ],
          ),
      ],
      ogeSayisi: firmalar.length,
      ogeOlustur: (context, n) {
        final p = firmalar[n];
        return FirmaKarti(
          key: ValueKey(p.firma.id),
          p: p,
          ac: () => firmaAyrintisi(context, p.firma.id),
          basvuru: basvurulan[p.firma.id],
          siteyiAc: p.firma.webSitesi.isEmpty ? null : () => masaustu.ac(p.firma.webSitesi),
          durumDegistir: (d) async {
            final onceki = p.durum;
            await depo.durumYaz(p.firma.id, d);
            if (!context.mounted || d != FirmaDurumu.gecildi) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text('"${p.firma.ad}" geçildi.'),
                  action: SnackBarAction(label: 'Geri al', onPressed: () => depo.durumYaz(p.firma.id, onceki)),
                ),
              );
          },
        );
      },
    );
  }
}

class _TaramaSatiri extends StatelessWidget {
  const _TaramaSatiri({required this.durum});
  final FirmaTaramaDurumu durum;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      durum.calisiyor
          ? SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: Renk.vurgu))
          : Icon(LucideIcons.building2, size: 16, color: Renk.soluk),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          durum.calisiyor
              ? durum.mesaj
              : durum.sonOzet ??
                    'Rehberler ayda bir okunur; firma siteleri her taramada $taramaBasinaInceleme\'er $taramaBasinaInceleme\'er, yazılım firmaları önce incelenir.',
          style: Yazi.yardimci,
        ),
      ),
      Dugme(
        metin: 'Rehberler',
        simge: LucideIcons.slidersHorizontal,
        tur: DugmeTuru.sade,
        onPressed: () => context.go('/modul/kariyer?sekme=ayarlar'),
      ),
    ],
  );
}

class _SuzgecCubugu extends ConsumerStatefulWidget {
  const _SuzgecCubugu();

  @override
  ConsumerState<_SuzgecCubugu> createState() => _SuzgecCubuguState();
}

class _SuzgecCubuguState extends ConsumerState<_SuzgecCubugu> {
  late final _arama = TextEditingController(text: ref.read(firmaSuzgeciProvider).arama);

  @override
  void dispose() {
    _arama.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(firmaSuzgeciProvider);
    final y = ref.read(firmaSuzgeciProvider.notifier);
    final sehirler = ref.watch(firmaSehirleriProvider);
    if (s.arama.isEmpty && _arama.text.isNotEmpty) _arama.clear();

    return Wrap(
      spacing: 8,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 260,
          child: TextField(
            controller: _arama,
            style: Yazi.govde,
            onChanged: (v) => y.degistir((s) => s.copyWith(arama: v)),
            decoration: InputDecoration(
              hintText: 'Ara: ad, teknoloji, site',
              isDense: true,
              prefixIcon: Icon(LucideIcons.search, size: 16, color: Renk.soluk),
            ),
          ),
        ),
        AcilirSecici<String?>(
          etiket: 'Şehir',
          deger: s.sehir,
          secenekler: [(null, 'Hepsi'), for (final x in sehirler) (x, x)],
          secildi: (v) => y.degistir((s) => s.copyWith(sehir: () => v)),
        ),
        AcilirSecici<FirmaDurumu?>(
          etiket: 'Durum',
          deger: s.durum,
          secenekler: [(null, 'Geçilenler hariç'), for (final d in FirmaDurumu.values) (d, d.ad)],
          secildi: (v) => y.degistir((s) => s.copyWith(durum: () => v)),
        ),
        SecimCipi(
          metin: 'E-postası olan',
          secili: s.epostalilar,
          degisti: (v) => y.degistir((s) => s.copyWith(epostalilar: v)),
        ),
        SecimCipi(
          metin: 'İlanı olan',
          secili: s.ilanlilar,
          degisti: (v) => y.degistir((s) => s.copyWith(ilanlilar: v)),
        ),
        SecimCipi(
          metin: 'İncelenenler',
          secili: s.incelenenler,
          degisti: (v) => y.degistir((s) => s.copyWith(incelenenler: v)),
        ),
        AcilirSecici<FirmaSiralamasi>(
          etiket: 'Sıra',
          deger: s.siralama,
          secenekler: [for (final o in FirmaSiralamasi.values) (o, o.ad)],
          secildi: (v) => y.degistir((s) => s.copyWith(siralama: v)),
        ),
      ],
    );
  }
}

class _BosDurum extends StatelessWidget {
  const _BosDurum({required this.tarama, required this.tara});
  final bool tarama;
  final VoidCallback tara;

  @override
  Widget build(BuildContext context) => BelirerekGel(
    child: Container(
      padding: const EdgeInsets.all(36),
      decoration: BoxDecoration(
        color: Renk.yuzey,
        borderRadius: BorderRadius.circular(Olcu.kartKosesi),
        border: Border.all(color: Renk.cizgi),
      ),
      child: Column(
        children: [
          Icon(LucideIcons.building2, size: 34, color: Renk.vurgu),
          const SizedBox(height: 14),
          Text(tarama ? 'Rehberler okunuyor…' : 'Henüz firma yok', style: Yazi.kartBasligi),
          const SizedBox(height: 8),
          Text(
            '"Tara" teknopark rehberlerini (ODTÜ, Bilkent Cyberpark, Hacettepe, İTÜ ARI, Yıldız) okur ve yazılım firmalarının sitelerini incelemeye başlar. '
            'Bildiğin bir firmayı "Firma ekle" ile ekleyebilirsin.',
            style: Yazi.govde.copyWith(color: Renk.soluk),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          Dugme(metin: 'Şimdi tara', simge: LucideIcons.refreshCw, yukleniyor: tarama, onPressed: tara),
        ],
      ),
    ),
  );
}
