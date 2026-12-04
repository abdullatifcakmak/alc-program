import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/veritabani/veritabani.dart';
import '../../../core/veritabani/veritabani_saglayici.dart';
import '../firmalar/firma_puani.dart';
import '../firmalar/firma_veri.dart';
import '../ilanlar/eslesme.dart';
import '../ilanlar/ilan_veri.dart';
import '../ilanlar/tarama.dart';
import '../veri/kariyer_tablolari.dart';
import 'dil.dart';
import 'taslak_veri.dart';
import 'yazi_ayarlari.dart';
import 'yazi_ureticiler.dart';

/// İlanın (ve taslağının) dili: metinden tahmin; anlaşılmazsa Türkiye kaynağıysa Türkçe.
String ilanDili(Ilan i) => MetinDili.tahmin(
  '${i.baslik}\n${i.aciklama}',
  varsayilan: FirmaDeposu.turkiyeKaynaklari.contains(i.kaynak) ? MetinDili.turkce : MetinDili.ingilizce,
);

/// Taslak yazımının sonucu: açılacak taslak (varsa) ve kullanıcıya söylenecek söz.
class TaslakSonucu {
  const TaslakSonucu({this.id, required this.mesaj, this.yeni = false});
  final int? id;
  final String mesaj;
  final bool yeni;
}

/// Bir üreticinin denemesi: yazdığı metin ya da hatası.
class DenemeSonucu {
  const DenemeSonucu({this.metin = '', this.hata = ''});
  final String metin;
  final String hata;
}

