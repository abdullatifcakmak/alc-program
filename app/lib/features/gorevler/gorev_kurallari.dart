import 'package:intl/intl.dart';

import '../../core/veritabani/veritabani.dart';
import '../kariyer/ilanlar/metin_araclari.dart';
import 'veri/gorev_tablolari.dart';

/// Tarih yardımcıları: görevlerde gün, saat dilimi düşünmeden yerel takvime göre sayılır.
abstract final class Gun {
  static DateTime basi(DateTime t) => DateTime(t.year, t.month, t.day);
  static bool ayni(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  /// [b]'nin günü [a]'nın gününden kaç gün sonra (yaz saatinden etkilenmez).
  static int fark(DateTime a, DateTime b) => DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

  static DateTime ekle(DateTime t, int gun) => DateTime(t.year, t.month, t.day + gun, t.hour, t.minute);

  /// Ayın son günü.
  static int aySonu(int yil, int ay) => DateTime(yil, ay + 1, 0).day;

  /// Ay ekler; gün o ayda yoksa ayın son günü (31 Ocak + 1 ay = 28/29 Şubat).
  static DateTime ayEkle(DateTime t, int ay) {
    final hedef = DateTime(t.year, t.month + ay);
    return DateTime(hedef.year, hedef.month, t.day.clamp(1, aySonu(hedef.year, hedef.month)), t.hour, t.minute);
  }

  static const kisaGunler = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

  /// "Bugün", "Yarın", "Dün", "Cuma" (bu hafta içindeyse) ya da "25 Ara" / "25 Ara 2027".
  static String ad(DateTime t, DateTime simdi) {
    final f = fark(simdi, t);
    if (f == 0) return 'Bugün';
    if (f == 1) return 'Yarın';
    if (f == -1) return 'Dün';
    if (f > 1 && f < 7) return DateFormat('EEEE', 'tr').format(t);
    return DateFormat(t.year == simdi.year ? 'd MMM' : 'd MMM y', 'tr').format(t);
  }

  static String saat(DateTime t) => DateFormat('HH:mm').format(t);
}

/// Tekrar kuralı (bölüm 11). Veritabanında kısa bir kodla durur: `gun:1`, `haftaici`, `hafta:2:1,3`, `ay:1`, `yil:1`.
class Tekrar {
  const Tekrar(this.tur, {this.aralik = 1, this.gunler = const {}});

  final TekrarTuru tur;

  /// Her kaç günde/haftada/ayda/yılda bir.
  final int aralik;

  /// Haftalık tekrarda günler (1 pazartesi … 7 pazar); boşsa görevin kendi günü.
  final Set<int> gunler;

  static const gunluk = Tekrar(TekrarTuru.gun);
  static const haftaici = Tekrar(TekrarTuru.haftaici);
  static const haftalik = Tekrar(TekrarTuru.hafta);
  static const aylik = Tekrar(TekrarTuru.ay);
  static const yillik = Tekrar(TekrarTuru.yil);

  String get kod => switch (tur) {
    TekrarTuru.haftaici => 'haftaici',
    TekrarTuru.hafta => 'hafta:$aralik${gunler.isEmpty ? '' : ':${(gunler.toList()..sort()).join(',')}'}',
    _ => '${tur.name}:$aralik',
  };

  static Tekrar? coz(String kod) {
    final p = kod.trim().split(':');
    if (p.first.isEmpty) return null;
    if (p.first == 'haftaici') return haftaici;
    final tur = TekrarTuru.values.where((t) => t.name == p.first).firstOrNull;
    if (tur == null) return null;
    final aralik = (p.length > 1 ? int.tryParse(p[1]) ?? 1 : 1).clamp(1, 999);
    final gunler = p.length > 2 ? p[2].split(',').map(int.tryParse).whereType<int>().where((g) => g >= 1 && g <= 7).toSet() : <int>{};
    return Tekrar(tur, aralik: aralik, gunler: gunler);
  }

  /// "Her gün", "Her 2 haftada bir: Pzt, Çar", "Hafta içi her gün".
  String get ad {
    if (tur == TekrarTuru.haftaici) return 'Hafta içi her gün';
    final birim = switch (tur) {
      TekrarTuru.gun => 'gün',
      TekrarTuru.hafta => 'hafta',
      TekrarTuru.ay => 'ay',
      _ => 'yıl',
    };
    final temel = aralik == 1 ? 'Her $birim' : 'Her $aralik ${birim}da bir'.replaceAll('günda', 'günde');
    if (tur == TekrarTuru.hafta && gunler.isNotEmpty) {
      return '$temel: ${(gunler.toList()..sort()).map((g) => Gun.kisaGunler[g - 1]).join(', ')}';
    }
    return temel;
  }

