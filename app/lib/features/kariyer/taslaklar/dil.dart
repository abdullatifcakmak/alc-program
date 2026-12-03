import '../ilanlar/metin_araclari.dart';

/// Mailin dili: ilan hangi dildeyse o (bölüm 4.6). Yalnızca Türkçe ve İngilizce.
abstract final class MetinDili {
  static const turkce = 'tr';
  static const ingilizce = 'en';

  static final _turkceHarf = RegExp('[çğışöüÇĞİŞÖÜ]');
  static final _kelime = RegExp(r'[\p{L}]+', unicode: true);

  static const _turkceKelimeler = {
    've', 'ile', 'için', 'bir', 'bu', 'olan', 'olarak', 'deneyim', 'tecrübe', 'yıl', 'aranıyor', 'arıyoruz',
    'tercihen', 'bilgi', 'sahibi', 'çalışma', 'geliştirici', 'yazılım', 'uzmanı', 'mühendisi', 'iş', 'ilan',
    'başvuru', 'şirket', 'ekip', 'konusunda', 'en', 'az', 'veya', 'da', 'de', 'ki', 'gibi',
  };
  static const _ingilizceKelimeler = {
    'the', 'and', 'for', 'with', 'you', 'we', 'our', 'are', 'is', 'to', 'of', 'in', 'experience', 'years',
    'team', 'will', 'work', 'developer', 'engineer', 'looking', 'skills', 'role', 'remote', 'about', 'your',
  };

  /// Metnin dili; anlaşılamazsa [varsayilan].
  static String tahmin(String metin, {String varsayilan = ingilizce}) {
    final kelimeler = _kelime.allMatches(MetinAraclari.kucukHarf(metin)).map((m) => m.group(0)!).take(400).toList();
    if (kelimeler.isEmpty) return varsayilan;
    var tr = 0, en = 0;
    for (final k in kelimeler) {
      if (_turkceKelimeler.contains(k)) tr++;
      if (_ingilizceKelimeler.contains(k)) en++;
      if (_turkceHarf.hasMatch(k)) tr++;
    }
    if (tr == en) return varsayilan;
    return tr > en ? turkce : ingilizce;
  }
}
