import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/saat.dart';
import '../../../core/tema/olculer.dart';
import '../../../core/tema/renkler.dart';
import '../../../core/tema/yazi.dart';
import '../../../core/veritabani/veritabani.dart';
import '../../../shared/alan.dart';
import '../../../shared/diyaloglar.dart';
import '../../../shared/dugmeler.dart';
import '../../../shared/hareket.dart';
import '../../../shared/masaustu.dart';
import '../../../shared/sayfa.dart';
import '../taslaklar/taslak_diyaloglari.dart';
import '../taslaklar/taslak_veri.dart';
import '../veri/kariyer_tablolari.dart';
import 'basvuru_veri.dart';
import 'gelen_kutusu.dart';
import 'gelen_kutusu_bilesenleri.dart';
import 'gonderim.dart';
import 'gonderim_cubugu.dart';

final _gun = DateFormat('d MMM y', 'tr');
final _gunSaat = DateFormat('d MMMM y HH:mm', 'tr');

/// Başvuru durumunun rengi.
Color durumRengi(BasvuruDurumu d) => switch (d) {
  BasvuruDurumu.gonderildi => Renk.soluk,
  BasvuruDurumu.cevapGeldi => Renk.ikinci,
  BasvuruDurumu.gorusme => Renk.vurgu,
  BasvuruDurumu.olumsuz => Renk.uyari,
  BasvuruDurumu.teklif => const Color(0xFF7BD88F),
};

/// Başvurularım sekmesi (bölüm 4.2 · 5): gönderilen ve linkten yapılan başvurular, durumları,
/// notlar ve hatırlatmalar. Durum elle değişir (gelen kutusu izleme 6. aşamada).
class BasvurularEkrani extends ConsumerStatefulWidget {
  const BasvurularEkrani({super.key, required this.ustBolum});
  final Widget ustBolum;

  @override
  ConsumerState<BasvurularEkrani> createState() => _BasvurularEkraniState();
}

/// Süzgeç: null hepsi, `hatirlatma` hatırlatma zamanı gelenler, yoksa durum adı.
class _BasvurularEkraniState extends ConsumerState<BasvurularEkrani> {
  String? _suzgec;

  @override
  Widget build(BuildContext context) {
    final liste = ref.watch(basvurularProvider);
    final hepsi = liste.value ?? const <Basvuru>[];
    final simdi = ref.watch(saatProvider)();
    final zamani = hepsi.where((b) => BasvuruKurallari.hatirlatmaZamani(b, simdi)).toList();
    final cevaplar = ref.watch(cevaplarProvider).value ?? const <Cevap>[];
    final yeniCevapli = {for (final c in cevaplar) if (!c.goruldu) c.basvuruId};
    final cevapSayisi = <int, int>{};
    for (final c in cevaplar) {
      cevapSayisi[c.basvuruId] = (cevapSayisi[c.basvuruId] ?? 0) + 1;
    }
    final gorunen = switch (_suzgec) {
      null => hepsi,
      'hatirlatma' => zamani,
      'cevap' => hepsi.where((b) => yeniCevapli.contains(b.id)).toList(),
      final d => hepsi.where((b) => b.durum == d).toList(),
    };

    return SayfaIskeleti(
      baslik: 'Kariyer Masası',
      ustBolum: widget.ustBolum,
      icerik: [
        const GonderimCubugu(),
        const GelenKutusuCubugu(),
        if (liste.isLoading)
          const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
        else if (liste.hasError)
          Text('Başvurular okunamadı: ${liste.error}', style: Yazi.govde.copyWith(color: Renk.uyari))
        else if (hepsi.isEmpty)
          const _BosDurum()
        else ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              SecimCipi(metin: 'Tümü (${hepsi.length})', secili: _suzgec == null, degisti: (_) => setState(() => _suzgec = null)),
              if (yeniCevapli.isNotEmpty || _suzgec == 'cevap')
                SecimCipi(
                  metin: 'Yeni cevap (${yeniCevapli.length})',
                  secili: _suzgec == 'cevap',
                  degisti: (_) => setState(() => _suzgec = 'cevap'),
                ),
              if (zamani.isNotEmpty)
                SecimCipi(
                  metin: 'Hatırlatma zamanı (${zamani.length})',
                  secili: _suzgec == 'hatirlatma',
                  degisti: (_) => setState(() => _suzgec = 'hatirlatma'),
                ),
              for (final d in BasvuruDurumu.values)
                if (hepsi.any((b) => b.durum == d.name))
                  SecimCipi(
                    metin: '${d.ad} (${hepsi.where((b) => b.durum == d.name).length})',
                    secili: _suzgec == d.name,
                    degisti: (_) => setState(() => _suzgec = d.name),
                  ),
            ],
          ),
          if (gorunen.isEmpty) Text('Bu süzgece uyan başvuru yok.', style: Yazi.yardimci),
        ],
      ],
      ogeSayisi: gorunen.length,
      ogeOlustur: (context, n) {
        final b = gorunen[n];
        return BasvuruKarti(
          key: ValueKey(b.id),
          b: b,
          hatirlatmaZamani: BasvuruKurallari.hatirlatmaZamani(b, simdi),
          cevap: cevapSayisi[b.id] ?? 0,
          yeniCevap: yeniCevapli.contains(b.id),
          ac: () => basvuruAyrintisi(context, b.id),
        );
      },
    );
  }
}

