import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';

class CertificateHelper {
  static const MethodChannel _channel = MethodChannel('certificate_helper');

  /// Get SHA1 fingerprint of the app's signing certificate
  static Future<String?> getSHA1Fingerprint() async {
    try {
      final String? fingerprint = await _channel.invokeMethod('getSHA1Fingerprint');
      return fingerprint;
    } on PlatformException catch (e) {
      print("Failed to get SHA1 fingerprint: '${e.message}'");
      return null;
    }
  }

  /// Generate SHA1 hash from certificate bytes
  static String generateSHA1FromBytes(Uint8List certificateBytes) {
    var digest = sha1.convert(certificateBytes);
    return digest.toString().toUpperCase();
  }

  /// Format SHA1 fingerprint with colons
  static String formatFingerprint(String fingerprint) {
    return fingerprint.replaceAllMapped(
      RegExp(r'(.{2})'),
      (match) => '${match.group(1)}:',
    ).substring(0, ((fingerprint.length * 3) ~/ 2 - 1).toInt());
  }
}