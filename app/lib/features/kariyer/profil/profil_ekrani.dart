import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/tema/olculer.dart';
import '../../../core/tema/renkler.dart';
import '../../../core/tema/yazi.dart';
import '../../../core/veritabani/veritabani.dart';
import '../../../shared/alan.dart';
import '../../../shared/dugmeler.dart';
import '../../../shared/etiket_girisi.dart';
import '../../../shared/hareket.dart';
import '../../../shared/masaustu.dart';
import '../../../shared/sayfa.dart';
import '../kariyer_ekrani.dart';
import '../veri/kariyer_tablolari.dart';
import 'profil_diyaloglari.dart';
import 'profil_veri.dart';

/// Profil (bölüm 4.2 · 7): ilanlar bu bilgilere göre puanlanır, mailler bunlarla yazılır.
///
/// Üstteki form "Kaydet" ile kaydedilir; beceri, proje ve CV değişiklikleri hemen kaydedilir.
class ProfilEkrani extends ConsumerStatefulWidget {
  const ProfilEkrani({super.key, this.ustBolum});
  final Widget? ustBolum;

  @override
  ConsumerState<ProfilEkrani> createState() => _ProfilEkraniState();
}

class _ProfilEkraniState extends ConsumerState<ProfilEkrani> {
  final _form = GlobalKey<FormState>();
  final _adSoyad = TextEditingController();
  final _unvan = TextEditingController();
  final _eposta = TextEditingController();
  final _telefon = TextEditingController();
  final _konum = TextEditingController();
  final _github = TextEditingController();
  final _linkedin = TextEditingController();
  final _webSitesi = TextEditingController();
  final _ozetTr = TextEditingController();
  final _ozetEn = TextEditingController();
  late final _yazilar = [_adSoyad, _unvan, _eposta, _telefon, _konum, _github, _linkedin, _webSitesi, _ozetTr, _ozetEn];

  List<String> _hedefRoller = [];
  Set<String> _calisma = {};
  List<String> _sehirler = [];
  bool _sehirDegistirebilir = true;

  /// Formun en son veritabanından doldurulduğu profil.
  Profil? _kaynak;
  bool _kaydediliyor = false;

  /// initState sırasında setState çağrılamaz; o anda alanlar doğrudan yazılır.
  bool _kuruluyor = true;

  void _uygula(VoidCallback f) => _kuruluyor ? f() : setState(f);

  @override
  void initState() {
    super.initState();
    ref.listenManual(profilProvider, (_, sonraki) {
      final p = sonraki.value;
      if (sonraki.isLoading && p == null) return;
      // Kullanıcı bir şey değiştirmediyse form veritabanını izler; değiştirdiyse yazdıkları korunur.
      if (_degisti) {
        _uygula(() => _kaynak = p);
      } else {
        _doldur(p);
      }
    }, fireImmediately: true);
    _kuruluyor = false;
    for (final c in _yazilar) {
      c.addListener(_yenile);
    }
  }

  void _yenile() => setState(() {});

  @override
  void dispose() {
    for (final c in _yazilar) {
      c.dispose();
    }
    super.dispose();
  }

  void _doldur(Profil? p) {
    void yaz(TextEditingController c, String? s) {
      if (c.text != (s ?? '')) c.text = s ?? '';
    }

    _uygula(() {
      _kaynak = p;
      yaz(_adSoyad, p?.adSoyad);
      yaz(_unvan, p?.unvan);
      yaz(_eposta, p?.eposta);
      yaz(_telefon, p?.telefon);
      yaz(_konum, p?.konum);
      yaz(_github, p?.github);
      yaz(_linkedin, p?.linkedin);
      yaz(_webSitesi, p?.webSitesi);
      yaz(_ozetTr, p?.ozetTr);
      yaz(_ozetEn, p?.ozetEn);
      _hedefRoller = [...?p?.hedefRoller];
      _calisma = {...?p?.calismaSekilleri};
      _sehirler = [...?p?.sehirler];
      _sehirDegistirebilir = p?.sehirDegistirmeyeAcik ?? true;
    });
  }