  /// [t]'den sonraki ilk tekrar (saat korunur).
  DateTime sonraki(DateTime t) {
    switch (tur) {
      case TekrarTuru.gun:
        return Gun.ekle(t, aralik);
      case TekrarTuru.haftaici:
        var s = Gun.ekle(t, 1);
        while (s.weekday > 5) {
          s = Gun.ekle(s, 1);
        }
        return s;
      case TekrarTuru.hafta:
        if (gunler.isEmpty) return Gun.ekle(t, 7 * aralik);
        final sirali = gunler.toList()..sort();
        final buHafta = sirali.where((g) => g > t.weekday).firstOrNull;
        if (buHafta != null) return Gun.ekle(t, buHafta - t.weekday);
        final haftaBasi = Gun.ekle(t, 1 - t.weekday);
        return Gun.ekle(haftaBasi, 7 * aralik + sirali.first - 1);
      case TekrarTuru.ay:
        return Gun.ayEkle(t, aralik);
      case TekrarTuru.yil:
        return Gun.ayEkle(t, 12 * aralik);
    }
  }

  @override
  bool operator ==(Object other) => other is Tekrar && other.kod == kod;
  @override
  int get hashCode => kod.hashCode;
  @override
  String toString() => kod;
}

enum TekrarTuru { gun, haftaici, hafta, ay, yil }

/// Görev hakkında sık sorulanlar.
extension GorevBilgisi on Gorev {
  Oncelik get onceligi => Oncelik.degerden(oncelik);
  Tekrar? get tekrari => Tekrar.coz(tekrar);

  /// Saatliyse saati geçmiş, saatsizse günü geçmiş ve tamamlanmamış.
  bool gecikmis(DateTime simdi) {
    final t = sonTarih;
    if (t == null || tamamlandi) return false;
    return saatVar ? t.isBefore(simdi) : Gun.fark(simdi, t) < 0;
  }

  bool bugunMu(DateTime simdi) => sonTarih != null && Gun.ayni(sonTarih!, simdi);

  /// Bugün planında: son tarihi bugün ya da geçmiş, veya bugün "Bugün'e ekle" denmiş.
  bool bugununMu(DateTime simdi) =>
      (sonTarih != null && Gun.fark(simdi, sonTarih!) <= 0) || (bugunTarihi != null && Gun.ayni(bugunTarihi!, simdi));

  bool bugunePlanlandi(DateTime simdi) => bugunTarihi != null && Gun.ayni(bugunTarihi!, simdi);
}

/// Sol sütundaki görünümler.
enum GorunumTuru {
  bugun('Bugün'),
  yaklasan('Yaklaşan'),
  onemli('Önemli'),
  planli('Planlanmış'),
  tumu('Tümü'),
  gelenKutusu('Gelen kutusu'),
  tamamlanan('Tamamlananlar'),
  liste('Liste'),
  etiket('Etiket');

  const GorunumTuru(this.ad);
  final String ad;
}

/// Açık görünüm: tür ve (liste ya da etiketse) hangisi.
class Gorunum {
  const Gorunum(this.tur, {this.listeId, this.etiket});
  const Gorunum.liste(int id) : this(GorunumTuru.liste, listeId: id);
  const Gorunum.etiketli(String e) : this(GorunumTuru.etiket, etiket: e);

  final GorunumTuru tur;
  final int? listeId;
  final String? etiket;

  /// Adresteki sorgu: `gorunum=bugun`, `liste=3`, `etiket=ev`.
  Map<String, String> get sorgu => switch (tur) {
    GorunumTuru.liste => {'liste': '$listeId'},
    GorunumTuru.etiket => {'etiket': etiket!},
    _ => {'gorunum': tur.name},
  };

  static Gorunum sorgudan(Map<String, String> q) {
    final liste = int.tryParse(q['liste'] ?? '');
    if (liste != null) return Gorunum.liste(liste);
    final etiket = q['etiket'];
    if (etiket != null && etiket.isNotEmpty) return Gorunum.etiketli(etiket);
    return Gorunum(GorunumTuru.values.where((t) => t.name == q['gorunum'] && t != GorunumTuru.liste && t != GorunumTuru.etiket).firstOrNull ?? GorunumTuru.bugun);
  }

  /// Bu görünümde açık (tamamlanmamış) görev mi?
  bool icerir(Gorev g, DateTime simdi) {
    if (tur == GorunumTuru.tamamlanan) return g.tamamlandi;
    return switch (tur) {
      GorunumTuru.bugun => g.bugununMu(simdi),
      GorunumTuru.yaklasan => g.sonTarih != null && Gun.fark(simdi, g.sonTarih!) <= 7,
      GorunumTuru.onemli => g.onceligi == Oncelik.yuksek,
      GorunumTuru.planli => g.sonTarih != null,
      GorunumTuru.tumu => true,
      GorunumTuru.gelenKutusu => g.listeId == null,
      GorunumTuru.liste => g.listeId == listeId,
      GorunumTuru.etiket => g.etiketler.any((e) => MetinAraclari.kucukHarf(e) == MetinAraclari.kucukHarf(etiket!)),
      GorunumTuru.tamamlanan => g.tamamlandi,
    };
  }

