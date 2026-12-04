import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/saat.dart';
import '../../../core/tema/renkler.dart';
import '../../../core/tema/yazi.dart';
import '../../../shared/alan.dart';
import '../../../shared/diyaloglar.dart';
import '../../../shared/dugmeler.dart';
import '../../../shared/masaustu.dart';
import '../../../shared/sayfa.dart';
import '../profil/profil_veri.dart';
import 'basvuru_veri.dart';
import 'gelen_kutusu_bilesenleri.dart';
import 'gonderim.dart';
import 'gonderim_ayarlari.dart';

const uygulamaSifresiAdresi = 'https://myaccount.google.com/apppasswords';

/// Ayarlar → Gönderim (bölüm 4.7): gönderen Gmail hesabı, uygulama şifresi, ad, imza, günlük sınır.
class GonderimAyarlariKarti extends ConsumerStatefulWidget {
  const GonderimAyarlariKarti({super.key});

  @override
  ConsumerState<GonderimAyarlariKarti> createState() => _GonderimAyarlariKartiState();
}

class _GonderimAyarlariKartiState extends ConsumerState<GonderimAyarlariKarti> {
  bool _deneniyor = false;

  Future<void> _dene() async {
    setState(() => _deneniyor = true);
    final hata = await ref.read(gonderimKuyruguProvider.notifier).denemeGonder();
    if (!mounted) return;
    setState(() => _deneniyor = false);
    bildir(context, hata ?? 'Deneme maili gönderildi; gelen kutunu kontrol et.');
  }

  @override
  Widget build(BuildContext context) {
    final a = ref.watch(gonderimAyarlariProvider).value;
    if (a == null) return const SizedBox.shrink();
    final profil = ref.watch(profilProvider).value;
    final bugun = BasvuruKurallari.bugunGonderilen(ref.watch(basvurularProvider).value ?? const [], ref.watch(saatProvider)());
    final imza = a.etkinImza(profil);

    Widget satir(String ad, String deger, {bool uyari = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 150, child: Text(ad, style: Yazi.yardimci.copyWith(fontWeight: FontWeight.w600))),
          Expanded(child: Text(deger, style: Yazi.govde.copyWith(color: uyari ? Renk.uyari : Renk.yazi, height: 1.45))),
        ],
      ),
    );

    return BolumKarti(
      baslik: 'Gönderim',
      aciklama: 'Onayladığın mailler bu Gmail hesabından, CV ekli gönderilir; mailler arasında 1–3 dakika beklenir.',
      sag: Dugme(
        metin: 'Düzenle',
        simge: LucideIcons.pencil,
        tur: a.hazir ? DugmeTuru.ikincil : DugmeTuru.ana,
        onPressed: () => _duzenle(context, a),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          satir('Gmail hesabı', a.eposta.isEmpty ? 'Girilmedi' : a.eposta, uyari: a.eposta.isEmpty),
          satir(
            'Uygulama şifresi',
            a.sifreVar ? 'Kayıtlı (Windows\'un korumalı deposunda)' : 'Yok',
            uyari: !a.sifreVar,
          ),
          satir('Gönderen adı', a.gonderenAdi(profil).isEmpty ? 'Profil\'de ad yok' : a.gonderenAdi(profil)),
          satir('Günlük sınır', '${a.gunlukSinir} mail · bugün $bugun gönderildi'),
          satir('İmza', imza.isEmpty ? 'Yok' : '$imza\n(${a.imza.trim().isEmpty ? 'Profil\'deki bilgilerden' : 'elle yazıldı'})'),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                SizedBox(width: 150, child: Text('Gelen kutusu', style: Yazi.yardimci.copyWith(fontWeight: FontWeight.w600))),
                Expanded(
                  child: Text(
                    'Cevaplar için 15 dakikada bir kontrol et (salt okunur; mailler okunmuş sayılmaz, içerikleri kopyalanmaz).',
                    style: Yazi.govde.copyWith(height: 1.45),
                  ),
                ),
                const SizedBox(width: 12),
                Semantics(
                  label: 'Gelen kutusunu izle',
                  child: Switch(
                    value: a.gelenKutusunuIzle,
                    activeThumbColor: Renk.vurguUstu,
                    activeTrackColor: Renk.vurgu,
                    onChanged: (v) => ref.read(gonderimAyarlariProvider.notifier).gelenKutusunuIzle(v),
                  ),
                ),
              ],
            ),
          ),
          if (a.hazir) const Padding(padding: EdgeInsets.only(top: 4), child: GelenKutusuCubugu()),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Dugme(
                metin: _deneniyor ? 'Gönderiliyor…' : 'Kendine deneme maili gönder',
                simge: LucideIcons.send,
                tur: DugmeTuru.ikincil,
                yukleniyor: _deneniyor,
                onPressed: a.hazir ? _dene : null,
              ),
              Dugme(
                metin: 'Uygulama şifresi al',
                simge: LucideIcons.externalLink,
                tur: DugmeTuru.sade,
                onPressed: () => ref.read(masaustuProvider).ac(uygulamaSifresiAdresi),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(LucideIcons.info, size: 16, color: Renk.soluk),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Uygulama şifresi için Google hesabında iki adımlı doğrulama açık olmalı. Normal Gmail şifren çalışmaz ve '
                  'programa girilmez. Hiçbir mail sen onaylamadan gitmez.',
                  style: Yazi.yardimci,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _duzenle(BuildContext context, GonderimAyarlari a) =>
      showDialog<void>(context: context, builder: (_) => _GonderimDuzenle(a: a));
}

