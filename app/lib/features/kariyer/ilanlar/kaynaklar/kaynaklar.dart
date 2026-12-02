import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'hn_kaynagi.dart';
import 'kaynak_temeli.dart';
import 'turkiye_kaynaklari.dart';
import 'uzaktan_kaynaklari.dart';

/// Taranan ilan kaynakları (bölüm 4.3). Yeni kaynak: sınıfı yaz, buraya bir satır ekle.
const tumKaynaklar = <IlanKaynagi>[
  LinkedInKaynagi(),
  ElemanNetKaynagi(),
  RemotiveKaynagi(),
  RemoteOkKaynagi(),
  WwrKaynagi(),
  JobicyKaynagi(),
  HnKaynagi(),
];

/// Elle eklenen ilanların kaynak kimliği.
const elleKaynak = 'elle';

final ilanKaynaklariProvider = Provider<List<IlanKaynagi>>((ref) => tumKaynaklar);

/// Kimlikten ekrandaki ad ("remotive" → "Remotive"); elle eklenenler ve bilinmeyenler için anlamlı bir ad.
String kaynakAdi(String kimlik) {
  if (kimlik == elleKaynak) return 'Elle eklendi';
  for (final k in tumKaynaklar) {
    if (k.kimlik == kimlik) return k.ad;
  }
  return kimlik;
}
