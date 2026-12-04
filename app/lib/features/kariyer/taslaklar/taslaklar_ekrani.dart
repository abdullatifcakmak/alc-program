import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/tema/olculer.dart';
import '../../../core/tema/renkler.dart';
import '../../../core/tema/yazi.dart';
import '../../../core/veritabani/veritabani.dart';
import '../../../shared/dugmeler.dart';
import '../../../shared/hareket.dart';
import '../../../shared/sayfa.dart';
import '../basvurular/gonderim.dart';
import '../basvurular/gonderim_cubugu.dart';
import '../veri/kariyer_tablolari.dart';
import 'sabah_taslaklari.dart';
import 'taslak_diyaloglari.dart';
import 'taslak_veri.dart';
import 'taslak_yazimi.dart';
import 'yazi_ayarlari.dart';
import 'yazi_ureticiler.dart';

/// Taslaklar sekmesi (bölüm 4.2 · 4): ilanlar ve firmalar için hazırlanan mailler.
class TaslaklarEkrani extends ConsumerWidget {
  const TaslaklarEkrani({super.key, required this.ustBolum});
  final Widget ustBolum;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liste = ref.watch(taslaklarProvider);
    final yazilan = ref.watch(taslakYaziciProvider);
    final kuyruk = ref.watch(gonderimKuyruguProvider);
    final taslaklar = liste.value ?? const <Taslak>[];

    return SayfaIskeleti(
      baslik: 'Kariyer Masası',
      ustBolum: ustBolum,
      islemler: [
        Dugme(
          metin: 'Yazı ayarları',
          simge: LucideIcons.slidersHorizontal,
          tur: DugmeTuru.sade,
          onPressed: () => context.go('/modul/kariyer?sekme=ayarlar'),
        ),
      ],
      icerik: [
        const GonderimCubugu(),
        const SabahCubugu(),
        if (yazilan.isNotEmpty)
          Row(
            children: [
              SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: Renk.vurgu)),
              const SizedBox(width: 10),
              Text(yazilan.length == 1 ? 'Bir taslak yazılıyor…' : '${yazilan.length} taslak yazılıyor…', style: Yazi.yardimci),
            ],
          ),
        if (liste.isLoading)
          const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
        else if (liste.hasError)
          Text('Taslaklar okunamadı: ${liste.error}', style: Yazi.govde.copyWith(color: Renk.uyari))
        else if (taslaklar.isEmpty)
          const _BosDurum()
        else
          Row(
            children: [
              Text('${taslaklar.length} taslak', style: Yazi.govdeKalin),
              const SizedBox(width: 8),
              Text(
                '· ${taslaklar.where((t) => t.alici.isEmpty).length} tanesi linkten başvuru için ön yazı',
                style: Yazi.yardimci,
              ),
            ],
          ),
      ],
      ogeSayisi: taslaklar.length,
      ogeOlustur: (context, n) {
        final t = taslaklar[n];
        return TaslakKarti(
          key: ValueKey(t.id),
          t: t,
          gonderim: kuyruk.gonderilen == t.id ? 'Gönderiliyor' : (kuyruk.sira.contains(t.id) ? 'Gönderim sırasında' : null),
          ac: () => taslakAyrintisi(context, t.id),
        );
      },
    );
  }
}

/// "Sabah taslakları: bugün 08:12'de 7 taslak yazıldı" ve "Şimdi hazırla".
class SabahCubugu extends ConsumerWidget {
  const SabahCubugu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(yaziAyarlariProvider).value;
    if (a == null) return const SizedBox.shrink();
    final d = ref.watch(sabahTaslaklariProvider);
    final String metin;
    if (d.calisiyor) {
      metin = 'Sabah taslakları yazılıyor…';
    } else {
      final kural = a.sabahAcik
          ? 'Her sabah ${SabahTaslaklari.baslamaSaati.toString().padLeft(2, '0')}.00\'den sonra Taslaklar ${a.sabahSayisi} taslağa tamamlanır'
          : 'Sabah taslakları kapalı';
      final son = d.sonCalisma == null
          ? null
          : '${DateFormat('d MMM HH:mm', 'tr').format(d.sonCalisma!)}: ${d.sonYazilan} taslak yazıldı';
      metin = [kural, ?son, if (d.not.isNotEmpty) d.not].join(' · ');
    }
    return Row(
      children: [
        if (d.calisiyor)
          SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Renk.vurgu))
        else
          Icon(LucideIcons.sunrise, size: 15, color: Renk.soluk),
        const SizedBox(width: 8),
        Expanded(child: Text(metin, style: Yazi.yardimci)),
        Dugme(
          metin: 'Şimdi hazırla',
          simge: LucideIcons.wandSparkles,
          tur: DugmeTuru.sade,
          yukleniyor: d.calisiyor,
          onPressed: () async {
            final n = await ref.read(sabahTaslaklariProvider.notifier).calistir(elle: true);
            if (!context.mounted || n == null) return;
            final not = ref.read(sabahTaslaklariProvider).not;
            bildir(context, n == 0 ? (not.isEmpty ? 'Yeni taslak yazılmadı.' : not) : '$n taslak yazıldı.');
          },
        ),
      ],
    );
  }
}

