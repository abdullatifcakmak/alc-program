import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../../core/saat.dart';
import '../../../core/veritabani/veritabani.dart';
import '../../../core/veritabani/veritabani_saglayici.dart';
import '../../../shared/alan.dart';
import '../ilanlar/ilan_veri.dart';
import '../taslaklar/dil.dart';
import '../taslaklar/taslak_veri.dart';
import '../taslaklar/yazi_ureticiler.dart';
import '../veri/kariyer_tablolari.dart';
import 'basvuru_veri.dart';
import 'gonderim_ayarlari.dart';
import 'mail_gonderici.dart';

/// Mailler arasındaki bekleme; testlerde beklemeden geçilir.
final beklemeProvider = Provider<Future<void> Function(Duration)>((ref) => (d) => Future<void>.delayed(d));
final rastgeleProvider = Provider<Random>((ref) => Random());
final dosyaVarMiProvider = Provider<bool Function(String)>((ref) => (yol) => File(yol).existsSync());

/// Gönderim sırasının durumu.
class GonderimDurumu {
  const GonderimDurumu({this.sira = const [], this.gonderilen, this.sonraki, this.mesaj = '', this.hata = false});

  /// Bekleyen taslaklar (gönderilen hariç), gidecekleri sırayla.
  final List<int> sira;

  /// Şu anda gönderilen taslak.
  final int? gonderilen;

  /// Mailler arası beklemede: sıradakinin gideceği zaman.
  final DateTime? sonraki;

  /// Son olay ("… gönderildi" ya da hata).
  final String mesaj;
  final bool hata;

  bool get bos => sira.isEmpty && gonderilen == null;
  int get adet => sira.length + (gonderilen == null ? 0 : 1);
  bool icinde(int taslakId) => gonderilen == taslakId || sira.contains(taslakId);

  GonderimDurumu degistir({List<int>? sira, int? Function()? gonderilen, DateTime? Function()? sonraki, String? mesaj, bool? hata}) =>
      GonderimDurumu(
        sira: sira ?? this.sira,
        gonderilen: gonderilen == null ? this.gonderilen : gonderilen(),
        sonraki: sonraki == null ? this.sonraki : sonraki(),
        mesaj: mesaj ?? this.mesaj,
        hata: hata ?? this.hata,
      );
}

final _tarih = DateFormat('d MMMM y', 'tr');

/// Onaylanan taslakları sırayla gönderir (bölüm 4.7): mailler arasında 1–3 dakika rastgele bekler,
/// günlük sınırı ve tekrar kurallarını gönderimden hemen önce bir daha denetler. Gönderilen taslak
/// silinir, yerine Başvurularım'a kayıt düşer. Program kapanırsa sıradakiler taslak olarak kalır.
class GonderimKuyrugu extends Notifier<GonderimDurumu> {
  static const enAzBekleme = Duration(minutes: 1);
  static const enCokBekleme = Duration(minutes: 3);

  DateTime? _sonGonderim;
  bool _calisiyor = false;

  @override
  GonderimDurumu build() => const GonderimDurumu();

  DateTime _simdi() => ref.read(saatProvider)();

