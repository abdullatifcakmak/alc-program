import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html;

/// İlan metinleriyle çalışan küçük yardımcılar (internetsiz, kural tabanlı).
abstract final class MetinAraclari {
  static const _blokEtiketler = {'p', 'div', 'br', 'li', 'ul', 'ol', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'tr', 'section', 'article'};

  /// HTML'i okunur düz metne çevirir: paragraflar ve maddeler ayrı satırda, fazla boşluk yok.
  static String htmlMetne(String girdi) {
    if (!girdi.contains('<')) return _bosluklariDuzelt(_varliklariCoz(girdi));
    final belge = html.parseFragment(girdi);
    final b = StringBuffer();
    void yaz(dom.Node n) {
      if (n is dom.Text) {
        b.write(n.text);
      } else if (n is dom.Element) {
        final ad = n.localName ?? '';
        if (ad == 'script' || ad == 'style') return;
        if (ad == 'li') b.write('\n• ');
        for (final c in n.nodes) {
          yaz(c);
        }
        if (_blokEtiketler.contains(ad)) b.write('\n');
      }
    }

    for (final n in belge.nodes) {
      yaz(n);
    }
    return _bosluklariDuzelt(b.toString());
  }

  static String _varliklariCoz(String s) => s.contains('&') ? (html.parseFragment(s).text ?? s) : s;

  static String _bosluklariDuzelt(String s) => s
      .replaceAll(' ', ' ')
      .split('\n')
      .map((l) => l.replaceAll(RegExp(r'[ \t]+'), ' ').trim())
      .join('\n')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();

  static final _eposta = RegExp(r'[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}');

  /// Metindeki e-posta adresleri (tekrarsız, küçük harf). Görsel dosya adları ve "noreply" adresleri alınmaz.
  static List<String> epostalariBul(String metin) {
    final sonuc = <String>{};
    for (final m in _eposta.allMatches(metin)) {
      final e = m.group(0)!.toLowerCase().replaceAll(RegExp(r'[.\-]+$'), '');
      if (RegExp(r'\.(png|jpe?g|gif|svg|webp)$').hasMatch(e)) continue;
      if (RegExp(r'^(no-?reply|donotreply|example|ornek)@|@(example|sentry|ornek)\.').hasMatch(e)) continue;
      sonuc.add(e);
    }
    return sonuc.toList();
  }

  /// Türkçe küçük harf ("İ" → "i", "I" → "ı").
  static String kucukHarf(String s) => s.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();

  /// Metin Türkçe mi İngilizce mi: Türkçeye özgü harf ve sık kelimeler sayılır.
  static String dilTahmini(String metin) {
    final k = kucukHarf(metin);
    final harf = RegExp('[çğışöü]').allMatches(k).length;
    final kelime = RegExp(r'(?<![\p{L}])(ve|bir|için|ile|olan|deneyim|aranıyor|tercihen|çalışma|bilgi)(?![\p{L}])', unicode: true)
        .allMatches(k)
        .length;
    final ing = RegExp(r'(?<![\p{L}])(the|and|with|for|you|we|our|experience|team|will)(?![\p{L}])', unicode: true).allMatches(k).length;
    return (harf / 4 + kelime * 2) > ing ? 'tr' : 'en';
  }

  /// [terim] metinde ayrı bir kelime olarak geçiyor mu? Büyük/küçük harf ayrılmaz; harf ve rakam
  /// sınırı aranır, böylece "Java" "JavaScript"in içinde, "Go" "Google"ın içinde bulunmaz.
  /// "Node.js", "C#", "C++" gibi noktalama içeren adlar da çalışır.
  static bool geciyorMu(String kucukMetin, String terim) {
    final t = kucukHarf(terim.trim());
    if (t.isEmpty) return false;
    return _desenler.putIfAbsent(t, () => RegExp('(?<![\\p{L}\\p{N}])${RegExp.escape(t)}(?![\\p{L}\\p{N}+#])', unicode: true)).hasMatch(kucukMetin);
  }

  static final _desenler = <String, RegExp>{};
}
