import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/tema/renkler.dart';
import '../../../core/tema/yazi.dart';
import '../../../core/veritabani/veritabani.dart';
import '../../../shared/alan.dart';
import '../../../shared/diyaloglar.dart';
import '../../../shared/dugmeler.dart';
import '../../../shared/masaustu.dart';
import '../../../shared/sayfa.dart';
import '../ilanlar/ilan_veri.dart';
import '../profil/profil_veri.dart';
import '../veri/kariyer_tablolari.dart';
import 'dil.dart';
import 'taslak_veri.dart';
import 'taslak_yazimi.dart';
import 'yazi_ureticiler.dart';

/// Taslak yazdırır ([yaz]: ilan ya da firma için); bitince taslağı açar. Pencere kapatılsa da yazım
/// sürer, taslak Taslaklar'da görünür.
Future<void> taslakHazirla(BuildContext context, Future<TaslakSonucu> Function() yaz) async {
  final s = await yaz();
  if (!context.mounted) return;
  bildir(context, s.mesaj);
  if (s.id != null) await taslakAyrintisi(context, s.id!);
}

/// "Taslak hazırla" / "Taslağı aç" düğmesi: [anahtar] yazılırken bekleme gösterir.
class TaslakDugmesi extends ConsumerWidget {
  const TaslakDugmesi({super.key, required this.anahtar, required this.taslak, required this.yaz, this.metin = 'Taslak hazırla', this.tur = DugmeTuru.ana});

  /// `ilan:5` ya da `firma:3`.
  final String anahtar;

  /// Var olan taslak.
  final Taslak? taslak;
  final Future<TaslakSonucu> Function() yaz;
  final String metin;
  final DugmeTuru tur;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final yaziliyor = ref.watch(taslakYaziciProvider).contains(anahtar);
    final t = taslak;
    return Dugme(
      metin: yaziliyor ? 'Yazılıyor…' : (t != null ? 'Taslağı aç' : metin),
      simge: LucideIcons.penLine,
      tur: tur,
      yukleniyor: yaziliyor,
      onPressed: () => t != null ? taslakAyrintisi(context, t.id) : taslakHazirla(context, yaz),
    );
  }
}

const _dilAdlari = {MetinDili.turkce: 'Türkçe', MetinDili.ingilizce: 'İngilizce'};

/// Taslağın tamamı: alıcı, konu, metin, imza, dil ve CV eki düzenlenir; yeniden yazılır, kopyalanır, silinir.
Future<void> taslakAyrintisi(BuildContext context, int id) =>
    showDialog<void>(context: context, builder: (_) => _TaslakAyrintisi(id: id));

class _TaslakAyrintisi extends ConsumerStatefulWidget {
  const _TaslakAyrintisi({required this.id});
  final int id;

  @override
  ConsumerState<_TaslakAyrintisi> createState() => _TaslakAyrintisiState();
}

class _TaslakAyrintisiState extends ConsumerState<_TaslakAyrintisi> {
  final _alici = TextEditingController();
  final _konu = TextEditingController();
  final _govde = TextEditingController();
  Taslak? _t;
  String _dil = MetinDili.turkce;
  String _cvDili = MetinDili.turkce;
  String? _baglanti;

  @override
  void initState() {
    super.initState();
    for (final c in [_alici, _konu, _govde]) {
      c.addListener(() => setState(() {}));
    }
    _yukle();
  }

  @override
  void dispose() {
    _alici.dispose();
    _konu.dispose();
    _govde.dispose();
    super.dispose();
  }

  Future<void> _yukle() async {
    final t = await ref.read(taslakDeposuProvider).bul(widget.id);
    if (!mounted) return;
    if (t == null) {
      Navigator.pop(context);
      return;
    }
    final ilan = t.ilanId == null ? null : await ref.read(ilanDeposuProvider).bul(t.ilanId!);
    if (!mounted) return;
    setState(() {
      _t = t;
      _alici.text = t.alici;
      _konu.text = t.konu;
      _govde.text = t.govde;
      _dil = t.dil;
      _cvDili = t.cvDili;
      _baglanti = ilan?.baglanti;
    });
  }