  /// Taslak gönderilebilir mi? Sorun varsa nedeni; yoksa null. [sirada]: sıradaki mailler de sınıra sayılır.
  Future<String?> denetle(int taslakId, {bool sirada = true}) async {
    final t = await ref.read(taslakDeposuProvider).bul(taslakId);
    if (t == null) return 'Taslak bulunamadı.';
    final a = await ref.read(gonderimAyarlariProvider.future);
    if (!a.hazir) return 'Önce Ayarlar → Gönderim\'de Gmail adresini ve uygulama şifresini gir.';
    final alici = t.alici.trim();
    if (alici.isEmpty) return 'Alıcı yok: bu başvuru ilanın bağlantısından yapılır ("Başvurdum" ile kaydedebilirsin).';
    if (Dogrula.eposta(alici) != null) return 'Alıcı adresi geçerli değil: $alici';
    if (t.konu.trim().isEmpty) return 'Konu boş.';
    if (kelimeSayisi(t.govde) < 5) return 'Metin boş ya da çok kısa.';

    if (t.cvDili.isNotEmpty) {
      final profil = await _profil();
      final yol = _cvYolu(profil, t.cvDili);
      if (yol.isEmpty) {
        return 'Profil\'de ${t.cvDili == MetinDili.turkce ? 'Türkçe' : 'İngilizce'} CV seçilmemiş. Profil\'den seç ya da "CV eki"ni "Ek yok" yap.';
      }
      if (!ref.read(dosyaVarMiProvider)(yol)) return 'CV dosyası bulunamadı: $yol';
    }

    final simdi = _simdi();
    final l = await ref.read(basvuruDeposuProvider).tumu();
    final bugun = BasvuruKurallari.bugunGonderilen(l, simdi) + (sirada ? state.adet : 0);
    if (bugun >= a.gunlukSinir) {
      return 'Bugünkü gönderim sınırı doldu ($bugun/${a.gunlukSinir}). Yarın devam et ya da Ayarlar → Gönderim\'den sınırı değiştir.';
    }

    final tur = TaslakTuru.adindan(t.tur);
    if (tur == TaslakTuru.hatirlatma) {
      final b = t.basvuruId == null ? null : await ref.read(basvuruDeposuProvider).bul(t.basvuruId!);
      if (b == null) return 'Hatırlatılan başvuru bulunamadı.';
      if (b.hatirlatmaGonderildi != null) return 'Bu başvuru için ${_tarih.format(b.hatirlatmaGonderildi!)} tarihinde hatırlatma gönderdin.';
      return null;
    }
    final ilan = BasvuruKurallari.ilanBasvurusu(l, t.ilanId);
    if (ilan != null) return 'Bu ilana ${_tarih.format(ilan.tarih)} tarihinde başvurdun.';
    final ayni = BasvuruKurallari.ayniBasvuru(l, alici, t.pozisyon);
    if (ayni != null) return 'Bu adrese bu pozisyon için ${_tarih.format(ayni.tarih)} tarihinde başvurdun; ikinci mail gönderilmez.';
    if (tur == TaslakTuru.acikBasvuru) {
      final y = BasvuruKurallari.yakinAcikBasvuru(l, firmaId: t.firmaId, firmaAdi: t.firmaAdi, simdi: simdi);
      if (y != null) {
        return 'Bu firmaya ${_tarih.format(y.tarih)} tarihinde açık başvuru gönderdin; aynı firmaya 90 gün dolmadan yenisi gönderilmez.';
      }
    }
    return null;
  }

  /// Taslağı gönderim sırasına koyar. Sorun varsa nedeni döner, sıraya girmez.
  Future<String?> ekle(int taslakId) async {
    if (state.icinde(taslakId)) return 'Bu taslak zaten gönderim sırasında.';
    final sorun = await denetle(taslakId);
    if (sorun != null) return sorun;
    state = state.degistir(sira: [...state.sira, taslakId], mesaj: '', hata: false);
    unawaited(_isle());
    return null;
  }

  /// Henüz gönderilmemiş taslağı sıradan çıkarır.
  void cikar(int taslakId) => state = state.degistir(sira: [...state.sira]..remove(taslakId));

  /// Sıradakileri gönderme (gönderilmekte olan tamamlanır). Taslaklar yerinde kalır.
  void durdur() => state = state.degistir(
    sira: const [],
    sonraki: () => null,
    mesaj: 'Gönderim durduruldu; kalan mailler Taslaklar\'da.',
    hata: false,
  );

  void sozuKapat() => state = state.degistir(mesaj: '', hata: false);

