import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class ExternalAppService {
  ExternalAppService._();

  static String? normalizeMalaysianPhone(String rawPhone) {
    var digits = rawPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;

    if (digits.startsWith('00')) {
      digits = digits.substring(2);
    }

    if (digits.startsWith('60')) {
      // Already in Malaysian international format.
    } else if (digits.startsWith('0')) {
      digits = '60${digits.substring(1)}';
    } else {
      digits = '60$digits';
    }

    // Malaysian mobile numbers are normally 10-12 digits including country code.
    if (digits.length < 10 || digits.length > 12) return null;
    return digits;
  }

  static String _query(Map<String, String> values) {
    return values.entries
        .map(
          (entry) =>
              '${Uri.encodeComponent(entry.key)}=${Uri.encodeComponent(entry.value)}',
        )
        .join('&');
  }

  /// Opens WhatsApp when installed, otherwise falls back to the wa.me web URL.
  /// Returns false instead of throwing when the emulator/device cannot handle it.
  static Future<bool> openWhatsApp({
    required String phoneNumber,
    required String message,
  }) async {
    final phone = normalizeMalaysianPhone(phoneNumber);
    if (phone == null) return false;

    final query = _query({
      'phone': phone,
      'text': message,
    });

    final appUri = Uri.parse('whatsapp://send?$query');
    final webUri = Uri.https(
      'wa.me',
      '/$phone',
      {'text': message},
    );

    // Avoid sending an unresolved custom-scheme intent to the OS. This is
    // especially important on emulators, which usually do not have WhatsApp.
    try {
      if (await canLaunchUrl(appUri)) {
        final openedApp = await launchUrl(
          appUri,
          mode: LaunchMode.externalApplication,
        );
        if (openedApp) return true;
      }
    } catch (_) {
      // Continue to the HTTPS fallback below.
    }

    // wa.me is safe on devices without WhatsApp because a browser can handle it.
    try {
      final openedWeb = await launchUrl(
        webUri,
        mode: LaunchMode.platformDefault,
      );
      if (openedWeb) return true;
    } catch (_) {
      // Try an explicit external application as a final fallback.
    }

    try {
      return await launchUrl(webUri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> openWebsite(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !(uri.scheme == 'https' || uri.scheme == 'http')) {
      return false;
    }

    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      try {
        return await launchUrl(uri, mode: LaunchMode.platformDefault);
      } catch (_) {
        return false;
      }
    }
  }

  static Future<bool> openEmail({
    required String email,
    String? subject,
    String? body,
  }) async {
    final queryValues = <String, String>{};
    if (subject != null && subject.trim().isNotEmpty) {
      queryValues['subject'] = subject.trim();
    }
    if (body != null && body.trim().isNotEmpty) {
      queryValues['body'] = body.trim();
    }

    final query = queryValues.isEmpty ? null : _query(queryValues);
    final uri = Uri.parse(
      'mailto:$email${query == null ? '' : '?$query'}',
    );

    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> openPhone(String phoneNumber) async {
    final normalized = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    if (normalized.isEmpty) return false;

    final uri = Uri(scheme: 'tel', path: normalized);
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static Future<void> copyText(String text) {
    return Clipboard.setData(ClipboardData(text: text));
  }
}
