import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// İşletim sistemiyle konuşan işlemler: dosya seçme ve kaydetme pencereleri, dosya ve bağlantı açma.
/// Testlerde sahtesi konur.
abstract class Masaustu {
  /// "Farklı kaydet" penceresi; vazgeçilirse null.
  Future<String?> kaydetmeYeriSor({required String oneriAd, required String turAdi, required List<String> uzantilar});

  /// "Aç" penceresi; vazgeçilirse null.
  Future<String?> dosyaSec({required String turAdi, required List<String> uzantilar});

  /// Dosyayı varsayılan programıyla ya da bağlantıyı tarayıcıda açar; açılamazsa false.
  Future<bool> ac(String yolVeyaAdres);
}

class GercekMasaustu implements Masaustu {
  @override
  Future<String?> kaydetmeYeriSor({required String oneriAd, required String turAdi, required List<String> uzantilar}) async {
    final yer = await getSaveLocation(
      suggestedName: oneriAd,
      acceptedTypeGroups: [XTypeGroup(label: turAdi, extensions: uzantilar)],
    );
    return yer?.path;
  }

  @override
  Future<String?> dosyaSec({required String turAdi, required List<String> uzantilar}) async {
    final dosya = await openFile(acceptedTypeGroups: [XTypeGroup(label: turAdi, extensions: uzantilar)]);
    return dosya?.path;
  }

  @override
  Future<bool> ac(String yolVeyaAdres) async {
    final adres = yolVeyaAdres.startsWith(RegExp('https?://'))
        ? Uri.parse(yolVeyaAdres)
        : Uri.file(File(yolVeyaAdres).absolute.path, windows: Platform.isWindows);
    try {
      return await launchUrl(adres);
    } catch (_) {
      return false;
    }
  }
}

final masaustuProvider = Provider<Masaustu>((ref) => GercekMasaustu());