  Future<void> _isle() async {
    if (_calisiyor) return;
    _calisiyor = true;
    try {
      while (ref.mounted && state.sira.isNotEmpty) {
        final son = _sonGonderim;
        if (son != null) {
          final aralik = enCokBekleme.inSeconds - enAzBekleme.inSeconds;
          final bekleme = Duration(seconds: enAzBekleme.inSeconds + ref.read(rastgeleProvider).nextInt(aralik + 1));
          final kalan = bekleme - _simdi().difference(son);
          if (kalan > Duration.zero) {
            state = state.degistir(sonraki: () => _simdi().add(kalan));
            await ref.read(beklemeProvider)(kalan);
            if (!ref.mounted) return;
          }
        }
        if (state.sira.isEmpty) break;
        final id = state.sira.first;
        state = state.degistir(sira: state.sira.skip(1).toList(), gonderilen: () => id, sonraki: () => null);
        try {
          final konu = await _gonder(id);
          if (!ref.mounted) return;
          state = state.degistir(gonderilen: () => null, mesaj: '"$konu" gönderildi.', hata: false);
        } on GonderimHatasi catch (e) {
          if (!ref.mounted) return;
          // Giriş reddedildiyse sıradakiler de gitmez: sıra boşaltılır, taslaklar yerinde kalır.
          state = state.degistir(sira: e.hesapHatasi ? const [] : null, gonderilen: () => null, mesaj: e.mesaj, hata: true);
        } catch (e) {
          if (!ref.mounted) return;
          state = state.degistir(gonderilen: () => null, mesaj: 'Gönderilemedi: $e', hata: true);
        }
      }
    } finally {
      _calisiyor = false;
    }
  }

  Future<Profil?> _profil() async {
    final db = ref.read(veritabaniProvider);
    return db.select(db.kariyerProfili).getSingleOrNull();
  }

  static String _cvYolu(Profil? p, String dil) => p == null ? '' : (dil == MetinDili.turkce ? p.cvTr : p.cvEn).trim();

  /// Taslağı gönderir ve başvuruyu kaydeder; konusunu döner.
  Future<String> _gonder(int taslakId) async {
    final sorun = await denetle(taslakId, sirada: false);
    if (sorun != null) throw GonderimHatasi(sorun);
    final t = (await ref.read(taslakDeposuProvider).bul(taslakId))!;
    final a = await ref.read(gonderimAyarlariProvider.future);
    final sifre = await ref.read(gonderimAyarlariProvider.notifier).sifreyiOku();
    if (sifre == null || sifre.isEmpty) throw const GonderimHatasi('Uygulama şifresi okunamadı; Ayarlar → Gönderim\'den yeniden gir.', hesapHatasi: true);
    final profil = await _profil();
    final imza = a.etkinImza(profil);
    final metin = imza.isEmpty ? t.govde.trim() : '${t.govde.trim()}\n\n$imza';
    final ek = t.cvDili.isEmpty ? '' : _cvYolu(profil, t.cvDili);

    await ref.read(mailGondericiProvider).gonder(
      GidenMail(gonderen: a.eposta, gonderenAdi: a.gonderenAdi(profil), alici: t.alici.trim(), konu: t.konu.trim(), metin: metin, ek: ek),
      sifre: sifre,
    );
    final simdi = _simdi();
    _sonGonderim = simdi;

    final db = ref.read(veritabaniProvider);
    final basvurular = ref.read(basvuruDeposuProvider);
    await db.transaction(() async {
      if (TaslakTuru.adindan(t.tur) == TaslakTuru.hatirlatma) {
        await basvurular.hatirlatmaGonderildi(t.basvuruId!, simdi);
      } else {
        final ilan = t.ilanId == null ? null : await ref.read(ilanDeposuProvider).bul(t.ilanId!);
        await basvurular.ekle(
          KariyerBasvurulariCompanion.insert(
            tur: t.tur,
            yontem: BasvuruYontemi.eposta.name,
            ilanId: Value(t.ilanId),
            firmaId: Value(t.firmaId),
            pozisyon: Value(t.pozisyon),
            firmaAdi: Value(t.firmaAdi),
            baglanti: Value(ilan?.baglanti ?? ''),
            alici: Value(t.alici.trim()),
            konu: Value(t.konu.trim()),
            govde: Value(metin),
            ek: Value(ek.isEmpty ? '' : p.basename(ek)),
            tarih: simdi,
            durumTarihi: simdi,
            hatirlatmaTarihi: Value(simdi.add(const Duration(days: BasvuruKurallari.hatirlatmaGunu))),
          ),
        );
      }
      await ref.read(taslakDeposuProvider).sil(t.id);
    });
    return t.konu.trim();
  }