class BasvuruKarti extends StatelessWidget {
  const BasvuruKarti({
    super.key,
    required this.b,
    required this.ac,
    this.hatirlatmaZamani = false,
    this.cevap = 0,
    this.yeniCevap = false,
  });
  final Basvuru b;
  final VoidCallback ac;
  final bool hatirlatmaZamani;

  /// Gelen kutusunda bulunan cevap sayısı; görülmemişi varsa [yeniCevap].
  final int cevap;
  final bool yeniCevap;

  @override
  Widget build(BuildContext context) {
    final durum = BasvuruDurumu.adindan(b.durum);
    final eposta = BasvuruYontemi.adindan(b.yontem) == BasvuruYontemi.eposta;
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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    b.pozisyon.isNotEmpty ? b.pozisyon : b.konu,
                    style: Yazi.govdeKalin.copyWith(fontSize: 16),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    [if (b.firmaAdi.isNotEmpty) b.firmaAdi, TaslakTuru.adindan(b.tur).ad].join(' · '),
                    style: Yazi.govde.copyWith(color: Renk.soluk),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      eposta
                          ? _Bilgi(simge: LucideIcons.mail, metin: b.alici)
                          : const _Bilgi(simge: LucideIcons.link, metin: 'Linkten'),
                      _Bilgi(simge: LucideIcons.calendar, metin: _gun.format(b.tarih)),
                      if (b.ek.isNotEmpty) _Bilgi(simge: LucideIcons.paperclip, metin: b.ek),
                      if (hatirlatmaZamani)
                        const _Bilgi(simge: LucideIcons.bellRing, metin: 'Hatırlatma zamanı', vurgulu: true)
                      else if (b.hatirlatmaGonderildi != null)
                        const _Bilgi(simge: LucideIcons.bellRing, metin: 'Hatırlatıldı'),
                      if (cevap > 0)
                        _Bilgi(simge: LucideIcons.mailOpen, metin: yeniCevap ? 'Yeni cevap' : '$cevap cevap', vurgulu: yeniCevap),
                      if (b.notlar.isNotEmpty) const _Bilgi(simge: LucideIcons.stickyNote, metin: 'Not var'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            DurumRozeti(durum: durum),
          ],
        ),
      ),
    );
  }
}

class DurumRozeti extends StatelessWidget {
  const DurumRozeti({super.key, required this.durum});
  final BasvuruDurumu durum;

  @override
  Widget build(BuildContext context) {
    final renk = durumRengi(durum);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: renk.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: renk.withValues(alpha: 0.4)),
      ),
      child: Text(durum.ad, style: Yazi.yardimci.copyWith(color: renk, fontWeight: FontWeight.w700)),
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
          Icon(LucideIcons.send, size: 34, color: Renk.vurgu),
          const SizedBox(height: 14),
          Text('Henüz başvuru yok', style: Yazi.kartBasligi),
          const SizedBox(height: 8),
          Text(
            'Bir taslağı "Gönder" ile gönderdiğinde ya da linkten başvurup "Başvurdum" dediğinde burada görünür; '
            'durumunu, notlarını ve hatırlatmasını buradan izlersin.',
            style: Yazi.govde.copyWith(color: Renk.soluk),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          Dugme(metin: 'Taslaklara git', simge: LucideIcons.fileText, onPressed: () => context.go('/modul/kariyer?sekme=taslaklar')),
        ],
      ),
    ),
  );
}