  /// Formdaki değerler (CV yolları hariç; onlar ayrı kaydedilir).
  Map<String, Object> _formdaki() => {
    'adSoyad': _adSoyad.text,
    'unvan': _unvan.text,
    'eposta': _eposta.text,
    'telefon': _telefon.text,
    'konum': _konum.text,
    'github': _github.text,
    'linkedin': _linkedin.text,
    'webSitesi': _webSitesi.text,
    'ozetTr': _ozetTr.text,
    'ozetEn': _ozetEn.text,
    'hedefRoller': _hedefRoller.join('\n'),
    // Sıra önemsiz: her zaman CalismaSekli sırasıyla.
    'calisma': CalismaSekli.values.where((s) => _calisma.contains(s.name)).map((s) => s.name).join(','),
    'sehirler': _sehirler.join('\n'),
    'sehirDegistirebilir': _sehirDegistirebilir,
  };

  Map<String, Object> _kaynaktaki() {
    final p = _kaynak;
    return {
      'adSoyad': p?.adSoyad ?? '',
      'unvan': p?.unvan ?? '',
      'eposta': p?.eposta ?? '',
      'telefon': p?.telefon ?? '',
      'konum': p?.konum ?? '',
      'github': p?.github ?? '',
      'linkedin': p?.linkedin ?? '',
      'webSitesi': p?.webSitesi ?? '',
      'ozetTr': p?.ozetTr ?? '',
      'ozetEn': p?.ozetEn ?? '',
      'hedefRoller': (p?.hedefRoller ?? const []).join('\n'),
      'calisma': CalismaSekli.values.where((s) => (p?.calismaSekilleri ?? const []).contains(s.name)).map((s) => s.name).join(','),
      'sehirler': (p?.sehirler ?? const []).join('\n'),
      'sehirDegistirebilir': p?.sehirDegistirmeyeAcik ?? true,
    };
  }

  bool get _degisti {
    final a = _formdaki(), b = _kaynaktaki();
    return a.keys.any((k) => a[k] != b[k]);
  }

