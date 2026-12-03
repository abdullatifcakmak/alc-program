import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/veritabani/veritabani.dart';
import '../profil/profil_veri.dart';
import '../veri/kariyer_tablolari.dart';
import '../firmalar/firma_veri.dart';
import 'eslesme.dart';
import 'ilan_veri.dart';
import 'kaynaklar/kaynaklar.dart';
import 'metin_araclari.dart';

class PuanliIlan {
  const PuanliIlan(this.ilan, this.sonuc);
  final Ilan ilan;
  final EslesmeSonucu sonuc;
}

enum IlanSiralamasi {
  puan('Puana göre'),
  yeni('En yeni');

  const IlanSiralamasi(this.ad);
  final String ad;
}

/// İlanlar ekranının süzgeçleri; sekme değişince kaybolmasın diye burada durur.
class IlanSuzgeci {
  const IlanSuzgeci({
    this.arama = '',
    this.sekiller = const {},
    this.kaynak,
    this.enAzPuan = 0,
    this.epostalilar = false,
    this.gizlenenler = false,
    this.siralama = IlanSiralamasi.puan,
  });

  /// Başlık, firma, konum ve metinde aranır.
  final String arama;

  /// Boşsa hepsi.
  final Set<CalismaSekli> sekiller;

  /// Kaynak kimliği; null ise hepsi.
  final String? kaynak;
  final int enAzPuan;

  /// Yalnızca e-postayla başvurulabilenler: ilan metninde ya da firmasının sitesinde adres olanlar.
  final bool epostalilar;

  /// Yalnızca gizlenenler (gizlenenler normalde görünmez).
  final bool gizlenenler;
  final IlanSiralamasi siralama;

  bool get varsayilanMi => arama.isEmpty && sekiller.isEmpty && kaynak == null && enAzPuan == 0 && !epostalilar && !gizlenenler;

  IlanSuzgeci copyWith({
    String? arama,
    Set<CalismaSekli>? sekiller,
    String? Function()? kaynak,
    int? enAzPuan,
    bool? epostalilar,
    bool? gizlenenler,
    IlanSiralamasi? siralama,
  }) => IlanSuzgeci(
    arama: arama ?? this.arama,
    sekiller: sekiller ?? this.sekiller,
    kaynak: kaynak != null ? kaynak() : this.kaynak,
    enAzPuan: enAzPuan ?? this.enAzPuan,
    epostalilar: epostalilar ?? this.epostalilar,
    gizlenenler: gizlenenler ?? this.gizlenenler,
    siralama: siralama ?? this.siralama,
  );

  /// [firmaEpostasiVar]: ilanın firmasının sitesinde e-posta bulundu mu.
  bool uyuyor(PuanliIlan p, {bool firmaEpostasiVar = false}) {
    final i = p.ilan;
    if (i.gizli != gizlenenler) return false;
    if (kaynak != null && i.kaynak != kaynak) return false;
    if (p.sonuc.puan < enAzPuan) return false;
    if (epostalilar && i.epostalar.isEmpty && !firmaEpostasiVar) return false;
    if (sekiller.isNotEmpty) {
      final s = p.sonuc.calismaSekli;
      // Çalışma şekli anlaşılamayan ilan süzgeçte kaybolmasın: her seçimde görünür.
      if (s != null && !sekiller.contains(s)) return false;
    }
    final a = MetinAraclari.kucukHarf(arama.trim());
    if (a.isNotEmpty) {
      final metin = MetinAraclari.kucukHarf('${i.baslik}\n${i.firma}\n${i.konum}\n${i.etiketler.join(' ')}\n${i.aciklama}');
      if (!a.split(RegExp(r'\s+')).every(metin.contains)) return false;
    }
    return true;
  }
}

class IlanSuzgeciYonetici extends Notifier<IlanSuzgeci> {
  @override
  IlanSuzgeci build() => const IlanSuzgeci();

  void degistir(IlanSuzgeci Function(IlanSuzgeci) f) => state = f(state);
  void temizle() => state = IlanSuzgeci(siralama: state.siralama);
}

final ilanSuzgeciProvider = NotifierProvider<IlanSuzgeciYonetici, IlanSuzgeci>(IlanSuzgeciYonetici.new);