  /// Görünümün altında "Tamamlananlar (N)" olarak gösterilecek görevler: bugün tamamlananlar (Bugün'de)
  /// ya da listenin tamamlananları (listede).
  bool tamamlananiniGosterir(Gorev g, DateTime simdi) {
    if (!g.tamamlandi) return false;
    return switch (tur) {
      GorunumTuru.bugun => g.tamamlanma != null && Gun.ayni(g.tamamlanma!, simdi),
      GorunumTuru.liste || GorunumTuru.gelenKutusu || GorunumTuru.etiket => Gorunum(tur, listeId: listeId, etiket: etiket).icerir(
        g.copyWith(tamamlandi: false),
        simdi,
      ),
      _ => false,
    };
  }

  @override
  bool operator ==(Object other) => other is Gorunum && other.tur == tur && other.listeId == listeId && other.etiket == etiket;
  @override
  int get hashCode => Object.hash(tur, listeId, etiket);
}

enum Siralama {
  akilli('Akıllı'),
  sonTarih('Son tarih'),
  oncelik('Öncelik'),
  eklenme('Eklenme'),
  alfabe('Ad');

  const Siralama(this.ad);
  final String ad;

  static Siralama adindan(String? s) => values.where((v) => v.name == s).firstOrNull ?? akilli;

  int karsilastir(Gorev a, Gorev b, DateTime simdi) {
    int tarih(Gorev x, Gorev y) {
      if (x.sonTarih == null && y.sonTarih == null) return 0;
      if (x.sonTarih == null) return 1;
      if (y.sonTarih == null) return -1;
      // Saatsiz görev günün sonunda sayılır: aynı gün saatliler önce.
      DateTime an(Gorev g) => g.saatVar ? g.sonTarih! : Gun.basi(g.sonTarih!).add(const Duration(hours: 23, minutes: 59));
      return an(x).compareTo(an(y));
    }

    int sonra(int r, int Function() s) => r != 0 ? r : s();
    final ilkEklenen = a.olusturma.compareTo(b.olusturma) != 0 ? a.olusturma.compareTo(b.olusturma) : a.id.compareTo(b.id);
    return switch (this) {
      Siralama.akilli => sonra(
        (b.gecikmis(simdi) ? 1 : 0) - (a.gecikmis(simdi) ? 1 : 0),
        () => sonra(tarih(a, b), () => sonra(b.oncelik.compareTo(a.oncelik), () => ilkEklenen)),
      ),
      Siralama.sonTarih => sonra(tarih(a, b), () => sonra(b.oncelik.compareTo(a.oncelik), () => ilkEklenen)),
      Siralama.oncelik => sonra(b.oncelik.compareTo(a.oncelik), () => sonra(tarih(a, b), () => ilkEklenen)),
      Siralama.eklenme => -ilkEklenen,
      Siralama.alfabe => sonra(MetinAraclari.kucukHarf(a.baslik).compareTo(MetinAraclari.kucukHarf(b.baslik)), () => ilkEklenen),
    };
  }
}

/// Ekranda bir başlık altında toplanan görevler ("Gecikmiş", "Yarın").
class GorevGrubu {
  const GorevGrubu(this.baslik, this.gorevler, {this.uyari = false});
  final String baslik;
  final List<Gorev> gorevler;
  final bool uyari;
}

/// Görünümün içeriği: açık görevler (gerekirse gruplu) ve altta tamamlananlar.
class GorunumIcerigi {
  const GorunumIcerigi(this.gruplar, this.tamamlananlar);
  final List<GorevGrubu> gruplar;
  final List<Gorev> tamamlananlar;