  Future<void> _kaydet() async {
    if (!(_form.currentState?.validate() ?? false)) {
      bildir(context, 'Kaydedilmedi: işaretli alanları düzelt.');
      return;
    }
    // "github.com/x" gibi adresler tamamlanır ve formda da öyle görünür.
    for (final c in [_github, _linkedin, _webSitesi]) {
      final tam = Dogrula.adresiTamamla(c.text);
      if (tam != c.text) c.text = tam;
    }
    setState(() => _kaydediliyor = true);
    try {
      await ref.read(profilDeposuProvider).profiliKaydet(
        KariyerProfiliCompanion(
          adSoyad: Value(_adSoyad.text.trim()),
          unvan: Value(_unvan.text.trim()),
          eposta: Value(_eposta.text.trim()),
          telefon: Value(_telefon.text.trim()),
          konum: Value(_konum.text.trim()),
          github: Value(_github.text.trim()),
          linkedin: Value(_linkedin.text.trim()),
          webSitesi: Value(_webSitesi.text.trim()),
          ozetTr: Value(_ozetTr.text.trim()),
          ozetEn: Value(_ozetEn.text.trim()),
          hedefRoller: Value(_hedefRoller),
          calismaSekilleri: Value(CalismaSekli.values.where((s) => _calisma.contains(s.name)).map((s) => s.name).toList()),
          sehirler: Value(_sehirler),
          sehirDegistirmeyeAcik: Value(_sehirDegistirebilir),
        ),
      );
      // Kırpılan boşluklar formda da gitsin; böylece form yeniden "değişmemiş" olur.
      if (mounted) {
        for (final c in _yazilar) {
          if (c.text != c.text.trim()) c.text = c.text.trim();
        }
        bildir(context, 'Profil kaydedildi.');
      }
    } finally {
      if (mounted) setState(() => _kaydediliyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final degisti = _degisti;
    return Form(
      key: _form,
      child: SayfaIskeleti(
        baslik: KariyerEkrani.baslik,
        ustBolum: widget.ustBolum,
        icerik: [
          _kimlikBolumu(),
          _hedefBolumu(),
          _tanitimBolumu(),
          const BecerilerBolumu(),
          const ProjelerBolumu(),
          const CvBolumu(),
        ],
        altCubuk: AnimatedSize(
          duration: Hareket.orta,
          curve: Hareket.egri,
          child: degisti
              ? _KaydetCubugu(kaydediliyor: _kaydediliyor, kaydet: _kaydet, vazgec: () => _doldur(_kaynak))
              : const SizedBox(width: double.infinity),
        ),
      ),
    );
  }

  Widget _ikiSutun(List<Widget> alanlar) => LayoutBuilder(
    builder: (context, c) {
      final iki = c.maxWidth > 640;
      final genislik = iki ? (c.maxWidth - Olcu.ogeArasi) / 2 : c.maxWidth;
      return Wrap(
        spacing: Olcu.ogeArasi,
        runSpacing: Olcu.ogeArasi,
        children: [for (final a in alanlar) SizedBox(width: genislik, child: a)],
      );
    },
  );

  Widget _kimlikBolumu() => BolumKarti(
    baslik: 'Kimlik ve iletişim',
    aciklama: 'Mailin imzasında ve CV dışındaki her yerde bu bilgiler kullanılır.',
    child: _ikiSutun([
      MetinAlani(etiket: 'Ad soyad', controller: _adSoyad, dogrula: Dogrula.zorunlu),
      MetinAlani(etiket: 'Unvan', controller: _unvan, ipucu: 'Full Stack Developer'),
      MetinAlani(etiket: 'E-posta', controller: _eposta, dogrula: Dogrula.eposta),
      MetinAlani(etiket: 'Telefon', controller: _telefon, ipucu: '+90 5xx xxx xx xx'),
      MetinAlani(etiket: 'Konum', controller: _konum, ipucu: 'Türkiye'),
      MetinAlani(etiket: 'Web sitesi', controller: _webSitesi, dogrula: Dogrula.adres),
      MetinAlani(etiket: 'GitHub', controller: _github, dogrula: Dogrula.adres),
      MetinAlani(etiket: 'LinkedIn', controller: _linkedin, dogrula: Dogrula.adres),
    ]),
  );

  Widget _hedefBolumu() => BolumKarti(
    baslik: 'Hedef',
    aciklama: 'Eşleşme puanı ve ilan süzgeçleri bunlara göre çalışır.',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EtiketGirisi(
          etiket: 'Hedef roller',
          etiketler: _hedefRoller,
          ipucu: 'Rol yaz, Enter\'a bas',
          degisti: (l) => setState(() => _hedefRoller = l),
        ),
        const SizedBox(height: 20),
        Text('Çalışma şekli', style: Yazi.yardimci.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in CalismaSekli.values)
              SecimCipi(
                metin: s.ad,
                secili: _calisma.contains(s.name),
                degisti: (v) => setState(() => v ? _calisma.add(s.name) : _calisma.remove(s.name)),
              ),
          ],
        ),
        const SizedBox(height: 20),
        EtiketGirisi(
          etiket: 'Tercih edilen şehirler',
          etiketler: _sehirler,
          ipucu: _sehirler.isEmpty ? 'Boş bırakılırsa her şehir uygun' : 'Şehir yaz, Enter\'a bas',
          degisti: (l) => setState(() => _sehirler = l),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Şehir değiştirmeye açığım', style: Yazi.govdeKalin),
                  Text('Açıksa ilanın şehri puanı düşürmez.', style: Yazi.yardimci),
                ],
              ),
            ),
            Switch(
              value: _sehirDegistirebilir,
              onChanged: (v) => setState(() => _sehirDegistirebilir = v),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _tanitimBolumu() => BolumKarti(
    baslik: 'Kısa tanıtım',
    aciklama: 'Başvuru maillerinde kullanılır; ilanın diline göre biri seçilir. Yalnızca gerçek bilgiler.',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MetinAlani(etiket: 'Türkçe', controller: _ozetTr, satir: 4, yardim: _kelimeSayisi(_ozetTr.text)),
        const SizedBox(height: Olcu.ogeArasi),
        MetinAlani(etiket: 'İngilizce', controller: _ozetEn, satir: 4, yardim: _kelimeSayisi(_ozetEn.text)),
      ],
    ),
  );

  static String _kelimeSayisi(String s) {
    final n = s.trim().isEmpty ? 0 : s.trim().split(RegExp(r'\s+')).length;
    return '$n kelime';
  }
}

class _KaydetCubugu extends StatelessWidget {
  const _KaydetCubugu({required this.kaydediliyor, required this.kaydet, required this.vazgec});