/// Taslakları yazar (bölüm 4.6): üreticiler sırayla denenir, ilk çalışan kullanılır. Durum: şu an
/// yazılan hedefler (`ilan:5`, `firma:3`, `taslak:7`), ekranlar bekleme göstersin diye.
class TaslakYazici extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  TaslakDeposu get _depo => ref.read(taslakDeposuProvider);

  Future<TaslakSonucu> ilanIcin(int ilanId) async {
    final var_ = await _depo.ilanTaslagi(ilanId);
    if (var_ != null) return TaslakSonucu(id: var_.id, mesaj: 'Bu ilan için taslak zaten var.');
    return _calis('ilan:$ilanId', () async {
      final ilan = await ref.read(ilanDeposuProvider).bul(ilanId);
      if (ilan == null) return const TaslakSonucu(mesaj: 'İlan bulunamadı.');
      final h = await _hazirla();
      if (h.hata != null) return TaslakSonucu(mesaj: h.hata!);
      final istek = _ilanIstegi(h, ilan);
      final alici = await _ilanAlicisi(ilan);
      final yazi = await _yaz(istek);
      final id = await _depo.ekle(
        KariyerTaslaklariCompanion.insert(
          tur: TaslakTuru.ilan.name,
          ilanId: Value(ilan.id),
          pozisyon: Value(istek.pozisyon),
          firmaAdi: Value(istek.firmaAdi),
          alici: Value(alici.$1),
          aliciKaynagi: Value(alici.$2),
          konu: Value(taslakKonusu(istek.tur, istek.dil, istek.pozisyon, h.profil!.adSoyad)),
          govde: Value(yazi.govde),
          dil: Value(istek.dil),
          cvDili: Value(istek.dil),
          ureten: Value(yazi.ureten),
          uretimNotu: Value(yazi.not),
          olusturma: DateTime(0),
          guncelleme: DateTime(0),
        ),
      );
      return TaslakSonucu(id: id, mesaj: yazi.mesaj, yeni: true);
    });
  }

  Future<TaslakSonucu> firmaIcin(int firmaId) async {
    final var_ = await _depo.firmaTaslagi(firmaId);
    if (var_ != null) return TaslakSonucu(id: var_.id, mesaj: 'Bu firma için açık başvuru taslağı zaten var.');
    return _calis('firma:$firmaId', () async {
      final f = await ref.read(firmaDeposuProvider).bul(firmaId);
      if (f == null) return const TaslakSonucu(mesaj: 'Firma bulunamadı.');
      final h = await _hazirla();
      if (h.hata != null) return TaslakSonucu(mesaj: h.hata!);
      final istek = _firmaIstegi(h, f, MetinDili.turkce);
      final yazi = await _yaz(istek);
      final e = f.epostalar.firstOrNull;
      final id = await _depo.ekle(
        KariyerTaslaklariCompanion.insert(
          tur: TaslakTuru.acikBasvuru.name,
          firmaId: Value(f.id),
          pozisyon: Value(istek.pozisyon),
          firmaAdi: Value(f.ad),
          alici: Value(e?.adres ?? ''),
          aliciKaynagi: Value(e?.sayfa ?? ''),
          konu: Value(taslakKonusu(istek.tur, istek.dil, istek.pozisyon, h.profil!.adSoyad)),
          govde: Value(yazi.govde),
          dil: Value(istek.dil),
          cvDili: Value(istek.dil),
          ureten: Value(yazi.ureten),
          uretimNotu: Value(yazi.not),
          olusturma: DateTime(0),
          guncelleme: DateTime(0),
        ),
      );
      return TaslakSonucu(id: id, mesaj: yazi.mesaj, yeni: true);
    });
  }

  /// Metni yeniden yazar ([dil] verilirse o dilde). [sadece] verilirse yalnızca o üretici denenir;
  /// çalışmazsa eski metin kalır.
  Future<TaslakSonucu> yenidenYaz(int taslakId, {String? dil, String? sadece}) => _calis('taslak:$taslakId', () async {
    final t = await _depo.bul(taslakId);
    if (t == null) return const TaslakSonucu(mesaj: 'Taslak bulunamadı.');
    final h = await _hazirla();
    if (h.hata != null) return TaslakSonucu(id: t.id, mesaj: h.hata!);
    final hedefDil = dil ?? t.dil;
    final YaziIstegi istek;
    final ilan = t.ilanId == null ? null : await ref.read(ilanDeposuProvider).bul(t.ilanId!);
    final firma = t.firmaId == null ? null : await ref.read(firmaDeposuProvider).bul(t.firmaId!);
    if (TaslakTuru.adindan(t.tur) == TaslakTuru.acikBasvuru && firma != null) {
      istek = _firmaIstegi(h, firma, hedefDil);
    } else if (ilan != null) {
      istek = _ilanIstegi(h, ilan, dil: hedefDil);
    } else {
      // İlan ya da firma silinmiş: saklanan pozisyon ve firma adıyla.
      istek = YaziIstegi(
        tur: TaslakTuru.adindan(t.tur),
        dil: hedefDil,
        profil: h.profil!,
        beceriler: h.beceriler,
        projeler: h.projeler,
        pozisyon: t.pozisyon,
        firmaAdi: t.firmaAdi,
      );
    }
    final yazi = await _yaz(istek, sadece: sadece);
    if (yazi.govde.isEmpty) return TaslakSonucu(id: t.id, mesaj: '${yazi.mesaj} Metin değişmedi.');
    await _depo.yeniMetin(
      t.id,
      konu: taslakKonusu(istek.tur, hedefDil, istek.pozisyon, h.profil!.adSoyad),
      govde: yazi.govde,
      dil: hedefDil,
      ureten: yazi.ureten,
      not: yazi.not,
    );
    return TaslakSonucu(id: t.id, mesaj: yazi.mesaj);
  });

  /// Ayarlar'daki "Dene": profilinle örnek bir ilana [kimlik] üreticisiyle mail yazar; kaydetmez.
  Future<DenemeSonucu> dene(String kimlik) async {
    final h = await _hazirla();
    if (h.hata != null) return DenemeSonucu(hata: h.hata!);
    final istek = YaziIstegi(
      tur: TaslakTuru.ilan,
      dil: MetinDili.turkce,
      profil: h.profil!,
      beceriler: h.beceriler,
      projeler: h.projeler,
      pozisyon: h.profil!.hedefRoller.firstOrNull ?? 'Yazılım Geliştirici',
      firmaAdi: 'Örnek Firma',
      ilanMetni: 'Ekibimize ${h.beceriler.take(3).map((b) => b.ad).join(', ')} bilen, yeni mezun ya da 0-2 yıl deneyimli bir geliştirici arıyoruz.',
      eslesenler: h.beceriler.take(3).map((b) => b.ad).toList(),
    );
    try {
      final u = (await _ureticiler(sadece: kimlik)).single;
      return DenemeSonucu(metin: await u.yaz(istek));
    } on UreticiHatasi catch (e) {
      return DenemeSonucu(hata: e.mesaj);
    } catch (e) {
      return DenemeSonucu(hata: 'Beklenmeyen hata: $e');
    }
  }

  Future<TaslakSonucu> _calis(String anahtar, Future<TaslakSonucu> Function() is_) async {
    if (state.contains(anahtar)) return const TaslakSonucu(mesaj: 'Bu taslak şu anda yazılıyor.');
    state = {...state, anahtar};
    try {
      return await is_();
    } finally {
      if (ref.mounted) state = {...state}..remove(anahtar);
    }
  }

  Future<_Hazirlik> _hazirla() async {
    final db = ref.read(veritabaniProvider);
    final profil = await db.select(db.kariyerProfili).getSingleOrNull();
    if (profil == null || profil.adSoyad.trim().isEmpty) {
      return const _Hazirlik(hata: 'Önce Profil\'de adını ve soyadını yaz: konu satırında ve imzada kullanılıyor.');
    }
    return _Hazirlik(
      profil: profil,
      beceriler: await (db.select(db.kariyerBecerileri)..orderBy([(b) => OrderingTerm.asc(b.sira)])).get(),
      projeler: await (db.select(db.kariyerProjeleri)..orderBy([(p) => OrderingTerm.asc(p.sira)])).get(),
    );
  }

  YaziIstegi _ilanIstegi(_Hazirlik h, Ilan i, {String? dil}) {
    final metin = IlanMetni.ilandan(i);
    final sonuc = EslesmeHesaplayici(profil: h.profil, beceriler: h.beceriler).hesapla(metin);
    return YaziIstegi(
      tur: TaslakTuru.ilan,
      dil: dil ?? ilanDili(i),
      profil: h.profil!,
      beceriler: h.beceriler,
      projeler: h.projeler,
      pozisyon: i.baslik,
      firmaAdi: i.firma,
      ilanMetni: i.aciklama.isEmpty ? '${i.baslik}\n${i.konum}\n${i.etiketler.join(', ')}' : i.aciklama,
      eslesenler: sonuc.eslesenler,
    );
  }

  YaziIstegi _firmaIstegi(_Hazirlik h, Firma f, String dil) {
    final p = h.profil!;
    final sonuc = FirmaPuanlayici(profil: p, beceriler: h.beceriler).hesapla(f);
    return YaziIstegi(
      tur: TaslakTuru.acikBasvuru,
      dil: dil,
      profil: p,
      beceriler: h.beceriler,
      projeler: h.projeler,
      pozisyon: p.unvan.trim().isNotEmpty
          ? p.unvan.trim()
          : p.hedefRoller.firstOrNull ?? (dil == MetinDili.turkce ? 'Yazılım Geliştirici' : 'Software Developer'),
      firmaAdi: f.ad,
      firmaTeknolojileri: f.teknolojiler,
      firmaTanitimi: f.aciklama,
      firmaSehri: f.sehir,
      eslesenler: sonuc.eslesenler,
    );
  }

  /// İlanın metninde adres varsa o; yoksa firmasının sitesinde bulunan; o da yoksa boş ("Linkten başvur").
  Future<(String, String)> _ilanAlicisi(Ilan i) async {
    if (i.epostalar.isNotEmpty) return (i.epostalar.first, 'İlan metninde');
    final f = FirmaDizini(await ref.read(firmaDeposuProvider).tumu()).bul(i.firma);
    final e = f?.epostalar.firstOrNull;
    return e == null ? ('', '') : (e.adres, e.sayfa);
  }

  Future<List<YaziUretici>> _ureticiler({String? sadece}) async {
    final a = await ref.read(yaziAyarlariProvider.future);
    final kimlikler = sadece != null ? [sadece] : a.denenecekler;
    return [
      for (final k in kimlikler)
        switch (k) {
          'claude' => ClaudeKoduUretici(yol: await ref.read(claudeYoluProvider.future), calistir: ref.read(komutCalistiriciProvider)),
          'gemini' => GeminiUretici(
            istemci: ref.read(httpIstemciProvider),
            anahtar: await ref.read(yaziAyarlariProvider.notifier).geminiAnahtariniOku(),
            model: a.geminiModel,
          ),
          _ => const SablonUretici(),
        },
    ];
  }

  /// Üreticileri sırayla dener. [sadece] verilip o üretici çalışmazsa metin boş döner.
  Future<_Yazi> _yaz(YaziIstegi istek, {String? sadece}) async {
    final notlar = <String>[];
    for (final u in await _ureticiler(sadece: sadece)) {
      try {
        final govde = await u.yaz(istek);
        final not = notlar.join(' · ');
        return _Yazi(govde: govde, ureten: u.kimlik, not: not, mesaj: 'Taslak ${u.ad} ile yazıldı.${not.isEmpty ? '' : ' ($not)'}');
      } on UreticiHatasi catch (e) {
        notlar.add('${u.ad}: ${e.mesaj}');
      } catch (e) {
        notlar.add('${u.ad}: beklenmeyen hata ($e)');
      }
    }
    return _Yazi(govde: '', ureten: '', not: notlar.join(' · '), mesaj: '${notlar.join(' · ')}.');
  }
}

final taslakYaziciProvider = NotifierProvider<TaslakYazici, Set<String>>(TaslakYazici.new);

class _Hazirlik {
  const _Hazirlik({this.profil, this.beceriler = const [], this.projeler = const [], this.hata});
  final Profil? profil;
  final List<Beceri> beceriler;
  final List<Proje> projeler;
  final String? hata;
}

class _Yazi {
  const _Yazi({required this.govde, required this.ureten, required this.not, required this.mesaj});
  final String govde;
  final String ureten;
  final String not;
  final String mesaj;
}