  int get acikSayisi => gruplar.fold(0, (t, g) => t + g.gorevler.length);
}

abstract final class GorunumHesabi {
  /// [arama] doluysa görünüm yerine bütün görevlerde arar (başlık, not, etiket, adımlar).
  static GorunumIcerigi hesapla({
    required List<Gorev> gorevler,
    required Gorunum gorunum,
    required DateTime simdi,
    Siralama siralama = Siralama.akilli,
    String arama = '',
    Map<int, List<GorevAdimi>> adimlar = const {},
  }) {
    int sirala(Gorev a, Gorev b) => siralama.karsilastir(a, b, simdi);
    final q = MetinAraclari.kucukHarf(arama.trim());
    if (q.isNotEmpty) {
      bool uyar(Gorev g) => [g.baslik, g.notlar, ...g.etiketler, ...?adimlar[g.id]?.map((a) => a.baslik)].any((s) => MetinAraclari.kucukHarf(s).contains(q));
      final bulunan = gorevler.where(uyar).toList();
      return GorunumIcerigi(
        [GorevGrubu('Arama sonuçları', bulunan.where((g) => !g.tamamlandi).toList()..sort(sirala))],
        bulunan.where((g) => g.tamamlandi).toList()..sort((a, b) => (b.tamamlanma ?? b.guncelleme).compareTo(a.tamamlanma ?? a.guncelleme)),
      );
    }

    if (gorunum.tur == GorunumTuru.tamamlanan) {
      final liste = gorevler.where((g) => g.tamamlandi).toList()
        ..sort((a, b) => (b.tamamlanma ?? b.guncelleme).compareTo(a.tamamlanma ?? a.guncelleme));
      final gruplar = <String, List<Gorev>>{};
      for (final g in liste) {
        gruplar.putIfAbsent(Gun.ad(g.tamamlanma ?? g.guncelleme, simdi), () => []).add(g);
      }
      return GorunumIcerigi([for (final e in gruplar.entries) GorevGrubu(e.key, e.value)], const []);
    }

    final acik = gorevler.where((g) => !g.tamamlandi && gorunum.icerir(g, simdi)).toList()..sort(sirala);
    final tamamlanan = gorevler.where((g) => gorunum.tamamlananiniGosterir(g, simdi)).toList()
      ..sort((a, b) => (b.tamamlanma ?? b.guncelleme).compareTo(a.tamamlanma ?? a.guncelleme));

    // Tarihe göre gruplanan görünümler; sıralama akıllı ya da son tarih değilse gruplanmaz.
    final tarihli = gorunum.tur == GorunumTuru.yaklasan || gorunum.tur == GorunumTuru.planli;
    if (tarihli && (siralama == Siralama.akilli || siralama == Siralama.sonTarih)) {
      return GorunumIcerigi(_tariheGore(acik, simdi, haftaya: gorunum.tur == GorunumTuru.yaklasan), tamamlanan);
    }
    if (gorunum.tur == GorunumTuru.bugun) {
      final gecikmis = acik.where((g) => g.gecikmis(simdi) && !g.bugunMu(simdi)).toList();
      final bugun = acik.where((g) => !gecikmis.contains(g)).toList();
      return GorunumIcerigi([
        if (gecikmis.isNotEmpty) GorevGrubu('Gecikmiş', gecikmis, uyari: true),
        GorevGrubu('Bugün', bugun),
      ], tamamlanan);
    }
    return GorunumIcerigi([GorevGrubu('', acik)], tamamlanan);
  }

  static List<GorevGrubu> _tariheGore(List<Gorev> gorevler, DateTime simdi, {required bool haftaya}) {
    final gruplar = <String, List<Gorev>>{};
    String anahtar(Gorev g) {
      final f = Gun.fark(simdi, g.sonTarih!);
      if (f < 0) return 'Gecikmiş';
      if (haftaya || f <= 1) return f <= 1 ? Gun.ad(g.sonTarih!, simdi) : '${Gun.ad(g.sonTarih!, simdi)} · ${DateFormat('d MMM', 'tr').format(g.sonTarih!)}';
      if (f < 7) return 'Bu hafta';
      if (f < 30) return 'Bu ay';
      return 'Daha sonra';
    }

    for (final g in gorevler) {
      gruplar.putIfAbsent(anahtar(g), () => []).add(g);
    }
    return [for (final e in gruplar.entries) GorevGrubu(e.key, e.value, uyari: e.key == 'Gecikmiş')];
  }

  /// Sol sütundaki sayılar (tamamlanmamış).
  static int sayi(List<Gorev> gorevler, Gorunum g, DateTime simdi) => gorevler.where((x) => !x.tamamlandi && g.icerir(x, simdi)).length;

  /// Bütün tamamlanmamış görevlerdeki etiketler, kullanım sayısına göre.
  static List<(String, int)> etiketler(List<Gorev> gorevler) {
    final sayac = <String, (String, int)>{};
    for (final g in gorevler.where((g) => !g.tamamlandi)) {
      for (final e in g.etiketler) {
        final k = MetinAraclari.kucukHarf(e);
        sayac[k] = (sayac[k]?.$1 ?? e, (sayac[k]?.$2 ?? 0) + 1);
      }
    }
    return sayac.values.toList()..sort((a, b) => b.$2 != a.$2 ? b.$2.compareTo(a.$2) : a.$1.compareTo(b.$1));
  }
}
