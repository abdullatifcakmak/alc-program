import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:enough_mail/enough_mail.dart' as em;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/saat.dart';
import '../../../core/veritabani/veritabani.dart';
import '../../../core/veritabani/veritabani_saglayici.dart';
import '../firmalar/firma_adlari.dart';
import '../ilanlar/metin_araclari.dart';
import '../veri/kariyer_tablolari.dart';
import 'basvuru_veri.dart';
import 'gonderim_ayarlari.dart';

/// Gelen kutusundaki bir mailin zarfı: kimden, ne zaman, konu, kimlik. Gövde okunmaz.
class GelenMail {
  const GelenMail({
    required this.uid,
    required this.kimden,
    this.kimdenAdi = '',
    this.konu = '',
    required this.tarih,
    this.mesajKimligi = '',
  });

  final int uid;
  final String kimden;
  final String kimdenAdi;
  final String konu;
  final DateTime tarih;
  final String mesajKimligi;
}

/// Bir okumanın sonucu: yeni mailler ve bir sonraki okumada nereden devam edileceği.
class GelenKutusuSonucu {
  const GelenKutusuSonucu({required this.mailler, this.uidGecerliligi, this.sonUid});
  final List<GelenMail> mailler;
  final int? uidGecerliligi;
  final int? sonUid;
}

class GelenKutusuHatasi implements Exception {
  const GelenKutusuHatasi(this.mesaj);
  final String mesaj;
  @override
  String toString() => mesaj;
}

/// Gelen kutusunu okuyan (bölüm 4.8 · 6). Testlerde sahtesi kullanılır.
abstract class GelenKutusu {
  /// [since] gününden bu yana gelen mailler; [sonUid] verilirse (ve kutu değişmediyse) yalnızca ondan sonrakiler.
  Future<GelenKutusuSonucu> oku({
    required String eposta,
    required String sifre,
    required DateTime since,
    int? uidGecerliligi,
    int? sonUid,
  });
}

/// Gmail'in gelen kutusunu IMAP ile **salt okunur** açar (EXAMINE): mailler okunmuş sayılmaz,
/// hiçbir şey silinmez ya da taşınmaz. Yalnızca zarf (ENVELOPE) okunur, gövde indirilmez.
class GmailGelenKutusu implements GelenKutusu {
  const GmailGelenKutusu();

  /// Bir okumada en fazla bu kadar mail (en yeniler).
  static const enCok = 300;

  @override
  Future<GelenKutusuSonucu> oku({
    required String eposta,
    required String sifre,
    required DateTime since,
    int? uidGecerliligi,
    int? sonUid,
  }) async {
    final c = em.ImapClient(defaultResponseTimeout: const Duration(seconds: 40));
    try {
      await c.connectToServer('imap.gmail.com', 993, isSecure: true);
      try {
        await c.login(eposta, sifre);
      } on em.ImapException {
        throw const GelenKutusuHatasi('Gmail girişi reddedildi: Gmail adresini ve uygulama şifresini kontrol et.');
      }
      final kutu = await c.examineMailbox(
        em.Mailbox(encodedName: 'INBOX', encodedPath: 'INBOX', flags: [], pathSeparator: '/'),
      );
      final ayniKutu = uidGecerliligi != null && kutu.uidValidity == uidGecerliligi && sonUid != null;
      final tarih = DateFormat('d-MMM-y', 'en_US').format(since);
      final ara = await c.uidSearchMessages(searchCriteria: ayniKutu ? 'UID ${sonUid + 1}:* SINCE $tarih' : 'SINCE $tarih');
      var uidler = ara.matchingSequence?.toList() ?? const <int>[];
      // "n:*" en azından son maili döndürür; zaten okunanlar ayıklanır.
      if (ayniKutu) uidler = uidler.where((u) => u > sonUid).toList();
      uidler.sort();
      if (uidler.length > enCok) uidler = uidler.sublist(uidler.length - enCok);
      final yeniSon = uidler.isEmpty ? (ayniKutu ? sonUid : null) : uidler.last;
      if (uidler.isEmpty) return GelenKutusuSonucu(mailler: const [], uidGecerliligi: kutu.uidValidity, sonUid: yeniSon);

      final f = await c.uidFetchMessages(em.MessageSequence.fromIds(uidler, isUid: true), '(UID ENVELOPE)');
      final mailler = <GelenMail>[];
      for (final m in f.messages) {
        final z = m.envelope;
        final kimden = z?.from?.firstOrNull ?? z?.sender;
        if (z == null || kimden == null || m.uid == null) continue;
        mailler.add(
          GelenMail(
            uid: m.uid!,
            kimden: kimden.email,
            kimdenAdi: kimden.personalName ?? '',
            konu: z.subject ?? '',
            tarih: (z.date ?? DateTime.now()).toLocal(),
            mesajKimligi: z.messageId ?? '',
          ),
        );
      }
      return GelenKutusuSonucu(mailler: mailler, uidGecerliligi: kutu.uidValidity, sonUid: yeniSon);
    } on GelenKutusuHatasi {
      rethrow;
    } on SocketException {
      throw const GelenKutusuHatasi('Gmail\'e bağlanılamadı; internet bağlantını kontrol et.');
    } on TimeoutException {
      throw const GelenKutusuHatasi('Gmail zamanında cevap vermedi; sonra yeniden denenecek.');
    } on em.ImapException catch (e) {
      throw GelenKutusuHatasi('Gelen kutusu okunamadı: ${e.message ?? e}');
    } finally {
      try {
        if (c.isLoggedIn) await c.logout();
      } catch (_) {}
      try {
        await c.disconnect();
      } catch (_) {}
    }
  }
}

