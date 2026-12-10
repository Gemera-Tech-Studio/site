import 'dart:convert';

import 'package:crypto/crypto.dart';

/// What was submitted: an address alone, or the contact form.
enum EnquiryKind {
  /// The home page's "Get started" — an email address and nothing else.
  email,

  /// The contact page's form — a name, a way to reach them, an optional
  /// company and plan, and a message.
  contact;

  static EnquiryKind? parse(Object? value) => switch (value) {
    null || 'email' => email,
    'contact' => contact,
    _ => null,
  };
}

/// The choices the contact form offers. The site sends these ids; anything
/// else is refused rather than stored.
abstract final class ContactOptions {
  /// The plan the visitor is asking about (the site's SOLO / GROWTH /
  /// SCALE tiers), or "not sure yet".
  static const plans = {'solo', 'growth', 'scale', 'unsure'};
}

/// A submission from one of the project sites.
///
/// [contact] is an email address (lower-cased) or a phone number (digits
/// and a leading `+`); [fields] holds everything else, already validated,
/// as strings and string lists — the shapes the store knows how to write.
class Enquiry {
  Enquiry._({
    required this.source,
    required this.kind,
    required this.contact,
    required this.contactType,
    this.fields = const {},
  });

  /// An address left with "Contact Me".
  factory Enquiry.email({required String email, required String source}) =>
      Enquiry._(
        source: source,
        kind: EnquiryKind.email,
        contact: email.trim().toLowerCase(),
        contactType: ContactType.email,
      );

  /// The project site it came from — its slug, e.g. `gts-home`.
  final String source;
  final EnquiryKind kind;
  final String contact;
  final ContactType contactType;
  final Map<String, Object> fields;

  /// For an address alone: one record per address per site, so a double
  /// click or a resubmission bumps a count rather than piling up.
  ///
  /// For a form: one record per distinct submission. An identical resend
  /// counts as a repeat; a changed one — a corrected description, a second
  /// project — is a record of its own, so nothing a visitor wrote is lost.
  String get id => sha256
      .convert(
        utf8.encode(
          kind == EnquiryKind.email
              ? '$source|$contact'
              : '$source|${kind.name}|$contact|${jsonEncode(_sorted(fields))}',
        ),
      )
      .toString();

  static Map<String, Object> _sorted(Map<String, Object> m) => {
    for (final k in m.keys.toList()..sort()) k: m[k]!,
  };
}

enum ContactType { email, phone }

/// Why a submission was refused. The message is safe to show a visitor.
class InvalidEnquiry implements Exception {
  InvalidEnquiry(this.message);
  final String message;
  @override
  String toString() => message;
}

final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

/// Spaces, dashes, dots and brackets are how people write numbers; only the
/// digits and a leading `+` are kept.
final _phoneShape = RegExp(r'^\+?[0-9 ().\-]+$');

/// Parses and validates a request body.
///
/// Returns null for a submission that filled the hidden `website` field — a
/// bot. The caller answers it exactly as it would a real one, so the bot
/// learns nothing.
Enquiry? parseEnquiry(Object? body, {required Set<String> sources}) {
  if (body is! Map) throw InvalidEnquiry('Expected a JSON object');
  final honeypot = body['website'];
  if (honeypot is String && honeypot.isNotEmpty) return null;

  final source = body['source'];
  if (source is! String || !sources.contains(source)) {
    throw InvalidEnquiry('Unknown source');
  }
  final kind = EnquiryKind.parse(body['kind']);
  if (kind == null) throw InvalidEnquiry('Unknown kind');

  if (kind == EnquiryKind.email) {
    final email = body['email'];
    if (email is! String || !_isEmail(email)) {
      throw InvalidEnquiry('Enter a valid email address');
    }
    return Enquiry.email(email: email, source: source);
  }

  final name = _text(body, 'name', max: 100, required: 'Enter your name');
  final (contact, contactType) = _contact(body['contact']);
  final fields = <String, Object>{
    'name': name!,
    'company': ?_text(body, 'company', max: 150),
    'plan': ?_choice(body['plan'], ContactOptions.plans),
    'message': _text(
      body,
      'message',
      max: 4000,
      required: 'Tell us what you need',
    )!,
  };

  return Enquiry._(
    source: source,
    kind: kind,
    contact: contact,
    contactType: contactType,
    fields: fields,
  );
}

bool _isEmail(String v) => v.length <= 254 && _email.hasMatch(v.trim());

(String, ContactType) _contact(Object? value) {
  const message = 'Enter an email address or phone number';
  if (value is! String) throw InvalidEnquiry(message);
  final v = value.trim();
  if (v.contains('@')) {
    if (!_isEmail(v)) throw InvalidEnquiry('Enter a valid email address');
    return (v.toLowerCase(), ContactType.email);
  }
  if (v.length > 30 || !_phoneShape.hasMatch(v)) throw InvalidEnquiry(message);
  final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.length < 7 || digits.length > 15) {
    throw InvalidEnquiry('Enter a valid phone number');
  }
  return ('${v.startsWith('+') ? '+' : ''}$digits', ContactType.phone);
}

/// A trimmed string field; absent, null or blank is "not given".
String? _text(Map body, String key, {required int max, String? required}) {
  final value = body[key];
  if (value != null && value is! String) {
    throw InvalidEnquiry('Expected text for $key');
  }
  final v = (value as String?)?.trim() ?? '';
  if (v.isEmpty) {
    if (required != null) throw InvalidEnquiry(required);
    return null;
  }
  if (v.length > max) throw InvalidEnquiry('$key is too long');
  return v;
}

String? _choice(Object? value, Set<String> allowed) {
  if (value == null) return null;
  if (value is! String || !allowed.contains(value)) {
    throw InvalidEnquiry('Unknown option');
  }
  return value;
}
