import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/veritabani/veritabani_saglayici.dart';
import 'yazi_ureticiler.dart';

/// Gizli değerler (Gemini anahtarı): Windows'un korumalı deposunda; veritabanına ve yedeğe girmez.
abstract class AnahtarDeposu {
  Future<String?> oku(String anahtar);
  Future<void> yaz(String anahtar, String deger);
  Future<void> sil(String anahtar);
}

class GuvenliAnahtarDeposu implements AnahtarDeposu {
  static const _depo = FlutterSecureStorage();

  @override
  Future<String?> oku(String anahtar) => _depo.read(key: anahtar);
  @override
  Future<void> yaz(String anahtar, String deger) => _depo.write(key: anahtar, value: deger);
  @override
  Future<void> sil(String anahtar) => _depo.delete(key: anahtar);
}

final anahtarDeposuProvider = Provider<AnahtarDeposu>((ref) => GuvenliAnahtarDeposu());

const geminiAnahtari = 'alc.kariyer.gemini_anahtari';

/// Yazı üreticilerinin sırası ve ayarları (bölüm 4.6). Şablon her zaman en sondadır, kapatılamaz.
class YaziAyarlari {
  const YaziAyarlari({
    this.sira = const ['claude', 'gemini'],
    this.kapali = const {},
    this.geminiModel = GeminiUretici.varsayilanModel,
    this.claudeYolu = '',
    this.geminiAnahtariVar = false,
  });

  /// Claude ve Gemini'nin denenme sırası.
  final List<String> sira;
  final Set<String> kapali;
  final String geminiModel;

  /// Boşsa Claude Code kendiliğinden aranır.
  final String claudeYolu;
  final bool geminiAnahtariVar;

  /// Sırayla denenecek üreticiler (şablon dahil).
  List<String> get denenecekler => [...sira.where((k) => !kapali.contains(k)), 'sablon'];
}

class YaziAyarlariYonetici extends AsyncNotifier<YaziAyarlari> {
  static const _sira = 'kariyer.yazi.sira';
  static const _kapali = 'kariyer.yazi.kapali';
  static const _model = 'kariyer.yazi.gemini_model';
  static const _claudeYolu = 'kariyer.yazi.claude_yolu';

  @override
  Future<YaziAyarlari> build() async {
    final db = ref.watch(veritabaniProvider);
    List<String> liste(String? s) => (s ?? '').split(',').map((x) => x.trim()).where((x) => x.isNotEmpty).toList();
    final sira = liste(await db.ayarOku(_sira)).where(const {'claude', 'gemini'}.contains).toList();
    for (final k in const ['claude', 'gemini']) {
      if (!sira.contains(k)) sira.add(k);
    }
    final model = (await db.ayarOku(_model))?.trim() ?? '';
    final anahtar = await _anahtarOku();
    return YaziAyarlari(
      sira: sira,
      kapali: liste(await db.ayarOku(_kapali)).toSet(),
      geminiModel: model.isEmpty ? GeminiUretici.varsayilanModel : model,
      claudeYolu: (await db.ayarOku(_claudeYolu))?.trim() ?? '',
      geminiAnahtariVar: (anahtar ?? '').isNotEmpty,
    );
  }

  Future<String?> _anahtarOku() async {
    try {
      return await ref.read(anahtarDeposuProvider).oku(geminiAnahtari);
    } catch (_) {
      return null; // Korumalı depo okunamadı: anahtar yokmuş gibi.
    }
  }

  Future<void> _yaz(String anahtar, String deger) async {
    await ref.read(veritabaniProvider).ayarYaz(anahtar, deger);
    ref.invalidateSelf();
    await future;
  }

  Future<void> siraDegistir() async {
    final a = await future;
    await _yaz(_sira, a.sira.reversed.join(','));
  }

  Future<void> ac(String kimlik, bool acik) async {
    final a = await future;
    final k = {...a.kapali};
    acik ? k.remove(kimlik) : k.add(kimlik);
    await _yaz(_kapali, k.join(','));
  }

  Future<void> geminiModeliYaz(String model) => _yaz(_model, model.trim());

  Future<void> claudeYoluYaz(String yol) => _yaz(_claudeYolu, yol.trim().replaceAll('"', ''));

  /// Boş verilirse anahtar silinir.
  Future<void> geminiAnahtariYaz(String anahtar) async {
    final d = ref.read(anahtarDeposuProvider);
    anahtar.trim().isEmpty ? await d.sil(geminiAnahtari) : await d.yaz(geminiAnahtari, anahtar.trim());
    ref.invalidateSelf();
    await future;
  }

  Future<String?> geminiAnahtariniOku() => _anahtarOku();
}

final yaziAyarlariProvider = AsyncNotifierProvider<YaziAyarlariYonetici, YaziAyarlari>(YaziAyarlariYonetici.new);

/// Bulunan Claude Code programı; yoksa null.
final claudeYoluProvider = FutureProvider<String?>((ref) async {
  final a = await ref.watch(yaziAyarlariProvider.future);
  return ClaudeBulucu.bul(elle: a.claudeYolu);
});

final komutCalistiriciProvider = Provider<KomutCalistirici>((ref) => komutCalistir);