final gelenKutusuProvider = Provider<GelenKutusu>((ref) => const GmailGelenKutusu());

/// Gelen maili bir başvuruya bağlar (bölüm 4.8): önce başvurulan adresten gelen, sonra aynı firmanın
/// alan adından gelen (ücretsiz e-posta servisleri hariç), sonra konusu başvurunun konusuna cevap olan.
/// Yalnızca e-postayla yapılmış ve maille önce gönderilmiş başvurular aday olur.
abstract final class CevapEslestirici {
  static final _onEk = RegExp(r'^\s*(re|ynt|yanıt|cevap|fw|fwd|ilt|aw|sv|wg|tr)\s*(\[\d+\])?\s*:\s*', caseSensitive: false);

  /// "Re: Ynt: Başvuru: X" → "başvuru: x"
  static String konuKoku(String konu) {
    var k = konu.trim();
    while (_onEk.hasMatch(k)) {
      k = k.replaceFirst(_onEk, '');
    }
    return MetinAraclari.kucukHarf(k).replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String alanAdi(String adres) {
    final i = adres.lastIndexOf('@');
    return i < 0 ? '' : adres.substring(i + 1).trim().toLowerCase();
  }

  static bool _ayniAlan(String a, String b) => a.isNotEmpty && (a == b || a.endsWith('.$b') || b.endsWith('.$a'));

  /// Otomatik cevaplayıcılar ve teslim edilemedi bildirimleri bağlanmaz.
  static bool _sistem(String adres) => RegExp(r'^(mailer-daemon|postmaster|no-?reply|do-?not-?reply)@', caseSensitive: false).hasMatch(adres);

  static (Basvuru, CevapEslesmesi)? eslestir(Iterable<Basvuru> basvurular, GelenMail m, {required String kendiAdresim}) {
    final kimden = m.kimden.trim().toLowerCase();
    if (kimden.isEmpty || kimden == kendiAdresim.trim().toLowerCase() || _sistem(kimden)) return null;
    final adaylar = basvurular
        .where(
          (b) =>
              BasvuruYontemi.adindan(b.yontem) == BasvuruYontemi.eposta &&
              b.alici.isNotEmpty &&
              !m.tarih.isBefore(b.tarih.subtract(const Duration(minutes: 5))),
        )
        .toList()
      ..sort((a, b) => b.tarih.compareTo(a.tarih));
    final alan = alanAdi(kimden);
    final kok = konuKoku(m.konu);

    for (final b in adaylar) {
      if (b.alici.trim().toLowerCase() == kimden) return (b, CevapEslesmesi.adres);
    }
    if (!FirmaAdlari.ucretsizEposta.contains(alan)) {
      final ayniFirma = adaylar.where((b) => _ayniAlan(alanAdi(b.alici), alan)).toList();
      if (ayniFirma.isNotEmpty) {
        // Aynı firmaya birden çok başvuru varsa konusu uyan, yoksa en yenisi.
        final konuyla = ayniFirma.where((b) => konuKoku(b.konu) == kok).firstOrNull;
        return (konuyla ?? ayniFirma.first, CevapEslesmesi.alanAdi);
      }
    }
    if (kok.isNotEmpty && _onEk.hasMatch(m.konu)) {
      // Konu "Re:" gibi bir önekle başlıyor ve kökü bir başvurunun konusu.
      for (final b in adaylar) {
        if (konuKoku(b.konu) == kok) return (b, CevapEslesmesi.konu);
      }
    }
    return null;
  }
}

/// Cevaplar için veritabanı işlemleri.
class CevapDeposu {
  CevapDeposu(this._db);
  final Veritabani _db;

