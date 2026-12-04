import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/veritabani/veritabani.dart';
import '../../../core/veritabani/veritabani_saglayici.dart';
import '../taslaklar/yazi_ayarlari.dart';
import '../taslaklar/yazi_ureticiler.dart';

/// Gmail uygulama şifresinin korumalı depodaki adı.
const gmailSifresi = 'alc.kariyer.gmail_sifresi';

/// Gönderim ayarları (bölüm 4.7): gönderen Gmail hesabı, adı, imza ve günlük sınır.
/// Uygulama şifresi Windows'un korumalı deposunda durur; veritabanına ve yedeğe girmez.
class GonderimAyarlari {
  const GonderimAyarlari({
    this.eposta = '',
    this.ad = '',
    this.imza = '',
    this.gunlukSinir = varsayilanSinir,
    this.sifreVar = false,
    this.gelenKutusunuIzle = true,
  });

  static const varsayilanSinir = 15;

  final String eposta;

  /// Alıcının gördüğü ad; boşsa profildeki ad.
  final String ad;

  /// Boşsa imza profilden kurulur.
  final String imza;
  final int gunlukSinir;
  final bool sifreVar;

  /// Gelen kutusu 15 dakikada bir cevaplar için kontrol edilsin mi (bölüm 4.8).
  final bool gelenKutusunuIzle;

  bool get hazir => eposta.isNotEmpty && sifreVar;

  /// Maile eklenen imza.
  String etkinImza(Profil? p) => imza.trim().isNotEmpty ? imza.trim() : (p == null ? '' : taslakImzasi(p));

  String gonderenAdi(Profil? p) => ad.trim().isNotEmpty ? ad.trim() : (p?.adSoyad.trim() ?? '');
}

class GonderimAyarlariYonetici extends AsyncNotifier<GonderimAyarlari> {
  static const _eposta = 'kariyer.gonderim.eposta';
  static const _ad = 'kariyer.gonderim.ad';
  static const _imza = 'kariyer.gonderim.imza';
  static const _sinir = 'kariyer.gonderim.gunluk_sinir';
  static const _izle = 'kariyer.gonderim.gelen_kutusunu_izle';

  @override
  Future<GonderimAyarlari> build() async {
    final db = ref.watch(veritabaniProvider);
    final sinir = int.tryParse((await db.ayarOku(_sinir)) ?? '');
    return GonderimAyarlari(
      eposta: (await db.ayarOku(_eposta))?.trim() ?? '',
      ad: (await db.ayarOku(_ad))?.trim() ?? '',
      imza: (await db.ayarOku(_imza)) ?? '',
      gunlukSinir: sinir == null || sinir < 1 ? GonderimAyarlari.varsayilanSinir : sinir,
      sifreVar: ((await sifreyiOku()) ?? '').isNotEmpty,
      gelenKutusunuIzle: (await db.ayarOku(_izle)) != '0',
    );
  }

  Future<String?> sifreyiOku() async {
    try {
      return await ref.read(anahtarDeposuProvider).oku(gmailSifresi);
    } catch (_) {
      return null; // Korumalı depo okunamadı: şifre yokmuş gibi.
    }
  }

  /// [sifre] boşsa kayıtlı şifre değişmez; [sifreyiSil] ile silinir.
  Future<void> kaydet({
    required String eposta,
    required String ad,
    required String imza,
    required int gunlukSinir,
    String sifre = '',
    bool sifreyiSil = false,
  }) async {
    final db = ref.read(veritabaniProvider);
    await db.ayarYaz(_eposta, eposta.trim());
    await db.ayarYaz(_ad, ad.trim());
    await db.ayarYaz(_imza, imza.trim());
    await db.ayarYaz(_sinir, '${gunlukSinir.clamp(1, 100)}');
    final d = ref.read(anahtarDeposuProvider);
    if (sifreyiSil) {
      await d.sil(gmailSifresi);
    } else if (sifre.trim().isNotEmpty) {
      // Google uygulama şifresini dörtlü gruplar hâlinde gösterir; boşluklar şifreye dahil değil.
      await d.yaz(gmailSifresi, sifre.replaceAll(RegExp(r'\s'), ''));
    }
    ref.invalidateSelf();
    await future;
  }

  Future<void> gelenKutusunuIzle(bool acik) async {
    await ref.read(veritabaniProvider).ayarYaz(_izle, acik ? '1' : '0');
    ref.invalidateSelf();
    await future;
  }
}

final gonderimAyarlariProvider = AsyncNotifierProvider<GonderimAyarlariYonetici, GonderimAyarlari>(GonderimAyarlariYonetici.new);
