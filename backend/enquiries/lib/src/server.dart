import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'enquiry.dart';
import 'rate_limiter.dart';
import 'store.dart';

/// The service's routes. Firebase Hosting forwards `/api/enquiries` here
/// with the path unchanged.
Handler buildHandler({
  required EnquiryStore store,
  required Set<String> sources,
  RateLimiter? limiter,
}) {
  final rateLimiter = limiter ?? RateLimiter();
  final router = Router()
    ..post('/api/enquiries', (Request request) async {
      final client = clientAddress(request);
      if (!rateLimiter.allow(client)) {
        return _json(429, {'error': 'Too many requests'});
      }
      final Object? body;
      try {
        final text = await _readLimited(request, 16384);
        body = jsonDecode(text);
      } on FormatException {
        return _json(400, {'error': 'Expected a JSON object'});
      } on _TooLarge {
        return _json(413, {'error': 'Request too large'});
      }
      try {
        final enquiry = parseEnquiry(body, sources: sources);
        if (enquiry != null) await store.record(enquiry);
        return _json(201, {'status': 'received'});
      } on InvalidEnquiry catch (e) {
        return _json(400, {'error': e.message});
      }
    });

  return const Pipeline().addMiddleware(_errors()).addHandler(router.call);
}

/// The visitor's address. Behind Firebase Hosting and Cloud Run's front end
/// the left-most `X-Forwarded-For` entry is the client.
String clientAddress(Request request) {
  final forwarded = request.headers['x-forwarded-for'];
  if (forwarded != null && forwarded.isNotEmpty) {
    return forwarded.split(',').first.trim();
  }
  final info = request.context['shelf.io.connection_info'];
  return info is HttpConnectionInfo ? info.remoteAddress.address : 'unknown';
}

class _TooLarge implements Exception {}

Future<String> _readLimited(Request request, int max) async {
  final bytes = <int>[];
  await for (final chunk in request.read()) {
    bytes.addAll(chunk);
    if (bytes.length > max) throw _TooLarge();
  }
  return utf8.decode(bytes, allowMalformed: false);
}

Response _json(int status, Map<String, Object?> body) => Response(
  status,
  body: jsonEncode(body),
  headers: {
    'content-type': 'application/json',
    // Never cached by Hosting's CDN or the browser.
    'cache-control': 'no-store',
  },
);

/// Logs an unexpected failure and answers 500 without leaking it.
Middleware _errors() =>
    (inner) => (request) async {
      try {
        return await inner(request);
      } catch (e, s) {
        stderr.writeln(
          jsonEncode({
            'severity': 'ERROR',
            'message': 'enquiry failed: $e',
            'stack': s.toString(),
          }),
        );
        return _json(500, {'error': 'Could not record the enquiry'});
      }
    };