  /// Ayarlar'daki "Kendine deneme maili gönder": gönderen adrese eksiz kısa bir mail.
  Future<String?> denemeGonder() async {
    final a = await ref.read(gonderimAyarlariProvider.future);
    if (!a.hazir) return 'Önce Gmail adresini ve uygulama şifresini gir.';
    final sifre = await ref.read(gonderimAyarlariProvider.notifier).sifreyiOku();
    final profil = await _profil();
    final imza = a.etkinImza(profil);
    try {
      await ref.read(mailGondericiProvider).gonder(
        GidenMail(
          gonderen: a.eposta,
          gonderenAdi: a.gonderenAdi(profil),
          alici: a.eposta,
          konu: 'ALC Software deneme maili',
          metin: 'Merhaba,\n\nBu mail Kariyer Masası\'nın gönderim ayarlarını denemek için gönderildi. '
              'Geldiyse başvurular bu hesaptan gönderilebilir.${imza.isEmpty ? '' : '\n\n$imza'}',
        ),
        sifre: sifre ?? '',
      );
      return null;
    } on GonderimHatasi catch (e) {
      return e.mesaj;
    } catch (e) {
      return 'Gönderilemedi: $e';
    }
  }

  /// Cevap gelmeyen başvuru için hatırlatma taslağı; varsa olanı döner. (taslak kimliği, söz)
  Future<(int?, String)> hatirlatmaTaslagi(int basvuruId) async {
    final depo = ref.read(taslakDeposuProvider);
    final var_ = await depo.hatirlatmaTaslagi(basvuruId);
    if (var_ != null) return (var_.id, 'Bu başvuru için hatırlatma taslağı zaten var.');
    final b = await ref.read(basvuruDeposuProvider).bul(basvuruId);
    if (b == null) return (null, 'Başvuru bulunamadı.');
    if (BasvuruYontemi.adindan(b.yontem) != BasvuruYontemi.eposta || b.alici.isEmpty) {
      return (null, 'Linkten yapılan başvuruya hatırlatma maili gönderilmez.');
    }
    if (b.hatirlatmaGonderildi != null) return (null, 'Bu başvuru için hatırlatma zaten gönderildi.');
    final dil = MetinDili.tahmin(b.govde, varsayilan: MetinDili.turkce);
    final konu = RegExp(r'^re:', caseSensitive: false).hasMatch(b.konu.trim()) ? b.konu.trim() : 'Re: ${b.konu.trim()}';
    final id = await depo.ekle(
      KariyerTaslaklariCompanion.insert(
        tur: TaslakTuru.hatirlatma.name,
        ilanId: Value(b.ilanId),
        firmaId: Value(b.firmaId),
        basvuruId: Value(b.id),
        pozisyon: Value(b.pozisyon),
        firmaAdi: Value(b.firmaAdi),
        alici: Value(b.alici),
        aliciKaynagi: const Value('Başvurunun gönderildiği adres'),
        konu: Value(konu),
        govde: Value(hatirlatmaMetni(b, dil)),
        dil: Value(dil),
        cvDili: const Value(''),
        ureten: const Value('sablon'),
        olusturma: DateTime(0),
        guncelleme: DateTime(0),
      ),
    );
    return (id, 'Hatırlatma taslağı hazırlandı.');
  }