/// Başvurunun ayrıntısı: durum, notlar, hatırlatma, gönderilen metin.
Future<void> basvuruAyrintisi(BuildContext context, int id) =>
    showDialog<void>(context: context, builder: (_) => _BasvuruAyrintisi(id: id));

/// Cevap gelmeyen başvuru için hatırlatma taslağını hazırlar ve açar.
Future<void> hatirlatmaHazirla(BuildContext context, WidgetRef ref, int basvuruId) async {
  final (id, mesaj) = await ref.read(gonderimKuyruguProvider.notifier).hatirlatmaTaslagi(basvuruId);
  if (!context.mounted) return;
  bildir(context, mesaj);
  if (id != null) await taslakAyrintisi(context, id);
}

class _BasvuruAyrintisi extends ConsumerStatefulWidget {
  const _BasvuruAyrintisi({required this.id});
  final int id;

  @override
  ConsumerState<_BasvuruAyrintisi> createState() => _BasvuruAyrintisiState();
}

class _BasvuruAyrintisiState extends ConsumerState<_BasvuruAyrintisi> {
  final _not = TextEditingController();
  String? _kayitliNot;

  late final CevapDeposu _cevaplar;

  @override
  void initState() {
    super.initState();
    _not.addListener(() => setState(() {}));
    _cevaplar = ref.read(cevapDeposuProvider);
  }

  @override
  void dispose() {
    _not.dispose();
    // Açılıp bakılan başvurunun cevapları görülmüş sayılır ("Yeni" pencere kapanınca kalkar).
    _cevaplar.gorulduYap(widget.id);
    super.dispose();
  }

  BasvuruDeposu get _depo => ref.read(basvuruDeposuProvider);

  Future<void> _notuKaydet() async {
    await _depo.notYaz(widget.id, _not.text);
    if (!mounted) return;
    setState(() => _kayitliNot = _not.text.trim());
    bildir(context, 'Not kaydedildi.');
  }