  Stream<List<Cevap>> cevaplar() =>
      (_db.select(_db.kariyerCevaplari)..orderBy([(c) => OrderingTerm.desc(c.tarih), (c) => OrderingTerm.desc(c.id)])).watch();
  Future<List<Cevap>> tumu() => _db.select(_db.kariyerCevaplari).get();
  Future<bool> varMi(String mesajKimligi) async =>
      (await (_db.select(_db.kariyerCevaplari)..where((c) => c.mesajKimligi.equals(mesajKimligi))).getSingleOrNull()) != null;
  Future<int> ekle(KariyerCevaplariCompanion c) => _db.into(_db.kariyerCevaplari).insert(c);
  Future<void> gorulduYap(int basvuruId) => (_db.update(_db.kariyerCevaplari)..where((c) => c.basvuruId.equals(basvuruId) & c.goruldu.equals(false)))
      .write(const KariyerCevaplariCompanion(goruldu: Value(true)));
  Future<void> sil(int id) => (_db.delete(_db.kariyerCevaplari)..where((c) => c.id.equals(id))).go();
  Future<void> basvurununkileriSil(int basvuruId) => (_db.delete(_db.kariyerCevaplari)..where((c) => c.basvuruId.equals(basvuruId))).go();
}

final cevapDeposuProvider = Provider<CevapDeposu>((ref) => CevapDeposu(ref.watch(veritabaniProvider)));
final cevaplarProvider = StreamProvider<List<Cevap>>((ref) => ref.watch(cevapDeposuProvider).cevaplar());

/// Görülmemiş cevaplar (sekme rozeti, Özet ve ana sayfa için).
final yeniCevaplarProvider = Provider<List<Cevap>>((ref) => (ref.watch(cevaplarProvider).value ?? const <Cevap>[]).where((c) => !c.goruldu).toList());

/// Gelen kutusu izlemenin durumu.
class GelenKutusuDurumu {
  const GelenKutusuDurumu({this.kontrolEdiliyor = false, this.sonKontrol, this.hata = '', this.sonBulunan = 0});
  final bool kontrolEdiliyor;
  final DateTime? sonKontrol;
  final String hata;

  /// Son kontrolde bulunan yeni cevap sayısı.
  final int sonBulunan;
}

/// Gelen kutusunu düzenli aralıkla kontrol eder (bölüm 4.8): son 90 günde e-postayla yapılmış başvuru
/// varsa, en eskisinin gününden bu yana gelen maillerin zarflarını okur ve cevapları başvurulara bağlar.
/// "Gönderildi" durumundaki başvuru "Cevap geldi" olur; başka durumlar elle değiştiği için dokunulmaz.
class GelenKutusuIzleyici extends Notifier<GelenKutusuDurumu> {
  static const aralik = Duration(minutes: 15);
  static const geriyeGun = 90;
  static const _gecerlilik = 'kariyer.gelen.uid_gecerliligi';
  static const _sonUid = 'kariyer.gelen.son_uid';
  static const _sonKontrol = 'kariyer.gelen.son_kontrol';

  @override
  GelenKutusuDurumu build() {
    unawaited(_sonKontroluOku());
    return const GelenKutusuDurumu();
  }

  Future<void> _sonKontroluOku() async {
    final s = await ref.read(veritabaniProvider).ayarOku(_sonKontrol);
    final t = s == null ? null : DateTime.tryParse(s);
    if (ref.mounted && t != null && state.sonKontrol == null) {
      state = GelenKutusuDurumu(sonKontrol: t, hata: state.hata, kontrolEdiliyor: state.kontrolEdiliyor);
    }
  }

