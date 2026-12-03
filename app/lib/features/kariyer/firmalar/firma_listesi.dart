import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/veritabani/veritabani.dart';
import '../ilanlar/ilan_listesi.dart';
import '../ilanlar/metin_araclari.dart';
import '../profil/profil_veri.dart';
import '../veri/kariyer_tablolari.dart';
import 'firma_puani.dart';
import 'firma_veri.dart';

class PuanliFirma {
  const PuanliFirma(this.firma, this.sonuc, this.ilanlar);
  final Firma firma;
  final FirmaSonucu sonuc;

  /// Bu firmanın listedeki (profille ilgili) ilanları.
  final List<Ilan> ilanlar;

  FirmaDurumu get durum => FirmaDurumu.adindan(firma.durum);
}

enum FirmaSiralamasi {
  puan('Puana göre'),
  alfabe('Ada göre');

  const FirmaSiralamasi(this.ad);
  final String ad;
}

class FirmaSuzgeci {
  const FirmaSuzgeci({
    this.arama = '',
    this.sehir,
    this.durum,
    this.epostalilar = false,
    this.ilanlilar = false,
    this.incelenenler = false,
    this.siralama = FirmaSiralamasi.puan,
  });

  final String arama;

  /// null: hepsi.
  final String? sehir;

  /// null: geçilenler dışındakiler.
  final FirmaDurumu? durum;
  final bool epostalilar;
  final bool ilanlilar;

  /// Yalnızca sitesi incelenmiş olanlar.
  final bool incelenenler;
  final FirmaSiralamasi siralama;

  bool get varsayilanMi => arama.isEmpty && sehir == null && durum == null && !epostalilar && !ilanlilar && !incelenenler;

  FirmaSuzgeci copyWith({
    String? arama,
    String? Function()? sehir,
    FirmaDurumu? Function()? durum,
    bool? epostalilar,
    bool? ilanlilar,
    bool? incelenenler,
    FirmaSiralamasi? siralama,
  }) => FirmaSuzgeci(
    arama: arama ?? this.arama,
    sehir: sehir != null ? sehir() : this.sehir,
    durum: durum != null ? durum() : this.durum,
    epostalilar: epostalilar ?? this.epostalilar,
    ilanlilar: ilanlilar ?? this.ilanlilar,
    incelenenler: incelenenler ?? this.incelenenler,
    siralama: siralama ?? this.siralama,
  );

  bool uyuyor(PuanliFirma p) {
    final f = p.firma;
    if (durum == null ? p.durum == FirmaDurumu.gecildi : p.durum != durum) return false;
    if (sehir != null && MetinAraclari.kucukHarf(f.sehir) != MetinAraclari.kucukHarf(sehir!)) return false;
    if (epostalilar && f.epostalar.isEmpty) return false;
    if (ilanlilar && p.ilanlar.isEmpty) return false;
    if (incelenenler && (f.incelemeTarihi == null || f.incelemeHatasi.isNotEmpty)) return false;
    final a = MetinAraclari.kucukHarf(arama.trim());
    if (a.isNotEmpty) {
      final metin = MetinAraclari.kucukHarf('${f.ad}\n${f.sehir}\n${f.sektor}\n${f.webSitesi}\n${f.teknolojiler.join(' ')}\n${f.aciklama}');
      if (!a.split(RegExp(r'\s+')).every(metin.contains)) return false;
    }
    return true;
  }
}

class FirmaSuzgeciYonetici extends Notifier<FirmaSuzgeci> {
  @override
  FirmaSuzgeci build() => const FirmaSuzgeci();

  void degistir(FirmaSuzgeci Function(FirmaSuzgeci) f) => state = f(state);
  void temizle() => state = FirmaSuzgeci(siralama: state.siralama);
}

final firmaSuzgeciProvider = NotifierProvider<FirmaSuzgeciYonetici, FirmaSuzgeci>(FirmaSuzgeciYonetici.new);

/// Bütün firmalar, puanlarıyla ve listedeki ilanlarıyla.
final puanliFirmalarProvider = Provider<AsyncValue<List<PuanliFirma>>>((ref) {
  final firmalar = ref.watch(firmalarProvider);
  final ilanlar = ref.watch(puanliIlanlarProvider);
  final profil = ref.watch(profilProvider);
  final beceriler = ref.watch(becerilerProvider);
  if (firmalar.hasError) return AsyncValue.error(firmalar.error!, firmalar.stackTrace!);
  if (!firmalar.hasValue || !ilanlar.hasValue || !profil.hasValue || !beceriler.hasValue) return const AsyncValue.loading();

  final dizin = ref.watch(firmaDiziniProvider);
  final firmaIlanlari = <int, List<Ilan>>{};
  for (final p in ilanlar.value!) {
    final f = dizin.bul(p.ilan.firma);
    if (f != null && !p.ilan.gizli) firmaIlanlari.putIfAbsent(f.id, () => []).add(p.ilan);
  }
  final puanlayici = FirmaPuanlayici(profil: profil.value, beceriler: beceriler.value!);
  return AsyncValue.data([
    for (final f in firmalar.value!)
      PuanliFirma(f, puanlayici.hesapla(f, ilanSayisi: firmaIlanlari[f.id]?.length ?? 0), firmaIlanlari[f.id] ?? const []),
  ]);
});

final suzulmusFirmalarProvider = Provider<AsyncValue<List<PuanliFirma>>>((ref) {
  final s = ref.watch(firmaSuzgeciProvider);
  return ref.watch(puanliFirmalarProvider).whenData((l) {
    final sonuc = l.where(s.uyuyor).toList();
    if (s.siralama == FirmaSiralamasi.puan) {
      sonuc.sort((a, b) {
        final p = b.sonuc.puan.compareTo(a.sonuc.puan);
        return p != 0 ? p : a.firma.ad.compareTo(b.firma.ad);
      });
    } else {
      sonuc.sort((a, b) => MetinAraclari.kucukHarf(a.firma.ad).compareTo(MetinAraclari.kucukHarf(b.firma.ad)));
    }
    return sonuc;
  });
});

/// Listede görünen şehirler (süzgeç için), en çok firması olan önce.
final firmaSehirleriProvider = Provider<List<String>>((ref) {
  final sayac = <String, int>{};
  for (final f in ref.watch(firmalarProvider).value ?? const <Firma>[]) {
    if (f.sehir.isNotEmpty) sayac[f.sehir] = (sayac[f.sehir] ?? 0) + 1;
  }
  return (sayac.keys.toList()..sort((a, b) => sayac[b]!.compareTo(sayac[a]!))).take(8).toList();
});