  Future<void> _sil(Basvuru b) async {
    final evet = await onayIste(
      context,
      baslik: 'Başvuru silinsin mi?',
      metin: '"${b.pozisyon.isNotEmpty ? b.pozisyon : b.konu}" kaydı kalıcı olarak silinecek. Gönderilen mail geri alınmaz.',
      onayMetni: 'Sil',
      tehlikeli: true,
    );
    if (!evet) return;
    await _depo.sil(b.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final b = (ref.watch(basvurularProvider).value ?? const <Basvuru>[]).where((b) => b.id == widget.id).firstOrNull;
    if (b == null) return const Center(child: CircularProgressIndicator());
    if (_kayitliNot == null) {
      _kayitliNot = b.notlar;
      _not.text = b.notlar;
    }
    final simdi = ref.watch(saatProvider)();
    final durum = BasvuruDurumu.adindan(b.durum);
    final eposta = BasvuruYontemi.adindan(b.yontem) == BasvuruYontemi.eposta;
    final zamani = BasvuruKurallari.hatirlatmaZamani(b, simdi);
    final taslak = (ref.watch(taslaklarProvider).value ?? const <Taslak>[]).where((t) => t.basvuruId == b.id).firstOrNull;
    final cevaplar = (ref.watch(cevaplarProvider).value ?? const <Cevap>[]).where((c) => c.basvuruId == b.id).toList();
    final notDegisti = _not.text.trim() != _kayitliNot;

    Widget baslik(String m) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(trBuyukHarf(m), style: Yazi.ustEtiket),
    );

    final String hatirlatma;
    if (b.hatirlatmaGonderildi != null) {
      hatirlatma = 'Hatırlatma ${_gunSaat.format(b.hatirlatmaGonderildi!)} tarihinde gönderildi.';
    } else if (durum != BasvuruDurumu.gonderildi) {
      hatirlatma = 'Cevap geldiği için hatırlatma önerilmez.';
    } else if (b.hatirlatmaTarihi == null) {
      hatirlatma = 'Hatırlatma önerilmeyecek.';
    } else if (zamani) {
      hatirlatma = '${_gun.format(b.hatirlatmaTarihi!)} itibarıyla cevap gelmedi: kısa bir hatırlatma maili gönderebilirsin.';
    } else {
      hatirlatma = 'Cevap gelmezse ${_gun.format(b.hatirlatmaTarihi!)} tarihinde hatırlatma önerilir.';
    }

    return Diyalog(
      baslik: b.pozisyon.isNotEmpty ? b.pozisyon : b.konu,
      genislik: 760,
      icerik: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            [if (b.firmaAdi.isNotEmpty) b.firmaAdi, TaslakTuru.adindan(b.tur).ad, BasvuruYontemi.adindan(b.yontem).ad].join(' · '),
            style: Yazi.govde.copyWith(color: Renk.soluk),
          ),
          const SizedBox(height: 4),
          Text(
            eposta
                ? '${_gunSaat.format(b.tarih)} · ${b.alici}${b.ek.isEmpty ? '' : ' · ek: ${b.ek}'}'
                : 'Linkten başvuruldu · ${_gunSaat.format(b.tarih)}',
            style: Yazi.yardimci,
          ),
          baslik('Durum'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final d in BasvuruDurumu.values)
                SecimCipi(metin: d.ad, secili: d == durum, degisti: (_) => _depo.durumYaz(b.id, d)),
            ],
          ),
          if (durum != BasvuruDurumu.gonderildi) ...[
            const SizedBox(height: 6),
            Text('Durum ${_gun.format(b.durumTarihi)} tarihinde değişti.', style: Yazi.yardimci.copyWith(fontSize: 12)),
          ],
          if (cevaplar.isNotEmpty) ...[
            baslik('Gelen cevaplar'),
            for (final c in cevaplar) CevapSatiri(c: c),
            Text('Mailin içeriği programa kopyalanmaz; okumak için "Gmail\'de aç".', style: Yazi.yardimci.copyWith(fontSize: 12)),
          ],
          baslik('Notlar'),
          MetinAlani(etiket: 'Not', controller: _not, satir: 3, ipucu: 'Görüşme tarihi, kiminle konuşuldu, maaş beklentisi…'),
          if (notDegisti) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Dugme(metin: 'Notu kaydet', simge: LucideIcons.check, tur: DugmeTuru.ikincil, onPressed: _notuKaydet),
            ),
          ],
          if (eposta) ...[
            baslik('Hatırlatma'),
            Text(hatirlatma, style: Yazi.govde.copyWith(color: zamani ? Renk.ikinci : Renk.yazi)),
            if (b.hatirlatmaGonderildi == null && durum == BasvuruDurumu.gonderildi) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (taslak != null)
                    Dugme(metin: 'Hatırlatma taslağını aç', simge: LucideIcons.penLine, onPressed: () => taslakAyrintisi(context, taslak.id))
                  else
                    Dugme(
                      metin: 'Hatırlatma taslağı',
                      simge: LucideIcons.bellRing,
                      tur: zamani ? DugmeTuru.ana : DugmeTuru.ikincil,
                      onPressed: () => hatirlatmaHazirla(context, ref, b.id),
                    ),
                  Dugme(
                    metin: '3 gün sonra',
                    tur: DugmeTuru.sade,
                    onPressed: () => _depo.hatirlatmaYaz(b.id, simdi.add(const Duration(days: 3))),
                  ),
                  Dugme(
                    metin: '7 gün sonra',
                    tur: DugmeTuru.sade,
                    onPressed: () => _depo.hatirlatmaYaz(b.id, simdi.add(const Duration(days: 7))),
                  ),
                  if (b.hatirlatmaTarihi != null)
                    Dugme(metin: 'Hatırlatma önerme', tur: DugmeTuru.sade, onPressed: () => _depo.hatirlatmaYaz(b.id, null)),
                ],
              ),
            ],
          ],
          if (b.govde.isNotEmpty) ...[
            baslik(eposta ? 'Gönderilen mail' : 'Ön yazı'),
            if (b.konu.isNotEmpty) Text(b.konu, style: Yazi.govdeKalin),
            const SizedBox(height: 6),
            SelectableText(b.govde, style: Yazi.govde.copyWith(height: 1.55, color: Renk.soluk)),
          ],
        ],
      ),
      solIslem: Dugme(metin: 'Sil', simge: LucideIcons.trash2, tur: DugmeTuru.sade, onPressed: () => _sil(b)),
      islemler: [
        if (b.baglanti.isNotEmpty)
          Dugme(
            metin: 'İlanı aç',
            simge: LucideIcons.externalLink,
            tur: DugmeTuru.sade,
            onPressed: () => ref.read(masaustuProvider).ac(b.baglanti),
          ),
        Dugme(
          metin: 'Kapat',
          onPressed: () async {
            // Kaydedilmemiş not kaybolmasın.
            if (notDegisti) await _depo.notYaz(b.id, _not.text);
            if (context.mounted) Navigator.pop(context);
          },
        ),
      ],
    );
  }
}