  final bool kaydediliyor;
  final VoidCallback kaydet;
  final VoidCallback vazgec;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: Olcu.sayfaYatay, vertical: 12),
    decoration: BoxDecoration(color: Renk.yuzey, border: Border(top: BorderSide(color: Renk.cizgi))),
    child: Row(
      children: [
        Container(width: 8, height: 8, decoration: const BoxDecoration(color: Renk.uyari, shape: BoxShape.circle)),
        const SizedBox(width: 10),
        Expanded(child: Text('Kaydedilmemiş değişiklikler var.', style: Yazi.govdeKalin)),
        Dugme(metin: 'Vazgeç', tur: DugmeTuru.sade, onPressed: kaydediliyor ? null : vazgec),
        const SizedBox(width: 8),
        Dugme(metin: 'Kaydet', simge: LucideIcons.check, yukleniyor: kaydediliyor, onPressed: kaydet),
      ],
    ),
  );
}

/// Beceriler: tıklayınca düzenlenir; seviye üç noktayla gösterilir.
class BecerilerBolumu extends ConsumerWidget {
  const BecerilerBolumu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final beceriler = ref.watch(becerilerProvider).value ?? const <Beceri>[];
    return BolumKarti(
      baslik: 'Beceriler',
      aciklama: 'İlanlardaki teknolojiler bunlarla ve başka yazılışlarıyla eşleştirilir. Düzenlemek için tıkla.',
      sag: Dugme(
        metin: 'Beceri ekle',
        simge: LucideIcons.plus,
        tur: DugmeTuru.ikincil,
        onPressed: () => beceriDiyalogu(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (beceriler.isEmpty)
            Text('Henüz beceri yok.', style: Yazi.yardimci)
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final b in beceriler) _BeceriCipi(beceri: b)],
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final s in BeceriSeviyesi.values.reversed) ...[
                SeviyeNoktalari(seviye: s.deger),
                const SizedBox(width: 6),
                Text(s.ad, style: Yazi.yardimci),
                const SizedBox(width: 18),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _BeceriCipi extends StatelessWidget {
  const _BeceriCipi({required this.beceri});
  final Beceri beceri;

  @override
  Widget build(BuildContext context) {
    final seviye = BeceriSeviyesi.degerden(beceri.seviye);
    return Tooltip(
      message: beceri.esAnlamlilar.isEmpty ? seviye.ad : '${seviye.ad} · ${beceri.esAnlamlilar.join(', ')}',
      child: Semantics(
        button: true,
        label: '${beceri.ad}, ${seviye.ad}. Düzenle',
        excludeSemantics: true,
        child: Dokunulabilir(
          onTap: () => beceriDiyalogu(context, beceri: beceri),
          builder: (context, uzerinde, _) => AnimatedContainer(
            duration: Hareket.hizli,
            padding: const EdgeInsets.fromLTRB(12, 7, 10, 7),
            decoration: BoxDecoration(
              color: uzerinde ? Renk.yuzey2 : Renk.zemin,
              borderRadius: BorderRadius.circular(Olcu.dugmeKosesi),
              border: Border.all(color: uzerinde ? Renk.alanKenari : Renk.cizgi),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(beceri.ad, style: Yazi.govdeKalin.copyWith(fontSize: 14)),
                const SizedBox(width: 10),
                SeviyeNoktalari(seviye: beceri.seviye),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// ●●○ biçiminde seviye.
class SeviyeNoktalari extends StatelessWidget {
  const SeviyeNoktalari({super.key, required this.seviye});
  final int seviye;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 1; i <= 3; i++)
        Container(
          width: 6,
          height: 6,
          margin: const EdgeInsets.only(left: 3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i <= seviye ? Renk.ikinci : Renk.soluk.withValues(alpha: 0.3),
          ),
        ),
    ],
  );
}

/// Öne çıkan projeler: mailde en uygun ikisi seçilip kullanılır (bölüm 4.6).
class ProjelerBolumu extends ConsumerWidget {
  const ProjelerBolumu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projeler = ref.watch(projelerProvider).value ?? const <Proje>[];
    return BolumKarti(
      baslik: 'Öne çıkan projeler',
      aciklama: 'Her maile ilana en uygun iki proje eklenir. Kısa ve abartısız yaz.',
      sag: Dugme(
        metin: 'Proje ekle',
        simge: LucideIcons.plus,
        tur: DugmeTuru.ikincil,
        onPressed: () => projeDiyalogu(context),
      ),
      child: projeler.isEmpty
          ? Text('Henüz proje yok.', style: Yazi.yardimci)
          : Column(children: [for (final p in projeler) _ProjeSatiri(proje: p)]),
    );
  }
}

class _ProjeSatiri extends StatelessWidget {
  const _ProjeSatiri({required this.proje});
  final Proje proje;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Semantics(
      button: true,
      label: '${proje.ad}. Düzenle',
      child: Dokunulabilir(
        onTap: () => projeDiyalogu(context, proje: proje),
        basincaKucul: false,
        builder: (context, uzerinde, _) => AnimatedContainer(
          duration: Hareket.hizli,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: uzerinde ? Renk.yuzey2 : Renk.zemin,
            borderRadius: BorderRadius.circular(Olcu.dugmeKosesi + 2),
            border: Border.all(color: uzerinde ? Renk.alanKenari : Renk.cizgi),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(proje.ad, style: Yazi.bolumBasligi)),
                  if (proje.baglanti.isNotEmpty) ...[
                    Icon(LucideIcons.link, size: 14, color: Renk.soluk),
                    const SizedBox(width: 6),
                    Text(proje.baglanti.replaceFirst(RegExp('^https?://'), ''), style: Yazi.yardimci),
                    const SizedBox(width: 12),
                  ],
                  Icon(LucideIcons.pencil, size: 15, color: uzerinde ? Renk.yazi : Renk.soluk),
                ],
              ),
              if (proje.teknolojiler.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [for (final t in proje.teknolojiler) EtiketCipi(metin: t, vurgulu: true)],
                ),
              ],
              if (proje.anlatimTr.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(proje.anlatimTr, style: Yazi.yardimci.copyWith(color: Renk.yazi), maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
              if (proje.anlatimEn.isEmpty || proje.anlatimTr.isEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  proje.anlatimTr.isEmpty ? 'Türkçe anlatım eksik.' : 'İngilizce anlatım eksik.',
                  style: Yazi.yardimci.copyWith(color: Renk.uyari),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

/// CV dosyaları (bölüm 6): mailin ekine ilan diline göre biri konur.
class CvBolumu extends ConsumerWidget {
  const CvBolumu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profil = ref.watch(profilProvider).value;
    return BolumKarti(
      baslik: 'CV dosyaları',
      aciklama: 'Başvuru mailine ilanın diline göre biri eklenir.',
      child: Column(
        children: [
          _CvSatiri(
            ad: 'Türkçe CV',
            yol: profil?.cvTr ?? '',
            sec: (y) => ref.read(profilDeposuProvider).profiliKaydet(KariyerProfiliCompanion(cvTr: Value(y))),
          ),
          const SizedBox(height: 10),
          _CvSatiri(
            ad: 'İngilizce CV',
            yol: profil?.cvEn ?? '',
            sec: (y) => ref.read(profilDeposuProvider).profiliKaydet(KariyerProfiliCompanion(cvEn: Value(y))),
          ),
        ],
      ),
    );
  }
}

class _CvSatiri extends ConsumerWidget {
  const _CvSatiri({required this.ad, required this.yol, required this.sec});

  final String ad;
  final String yol;
  final Future<void> Function(String yol) sec;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bulundu = yol.isNotEmpty && File(yol).existsSync();
    final masaustu = ref.read(masaustuProvider);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Renk.zemin,
        borderRadius: BorderRadius.circular(Olcu.dugmeKosesi + 2),
        border: Border.all(color: Renk.cizgi),
      ),
      child: Row(
        children: [
          Icon(bulundu ? LucideIcons.fileText : LucideIcons.fileX, size: 22, color: bulundu ? Renk.ikinci : Renk.uyari),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ad, style: Yazi.govdeKalin),
                const SizedBox(height: 2),
                Text(
                  yol.isEmpty ? 'Dosya seçilmedi.' : (bulundu ? yol : 'Dosya bulunamadı: $yol'),
                  style: Yazi.yardimci.copyWith(color: bulundu ? Renk.soluk : Renk.uyari),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (bulundu) ...[
            SimgeDugmesi(simge: LucideIcons.externalLink, ipucu: 'Aç', onPressed: () => masaustu.ac(yol)),
            const SizedBox(width: 6),
          ],
          Dugme(
            metin: yol.isEmpty ? 'Seç' : 'Değiştir',
            simge: LucideIcons.folderOpen,
            tur: DugmeTuru.ikincil,
            onPressed: () async {
              final secilen = await masaustu.dosyaSec(turAdi: 'PDF', uzantilar: ['pdf']);
              if (secilen == null) return;
              await sec(secilen);
              if (context.mounted) bildir(context, '$ad güncellendi.');
            },
          ),
        ],
      ),
    );
  }
}