  /// "Başvurdum": linkten yapılan başvuruyu kaydeder. Bu ilanın taslağı varsa metni ön yazı olarak
  /// kayda geçer ve taslak silinir. (başvuru kimliği ya da null, söz)
  Future<(int?, String)> linktenBasvuruKaydet({Ilan? ilan, Taslak? taslak}) async {
    final basvurular = ref.read(basvuruDeposuProvider);
    final l = await basvurular.tumu();
    final ilanId = ilan?.id ?? taslak?.ilanId;
    final once = BasvuruKurallari.ilanBasvurusu(l, ilanId);
    if (once != null) return (null, 'Bu ilana ${_tarih.format(once.tarih)} tarihinde başvurdun.');
    final depo = ref.read(taslakDeposuProvider);
    final t = taslak ?? (ilanId == null ? null : await depo.ilanTaslagi(ilanId));
    final i = ilan ?? (ilanId == null ? null : await ref.read(ilanDeposuProvider).bul(ilanId));
    final simdi = ref.read(saatProvider)();
    late final int id;
    await ref.read(veritabaniProvider).transaction(() async {
      id = await basvurular.ekle(
        KariyerBasvurulariCompanion.insert(
          tur: t?.tur ?? TaslakTuru.ilan.name,
          yontem: BasvuruYontemi.link.name,
          ilanId: Value(ilanId),
          firmaId: Value(t?.firmaId),
          pozisyon: Value(i?.baslik ?? t?.pozisyon ?? ''),
          firmaAdi: Value(i?.firma ?? t?.firmaAdi ?? ''),
          baglanti: Value(i?.baglanti ?? ''),
          konu: Value(t?.konu ?? ''),
          govde: Value(t?.govde ?? ''),
          tarih: simdi,
          durumTarihi: simdi,
        ),
      );
      if (t != null) await depo.sil(t.id);
    });
    return (id, t == null ? 'Başvuru kaydedildi.' : 'Başvuru kaydedildi; taslağın metni ön yazı olarak saklandı.');
  }
}

final gonderimKuyruguProvider = NotifierProvider<GonderimKuyrugu, GonderimDurumu>(GonderimKuyrugu.new);

/// Hatırlatma metni (bölüm 4.7): cevap gelmeyen başvurudan bir hafta sonra kısa ve kibar bir soru.
String hatirlatmaMetni(Basvuru b, String dil) {
  final acik = TaslakTuru.adindan(b.tur) == TaslakTuru.acikBasvuru;
  if (dil == MetinDili.turkce) {
    final tarih = DateFormat('d MMMM', 'tr').format(b.tarih);
    final ilk = acik
        ? '$tarih tarihinde ${b.firmaAdi.isEmpty ? 'firmanıza' : '${b.firmaAdi} için'} açık başvurumu iletmiştim. '
              'Ekibinize katılma isteğim sürüyor; uygun bir pozisyon olursa değerlendirilmekten memnuniyet duyarım.'
        : '$tarih tarihinde ${b.pozisyon} pozisyonu için başvurumu iletmiştim. '
              'Pozisyona ilgimin sürdüğünü belirtmek, başvurumun durumunu öğrenmek istedim.';
    return 'Merhaba,\n\n$ilk İhtiyaç duyarsanız ek bilgi paylaşmaktan memnuniyet duyarım.\n\n'
        'Zaman ayırdığınız için teşekkür ederim.\n\nSaygılarımla,';
  }
  final tarih = DateFormat('MMMM d', 'en_US').format(b.tarih);
  final ilk = acik
      ? 'I sent an open application to ${b.firmaAdi.isEmpty ? 'your company' : b.firmaAdi} on $tarih. '
            'I am still keen to join your team and would be glad to be considered for a suitable role.'
      : 'I applied for the ${b.pozisyon} position on $tarih and wanted to follow up. I am still very interested in the role.';
  return 'Hello,\n\n$ilk I would be happy to share any further information you may need.\n\nThank you for your time.\n\nBest regards,';
}
