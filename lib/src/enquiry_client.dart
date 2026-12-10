import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/// What became of a submission.
sealed class EnquiryResult {
  const EnquiryResult();
}

class EnquiryReceived extends EnquiryResult {
  const EnquiryReceived();
}

/// The service refused it; [message] is fit to show.
class EnquiryRefused extends EnquiryResult {
  const EnquiryRefused(this.message);
  final String message;
}

class EnquiryRateLimited extends EnquiryResult {
  const EnquiryRateLimited();
}

/// The service could not be reached or failed.
class EnquiryFailed extends EnquiryResult {
  const EnquiryFailed();
}

/// Sends enquiries to the `enquiries` service (backend/enquiries).
///
/// Hosting routes `/api/**` on the same origin to the service, so the path
/// is absolute.
class EnquiryClient {
  EnquiryClient({http.Client? client, Uri? endpoint})
    : _client = client ?? http.Client(),
      _endpoint = endpoint ?? Uri.base.resolve('/api/enquiries');

  /// The slugs the service knows this site's forms by (its
  /// `ALLOWED_SOURCES`).
  static const homeSource = 'gts-home';
  static const contactSource = 'gts-contact';

  final http.Client _client;
  final Uri _endpoint;

  /// The home page's "Get started": an address alone.
  Future<EnquiryResult> submitEmail(String email) =>
      _post({'email': email.trim(), 'source': homeSource});

  /// The contact page's form. Blank optional fields are left out.
  Future<EnquiryResult> submitContact({
    required String name,
    required String contact,
    required String message,
    String? company,
    String? plan,
  }) => _post({
    'source': contactSource,
    'kind': 'contact',
    'name': name.trim(),
    'contact': contact.trim(),
    'message': message.trim(),
    if (company != null && company.trim().isNotEmpty) 'company': company.trim(),
    'plan': ?plan,
  });

  Future<EnquiryResult> _post(Map<String, Object> body) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            _endpoint,
            headers: {'content-type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      return const EnquiryFailed();
    }
    switch (response.statusCode) {
      case 201:
        return const EnquiryReceived();
      case 429:
        return const EnquiryRateLimited();
      case 400:
        final message = _errorOf(response.body);
        return message == null
            ? const EnquiryFailed()
            : EnquiryRefused(message);
      default:
        return const EnquiryFailed();
    }
  }

  static String? _errorOf(String body) {
    try {
      final json = jsonDecode(body);
      final error = json is Map ? json['error'] : null;
      return error is String && error.isNotEmpty ? error : null;
    } catch (_) {
      return null;
    }
  }
}

final enquiryClientProvider = Provider<EnquiryClient>((_) => EnquiryClient());

/// Loose shape check — enough to catch a typo before sending.
bool isPlausibleEmail(String value) =>
    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(value.trim());

/// An email address, or a phone number of 7 to 15 digits written with the
/// usual spaces, dashes, dots and brackets — what the service accepts.
bool isPlausibleContact(String value) {
  final v = value.trim();
  if (v.contains('@')) return isPlausibleEmail(v);
  if (!RegExp(r'^\+?[0-9 ().\-]+$').hasMatch(v)) return false;
  final digits = v.replaceAll(RegExp(r'[^0-9]'), '').length;
  return digits >= 7 && digits <= 15;
}