  bool get _degisti => _t != null && (_alici.text != _t!.alici || _konu.text != _t!.konu || _govde.text != _t!.govde || _dil != _t!.dil || _cvDili != _t!.cvDili);

  Future<void> _kaydet({bool kapat = true}) async {
    await ref.read(taslakDeposuProvider).duzenle(
      widget.id,
      alici: _alici.text,
      konu: _konu.text,
      govde: _govde.text != _t!.govde ? _govde.text : null,
      dil: _dil,
      cvDili: _cvDili,
    );
    if (!mounted) return;
    if (kapat) {
      Navigator.pop(context);
      bildir(context, 'Taslak kaydedildi.');
    }
  }

  Future<void> _yenidenYaz(String? sadece) async {
    if ((_t!.elleDegisti || _govde.text != _t!.govde) &&
        !await onayIste(
          context,
          baslik: 'Metin yeniden yazılsın mı?',
          metin: 'Metinde yaptığın değişiklikler kaybolacak.',
          onayMetni: 'Yeniden yaz',
        )) {
      return;
    }
    // Alıcı ve CV dili gibi alanlardaki değişiklikler korunur.
    await ref.read(taslakDeposuProvider).duzenle(widget.id, alici: _alici.text, cvDili: _cvDili);
    final s = await ref.read(taslakYaziciProvider.notifier).yenidenYaz(widget.id, dil: _dil, sadece: sadece);
    if (!mounted) return;
    bildir(context, s.mesaj);
    await _yukle();
  }

  Future<void> _sil() async {
    final evet = await onayIste(
      context,
      baslik: 'Taslak silinsin mi?',
      metin: '"${_konu.text}" kalıcı olarak silinecek.',
      onayMetni: 'Sil',
      tehlikeli: true,
    );
    if (!evet) return;
    await ref.read(taslakDeposuProvider).sil(widget.id);
    if (mounted) Navigator.pop(context);
  }

  void _kopyala(String imza) {
    final metin = [
      if (_alici.text.trim().isNotEmpty) 'Kime: ${_alici.text.trim()}',
      'Konu: ${_konu.text.trim()}',
      '',
      _govde.text.trim(),
      if (imza.isNotEmpty) ...['', imza],
    ].join('\n');
    Clipboard.setData(ClipboardData(text: metin));
    bildir(context, 'Mail panoya kopyalandı.');
  }

  @override
  Widget build(BuildContext context) {
    final t = _t;
    if (t == null) return const Center(child: CircularProgressIndicator());
    final yaziliyor = ref.watch(taslakYaziciProvider).contains('taslak:${t.id}');
    final profil = ref.watch(profilProvider).value;
    final imza = profil == null ? '' : taslakImzasi(profil);
    final cv = profil == null ? '' : (_cvDili == MetinDili.turkce ? profil.cvTr : profil.cvEn);
    final kelime = kelimeSayisi(_govde.text);

    Widget baslik(String m) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(trBuyukHarf(m), style: Yazi.ustEtiket),
    );