class _GonderimDuzenle extends ConsumerStatefulWidget {
  const _GonderimDuzenle({required this.a});
  final GonderimAyarlari a;

  @override
  ConsumerState<_GonderimDuzenle> createState() => _GonderimDuzenleState();
}

class _GonderimDuzenleState extends ConsumerState<_GonderimDuzenle> {
  final _form = GlobalKey<FormState>();
  late final _eposta = TextEditingController(text: widget.a.eposta);
  final _sifre = TextEditingController();
  late final _ad = TextEditingController(text: widget.a.ad);
  late final _sinir = TextEditingController(text: '${widget.a.gunlukSinir}');
  late final _imza = TextEditingController(text: widget.a.imza);

  @override
  void dispose() {
    for (final c in [_eposta, _sifre, _ad, _sinir, _imza]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _kaydet({bool sifreyiSil = false}) async {
    final a = widget.a, y = ref.read(gonderimAyarlariProvider.notifier);
    if (sifreyiSil) {
      // Yalnızca şifre silinir; alanlardaki kaydedilmemiş değişiklikler yazılmaz.
      await y.kaydet(eposta: a.eposta, ad: a.ad, imza: a.imza, gunlukSinir: a.gunlukSinir, sifreyiSil: true);
    } else {
      if (!_form.currentState!.validate()) return;
      await y.kaydet(
        eposta: _eposta.text,
        ad: _ad.text,
        imza: _imza.text,
        gunlukSinir: int.parse(_sinir.text.trim()),
        sifre: _sifre.text,
      );
    }
    if (!mounted) return;
    Navigator.pop(context);
    bildir(context, sifreyiSil ? 'Uygulama şifresi silindi.' : 'Gönderim ayarları kaydedildi.');
  }

  @override
  Widget build(BuildContext context) {
    final profil = ref.watch(profilProvider).value;
    final a = widget.a;
    return Diyalog(
      baslik: 'Gönderim ayarları',
      genislik: 620,
      icerik: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MetinAlani(etiket: 'Gmail adresi', controller: _eposta, ipucu: 'ad@gmail.com', dogrula: Dogrula.eposta, otomatikOdak: true),
            const SizedBox(height: 12),
            MetinAlani(
              etiket: 'Uygulama şifresi',
              controller: _sifre,
              gizli: true,
              ipucu: a.sifreVar ? 'Kayıtlı şifre değişmesin diye boş bırak' : '16 harf (abcd efgh ijkl mnop)',
              yardim: 'Google hesabı → Güvenlik → Uygulama şifreleri. Windows\'un korumalı deposunda saklanır; veritabanına ve yedeğe girmez.',
              dogrula: (s) => !a.sifreVar && (s ?? '').trim().isEmpty ? 'Uygulama şifresi gerekli.' : null,
            ),
            const SizedBox(height: 12),
            MetinAlani(
              etiket: 'Gönderen adı',
              controller: _ad,
              ipucu: profil?.adSoyad.isNotEmpty == true ? profil!.adSoyad : 'Ad Soyad',
              yardim: 'Boş bırakırsan Profil\'deki ad kullanılır.',
            ),
            const SizedBox(height: 12),
            MetinAlani(
              etiket: 'Günlük sınır',
              controller: _sinir,
              yardim: 'Bir günde en fazla kaç mail (hatırlatmalar dahil). Önerilen 15; Gmail\'in kendi sınırı çok daha yüksek.',
              dogrula: (s) {
                final n = int.tryParse((s ?? '').trim());
                return n == null || n < 1 || n > 100 ? '1 ile 100 arasında bir sayı yaz.' : null;
              },
            ),
            const SizedBox(height: 12),
            MetinAlani(
              etiket: 'İmza',
              controller: _imza,
              satir: 4,
              ipucu: profil == null ? null : const GonderimAyarlari().etkinImza(profil),
              yardim: 'Boş bırakırsan Profil\'deki ad, telefon, GitHub, LinkedIn ve siteden kurulur.',
            ),
          ],
        ),
      ),
      solIslem: a.sifreVar
          ? Dugme(metin: 'Şifreyi sil', simge: LucideIcons.trash2, tur: DugmeTuru.sade, onPressed: () => _kaydet(sifreyiSil: true))
          : null,
      islemler: [
        Dugme(metin: 'Vazgeç', tur: DugmeTuru.sade, onPressed: () => Navigator.pop(context)),
        Dugme(metin: 'Kaydet', simge: LucideIcons.check, onPressed: _kaydet),
      ],
    );
  }
}