  /// [otomatik]: zamanlayıcıdan; Gmail ayarlı değilse ya da izleme kapalıysa sessizce geçer.
  /// Bulunan yeni cevap sayısını, hata olursa null döner.
  Future<int?> kontrolEt({bool otomatik = false}) async {
    if (state.kontrolEdiliyor) return null;
    final a = await ref.read(gonderimAyarlariProvider.future);
    if (!a.hazir || (otomatik && !a.gelenKutusunuIzle)) {
      if (!otomatik) state = GelenKutusuDurumu(sonKontrol: state.sonKontrol, hata: 'Önce Ayarlar → Gönderim\'de Gmail adresini ve uygulama şifresini gir.');
      return null;
    }
    state = GelenKutusuDurumu(kontrolEdiliyor: true, sonKontrol: state.sonKontrol);
    final db = ref.read(veritabaniProvider);
    final simdi = ref.read(saatProvider)();
    try {
      final sinir = simdi.subtract(const Duration(days: geriyeGun));
      final basvurular = (await ref.read(basvuruDeposuProvider).tumu())
          .where((b) => BasvuruYontemi.adindan(b.yontem) == BasvuruYontemi.eposta && b.tarih.isAfter(sinir))
          .toList();
      var yeni = 0;
      if (basvurular.isNotEmpty) {
        final enEski = basvurular.map((b) => b.tarih).reduce((x, y) => x.isBefore(y) ? x : y);
        final sifre = await ref.read(gonderimAyarlariProvider.notifier).sifreyiOku() ?? '';
        final sonuc = await ref.read(gelenKutusuProvider).oku(
          eposta: a.eposta,
          sifre: sifre,
          since: DateTime(enEski.year, enEski.month, enEski.day),
          uidGecerliligi: int.tryParse(await db.ayarOku(_gecerlilik) ?? ''),
          sonUid: int.tryParse(await db.ayarOku(_sonUid) ?? ''),
        );
        yeni = await _isle(sonuc.mailler, basvurular, a.eposta, simdi);
        if (sonuc.uidGecerliligi != null) await db.ayarYaz(_gecerlilik, '${sonuc.uidGecerliligi}');
        if (sonuc.sonUid != null) await db.ayarYaz(_sonUid, '${sonuc.sonUid}');
      }
      await db.ayarYaz(_sonKontrol, simdi.toIso8601String());
      if (ref.mounted) state = GelenKutusuDurumu(sonKontrol: simdi, sonBulunan: yeni);
      return yeni;
    } on GelenKutusuHatasi catch (e) {
      if (ref.mounted) state = GelenKutusuDurumu(sonKontrol: state.sonKontrol, hata: e.mesaj);
      return null;
    } catch (e) {
      if (ref.mounted) state = GelenKutusuDurumu(sonKontrol: state.sonKontrol, hata: 'Gelen kutusu okunamadı: $e');
      return null;
    }
  }

  Future<int> _isle(List<GelenMail> mailler, List<Basvuru> basvurular, String kendiAdresim, DateTime simdi) async {
    final cevaplar = ref.read(cevapDeposuProvider);
    final depo = ref.read(basvuruDeposuProvider);
    final guncel = {for (final b in basvurular) b.id: b};
    var yeni = 0;
    for (final m in [...mailler]..sort((x, y) => x.tarih.compareTo(y.tarih))) {
      final e = CevapEslestirici.eslestir(guncel.values, m, kendiAdresim: kendiAdresim);
      if (e == null) continue;
      final (b, neden) = e;
      final kimlik = m.mesajKimligi.isNotEmpty ? m.mesajKimligi : 'uid:${m.uid}:${m.tarih.millisecondsSinceEpoch}';
      if (await cevaplar.varMi(kimlik)) continue;
      final degisir = BasvuruDurumu.adindan(b.durum) == BasvuruDurumu.gonderildi;
      await ref.read(veritabaniProvider).transaction(() async {
        await cevaplar.ekle(
          KariyerCevaplariCompanion.insert(
            basvuruId: b.id,
            kimden: m.kimden.trim(),
            kimdenAdi: Value(m.kimdenAdi.trim()),
            konu: Value(m.konu.trim()),
            tarih: m.tarih,
            mesajKimligi: kimlik,
            eslesme: neden.name,
            durumuDegistirdi: Value(degisir),
            bulunma: simdi,
          ),
        );
        if (degisir) {
          await depo.durumYaz(b.id, BasvuruDurumu.cevapGeldi, tarih: m.tarih);
          guncel[b.id] = b.copyWith(durum: BasvuruDurumu.cevapGeldi.name);
        }
      });
      yeni++;
    }
    return yeni;
  }

  /// "Bu cevap bu başvuruya ait değil": kayıt silinir; başvuruyu bu cevap "Cevap geldi" yaptıysa
  /// ve başka cevap kalmadıysa durum "Gönderildi"ye döner.
  Future<void> yanlisEslesme(Cevap c) async {
    final cevaplar = ref.read(cevapDeposuProvider);
    final depo = ref.read(basvuruDeposuProvider);
    await ref.read(veritabaniProvider).transaction(() async {
      await cevaplar.sil(c.id);
      final kalan = (await cevaplar.tumu()).where((x) => x.basvuruId == c.basvuruId);
      final b = await depo.bul(c.basvuruId);
      if (c.durumuDegistirdi && kalan.isEmpty && b != null && BasvuruDurumu.adindan(b.durum) == BasvuruDurumu.cevapGeldi) {
        await depo.durumYaz(b.id, BasvuruDurumu.gonderildi, tarih: b.tarih);
      }
    });
  }
}

final gelenKutusuIzleyiciProvider = NotifierProvider<GelenKutusuIzleyici, GelenKutusuDurumu>(GelenKutusuIzleyici.new);

/// Ana sayfadaki Kariyer Masası kartı: "2 yeni cevap · 12 yeni ilan".
String? kariyerOzeti(int yeniCevap, String? ilanOzeti) {
  final parcalar = [if (yeniCevap > 0) '$yeniCevap yeni cevap', ?ilanOzeti];
  return parcalar.isEmpty ? null : parcalar.join(' · ');
}