    return Diyalog(
      baslik: TaslakTuru.adindan(t.tur) == TaslakTuru.ilan ? 'Başvuru taslağı' : 'Açık başvuru taslağı',
      genislik: 820,
      icerik: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            [t.pozisyon, t.firmaAdi].where((s) => s.isNotEmpty).join(' · '),
            style: Yazi.govde.copyWith(color: Renk.soluk),
          ),
          const SizedBox(height: 4),
          Text(
            [
              if (t.ureten.isNotEmpty) '${ureticiAdlari[t.ureten] ?? t.ureten} ile yazıldı',
              if (t.elleDegisti) 'elle düzenlendi',
            ].join(' · '),
            style: Yazi.yardimci,
          ),
          if (t.uretimNotu.isNotEmpty) Text(t.uretimNotu, style: Yazi.yardimci.copyWith(fontSize: 12, color: Renk.uyari)),
          const SizedBox(height: 14),
          MetinAlani(
            etiket: 'Alıcı',
            controller: _alici,
            ipucu: 'ik@firma.com.tr',
            yardim: _alici.text.trim().isEmpty
                ? 'E-posta adresi bulunamadı: başvuruyu ilanın bağlantısından yap; bu metni ön yazı olarak kullanabilirsin.'
                : (t.aliciKaynagi.isEmpty || _alici.text.trim() != t.alici ? null : 'Bulunduğu yer: ${t.aliciKaynagi}'),
          ),
          const SizedBox(height: 12),
          MetinAlani(etiket: 'Konu', controller: _konu),
          const SizedBox(height: 12),
          MetinAlani(etiket: 'Metin', controller: _govde, satir: 14),
          const SizedBox(height: 6),
          Row(
            children: [
              Text('$kelime kelime', style: Yazi.yardimci.copyWith(color: kelime > 150 ? Renk.uyari : Renk.soluk)),
              if (kelime > 150) ...[
                const SizedBox(width: 8),
                Text('150 kelimeden uzun; kısaltman iyi olur.', style: Yazi.yardimci.copyWith(color: Renk.uyari)),
              ],
            ],
          ),
          baslik('İmza'),
          Text(
            imza.isEmpty ? 'Profilde imza bilgisi yok (ad, telefon, GitHub, LinkedIn, site).' : imza,
            style: Yazi.govde.copyWith(color: Renk.soluk, height: 1.5),
          ),
          const SizedBox(height: 2),
          Text('İmza Profil\'deki bilgilerden; gönderirken metnin sonuna eklenir.', style: Yazi.yardimci.copyWith(fontSize: 12)),
          baslik('Dil ve ek'),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AcilirSecici<String>(
                etiket: 'Mail dili',
                deger: _dil,
                secenekler: [for (final e in _dilAdlari.entries) (e.key, e.value)],
                secildi: (v) => setState(() => _dil = v),
              ),
              AcilirSecici<String>(
                etiket: 'CV eki',
                deger: _cvDili,
                secenekler: [for (final e in _dilAdlari.entries) (e.key, e.value)],
                secildi: (v) => setState(() => _cvDili = v),
              ),
              Text(
                cv.isEmpty ? 'Profil\'de bu dilde CV seçilmemiş.' : cv.split(RegExp(r'[\\/]')).last,
                style: Yazi.yardimci.copyWith(color: cv.isEmpty ? Renk.uyari : Renk.soluk),
              ),
            ],
          ),
          if (_dil != t.dil) ...[
            const SizedBox(height: 8),
            Text('Mail dili değişti: metni o dilde yazdırmak için "Yeniden yaz".', style: Yazi.yardimci.copyWith(color: Renk.uyari)),
          ],
          const SizedBox(height: 14),
          Text('Gönderim 5. aşamada gelecek; şimdilik "Kopyala" ile kendi mail programından gönderebilirsin.', style: Yazi.yardimci),
        ],
      ),
      solIslem: Row(
        children: [
          Dugme(metin: 'Sil', simge: LucideIcons.trash2, tur: DugmeTuru.sade, onPressed: _sil),
          PopupMenuButton<String>(
            tooltip: 'Yeniden yaz',
            enabled: !yaziliyor,
            onSelected: (v) => _yenidenYaz(v.isEmpty ? null : v),
            itemBuilder: (_) => [
              const PopupMenuItem(value: '', child: Text('Sıradaki üreticiyle')),
              for (final e in ureticiAdlari.entries) PopupMenuItem(value: e.key, child: Text('${e.value} ile')),
            ],
            child: IgnorePointer(
              child: Dugme(
                metin: yaziliyor ? 'Yazılıyor…' : 'Yeniden yaz',
                simge: LucideIcons.refreshCw,
                tur: DugmeTuru.sade,
                yukleniyor: yaziliyor,
                onPressed: () {},
              ),
            ),
          ),
        ],
      ),
      islemler: [
        if (_baglanti != null && _baglanti!.isNotEmpty)
          Dugme(metin: 'İlanı aç', simge: LucideIcons.externalLink, tur: DugmeTuru.sade, onPressed: () => ref.read(masaustuProvider).ac(_baglanti!)),
        Dugme(metin: 'Kopyala', simge: LucideIcons.copy, tur: DugmeTuru.ikincil, onPressed: () => _kopyala(imza)),
        _degisti
            ? Dugme(metin: 'Kaydet', simge: LucideIcons.check, onPressed: yaziliyor ? () {} : _kaydet)
            : Dugme(metin: 'Kapat', onPressed: () => Navigator.pop(context)),
      ],
    );
  }
}