/// Profil ya da beceriler değişince boşalan önbellek: ilan → (ilgili mi, puan).
final _puanOnbellegiProvider = Provider<Map<String, (bool, EslesmeSonucu)>>((ref) {
  ref.watch(profilProvider);
  ref.watch(becerilerProvider);
  return {};
});

/// Profille ilgili ilanlar, puanlarıyla. Elle eklenenler her zaman görünür; taranan ilanlardan
/// profille ilgisi olmayanlar (profil değiştiyse önceden kaydedilmiş olanlar dahil) listelenmez.
/// Puan yalnızca ilan ya da profil değişince yeniden hesaplanır.
final puanliIlanlarProvider = Provider<AsyncValue<List<PuanliIlan>>>((ref) {
  final ilanlar = ref.watch(ilanlarProvider);
  final profil = ref.watch(profilProvider);
  final beceriler = ref.watch(becerilerProvider);
  if (ilanlar.hasError) return AsyncValue.error(ilanlar.error!, ilanlar.stackTrace!);
  if (!ilanlar.hasValue || !profil.hasValue || !beceriler.hasValue) return const AsyncValue.loading();

  final onbellek = ref.watch(_puanOnbellegiProvider);
  final hesap = EslesmeHesaplayici(profil: profil.value, beceriler: beceriler.value!);
  final sonuc = <PuanliIlan>[];
  for (final i in ilanlar.value!) {
    final (ilgili, puan) = onbellek.putIfAbsent('${i.id}|${i.baslik.hashCode}|${i.aciklama.hashCode}|${i.calismaSekli}', () {
      final metin = IlanMetni.ilandan(i);
      return (i.kaynak == elleKaynak || hesap.ilgiliMi(metin), hesap.hesapla(metin));
    });
    if (ilgili) sonuc.add(PuanliIlan(i, puan));
  }
  return AsyncValue.data(sonuc);
});

/// Süzgeçten geçen ilanlar, seçilen sıraya göre.
final suzulmusIlanlarProvider = Provider<AsyncValue<List<PuanliIlan>>>((ref) {
  final s = ref.watch(ilanSuzgeciProvider);
  final dizin = ref.watch(firmaDiziniProvider);
  return ref.watch(puanliIlanlarProvider).whenData((l) {
    final sonuc = l.where((p) => s.uyuyor(p, firmaEpostasiVar: s.epostalilar && ilanFirmaEpostasi(dizin, p.ilan) != null)).toList();
    if (s.siralama == IlanSiralamasi.puan) {
      sonuc.sort((a, b) {
        final p = b.sonuc.puan.compareTo(a.sonuc.puan);
        return p != 0 ? p : b.ilan.bulunmaTarihi.compareTo(a.ilan.bulunmaTarihi);
      });
    } else {
      DateTime t(PuanliIlan p) => p.ilan.yayinTarihi ?? p.ilan.bulunmaTarihi;
      sonuc.sort((a, b) => t(b).compareTo(t(a)));
    }
    return sonuc;
  });
});

/// İlanlar sekmesine son bakış; sekme açılınca güncellenir. "Yeni" işareti ve ana sayfa özeti buna göre.
class SonBakis extends AsyncNotifier<DateTime?> {
  @override
  Future<DateTime?> build() => ref.watch(ilanDeposuProvider).sonBakis();

  Future<void> simdiBakildi(DateTime t) async {
    await ref.read(ilanDeposuProvider).sonBakisiYaz(t);
    state = AsyncValue.data(t);
  }
}

final sonBakisProvider = AsyncNotifierProvider<SonBakis, DateTime?>(SonBakis.new);

/// Ana sayfadaki Kariyer Masası kartında: "12 yeni ilan".
final yeniIlanOzetiProvider = Provider<String?>((ref) {
  final ilanlar = ref.watch(puanliIlanlarProvider).value;
  final son = ref.watch(sonBakisProvider);
  if (ilanlar == null || !son.hasValue) return null;
  final n = ilanlar.where((p) => !p.ilan.gizli && (son.value == null || p.ilan.bulunmaTarihi.isAfter(son.value!))).length;
  return n == 0 ? null : '$n yeni ilan';
});
