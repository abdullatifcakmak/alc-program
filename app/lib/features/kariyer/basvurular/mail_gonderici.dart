import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mailer/mailer.dart' as m;
import 'package:mailer/smtp_server/gmail.dart';
import 'package:path/path.dart' as p;

/// Gönderilecek tek mail.
class GidenMail {
  const GidenMail({
    required this.gonderen,
    required this.gonderenAdi,
    required this.alici,
    required this.konu,
    required this.metin,
    this.ek = '',
  });

  final String gonderen;
  final String gonderenAdi;
  final String alici;
  final String konu;

  /// Gövde ve imza.
  final String metin;

  /// Eklenecek dosyanın yolu; boşsa ek yok.
  final String ek;
}

/// Gönderim olmadı: neden Türkçe.
class GonderimHatasi implements Exception {
  const GonderimHatasi(this.mesaj, {this.hesapHatasi = false});
  final String mesaj;

  /// Giriş reddedildi: sıradaki mailler de gitmez.
  final bool hesapHatasi;

  @override
  String toString() => mesaj;
}

/// Mail gönderen (bölüm 4.7). Testlerde sahtesi kullanılır.
abstract class MailGonderici {
  Future<void> gonder(GidenMail mail, {required String sifre});
}

/// Gmail SMTP'si (smtp.gmail.com) ve Google uygulama şifresiyle gönderir.
class GmailGonderici implements MailGonderici {
  const GmailGonderici();

  @override
  Future<void> gonder(GidenMail mail, {required String sifre}) async {
    final mesaj = m.Message()
      ..from = m.Address(mail.gonderen, mail.gonderenAdi.isEmpty ? null : mail.gonderenAdi)
      ..recipients = [mail.alici]
      ..subject = mail.konu
      ..text = mail.metin;
    if (mail.ek.isNotEmpty) {
      final dosya = File(mail.ek);
      if (!dosya.existsSync()) throw GonderimHatasi('Ek bulunamadı: ${mail.ek}');
      mesaj.attachments = [
        m.FileAttachment(dosya, fileName: p.basename(mail.ek), contentType: mail.ek.toLowerCase().endsWith('.pdf') ? 'application/pdf' : null),
      ];
    }
    try {
      await m.send(mesaj, gmail(mail.gonderen, sifre), timeout: const Duration(seconds: 60));
    } on m.SmtpClientAuthenticationException {
      throw const GonderimHatasi(
        'Gmail girişi reddedildi: Gmail adresini ve uygulama şifresini kontrol et (normal Gmail şifresi çalışmaz).',
        hesapHatasi: true,
      );
    } on m.SmtpMessageValidationException catch (e) {
      throw GonderimHatasi('Mail geçersiz: ${e.problems.map((p) => p.msg).join(', ')}');
    } on m.SmtpClientCommunicationException catch (e) {
      throw GonderimHatasi('Gmail maili kabul etmedi: ${e.message}');
    } on SocketException {
      throw const GonderimHatasi('Gmail\'e bağlanılamadı; internet bağlantını kontrol et.');
    } on TimeoutException {
      throw const GonderimHatasi('Gmail zamanında cevap vermedi; biraz sonra yeniden dene.');
    } on m.MailerException catch (e) {
      throw GonderimHatasi('Gönderilemedi: ${e.message}');
    }
  }
}

final mailGondericiProvider = Provider<MailGonderici>((ref) => const GmailGonderici());