class TaslakKarti extends StatelessWidget {
  const TaslakKarti({super.key, required this.t, required this.ac, this.gonderim});
  final Taslak t;
  final VoidCallback ac;

  /// Gönderim sırasındaysa durumu.
  final String? gonderim;

  @override
  Widget build(BuildContext context) {
    final ilk = t.govde.split('\n').map((s) => s.trim()).where((s) => s.isNotEmpty).skip(1).take(2).join(' ');
    return Dokunulabilir(
      onTap: ac,
      basincaKucul: false,
      builder: (context, uzerinde, _) => AnimatedContainer(
        duration: Hareket.hizli,
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
        decoration: BoxDecoration(
          color: uzerinde ? Renk.yuzey2 : Renk.yuzey,
          borderRadius: BorderRadius.circular(Olcu.kartKosesi),
          border: Border.all(color: uzerinde ? Renk.vurgu.withValues(alpha: 0.5) : Renk.cizgi),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.konu, style: Yazi.govdeKalin.copyWith(fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 3),
            Text(
              [if (t.firmaAdi.isNotEmpty) t.firmaAdi, TaslakTuru.adindan(t.tur).ad].join(' · '),
              style: Yazi.govde.copyWith(color: Renk.soluk),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (ilk.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(ilk, style: Yazi.yardimci, maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (gonderim != null) _Bilgi(simge: LucideIcons.send, metin: gonderim!, vurgulu: true),
                t.alici.isEmpty
                    ? const _Bilgi(simge: LucideIcons.link, metin: 'Linkten başvur')
                    : _Bilgi(simge: LucideIcons.mail, metin: t.alici, vurgulu: true),
                _Bilgi(simge: LucideIcons.sparkles, metin: ureticiAdlari[t.ureten] ?? t.ureten),
                _Bilgi(simge: LucideIcons.languages, metin: t.dil.toUpperCase()),
                _Bilgi(simge: LucideIcons.text, metin: '${kelimeSayisi(t.govde)} kelime'),
                _Bilgi(simge: LucideIcons.clock, metin: DateFormat('d MMM HH:mm', 'tr').format(t.guncelleme.toLocal())),
                if (t.elleDegisti) const _Bilgi(simge: LucideIcons.pencil, metin: 'Düzenlendi'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Bilgi extends StatelessWidget {
  const _Bilgi({required this.simge, required this.metin, this.vurgulu = false});
  final IconData simge;
  final String metin;
  final bool vurgulu;

  @override
  Widget build(BuildContext context) {
    final renk = vurgulu ? Renk.ikinci : Renk.soluk;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(simge, size: 13, color: renk),
          const SizedBox(width: 5),
          Text(metin, style: Yazi.yardimci.copyWith(color: renk, fontWeight: vurgulu ? FontWeight.w600 : null)),
        ],
      ),
    );
  }
}

class _BosDurum extends StatelessWidget {
  const _BosDurum();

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
          Icon(LucideIcons.fileText, size: 34, color: Renk.vurgu),
          const SizedBox(height: 14),
          Text('Henüz taslak yok', style: Yazi.kartBasligi),
          const SizedBox(height: 8),
          Text(
            'Bir ilanın ayrıntısında "Taslak hazırla"ya, ilgilendiğin bir firmanın ayrıntısında "Açık başvuru taslağı"na bas. '
            'Mail, Ayarlar\'daki sırayla Claude Code, Gemini ya da şablonla yazılır.',
            style: Yazi.govde.copyWith(color: Renk.soluk),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          Dugme(metin: 'İlanlara git', simge: LucideIcons.listChecks, onPressed: () => context.go('/modul/kariyer?sekme=ilanlar')),
        ],
      ),
    ),
  );
}
