import 'dart:convert';

import 'package:enquiries/enquiries.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

class _MemoryStore implements EnquiryStore {
  final recorded = <Enquiry>[];
  Object? failWith;
  @override
  Future<void> record(Enquiry enquiry) async {
    if (failWith != null) throw failWith!;
    recorded.add(enquiry);
  }
}

Request _post(Object body, {String ip = '203.0.113.7', String? raw}) => Request(
  'POST',
  Uri.parse('http://localhost/api/enquiries'),
  body: raw ?? jsonEncode(body),
  headers: {
    'content-type': 'application/json',
    'x-forwarded-for': '$ip, 10.0.0.1',
  },
);

void main() {
  late _MemoryStore store;
  late Handler handler;

  setUp(() {
    store = _MemoryStore();
    handler = buildHandler(store: store, sources: {'gts-home', 'gts-contact'});
  });

  Future<(int, Map<String, dynamic>)> send(Request r) async {
    final res = await handler(r);
    return (
      res.statusCode,
      jsonDecode(await res.readAsString()) as Map<String, dynamic>,
    );
  }

  test('records a valid enquiry, normalised', () async {
    final (status, body) = await send(
      _post({'email': '  Owner@Shop.Example ', 'source': 'gts-home'}),
    );
    expect(status, 201);
    expect(body, {'status': 'received'});
    expect(store.recorded.single.contact, 'owner@shop.example');
    expect(store.recorded.single.source, 'gts-home');
  });

  test('the same address on the same site maps to one record', () {
    final a = Enquiry.email(email: 'A@b.co', source: 'gts-home');
    final b = Enquiry.email(email: 'a@b.co ', source: 'gts-home');
    final c = Enquiry.email(email: 'a@b.co', source: 'other');
    expect(a.id, b.id);
    expect(a.id, isNot(c.id));
  });

  test('refuses malformed addresses, unknown sites and non-objects', () async {
    // Each from its own address: refused requests count toward the limit.
    for (final (i, body) in [
      {'email': 'nope', 'source': 'gts-home'},
      {'email': '${'a' * 250}@b.co', 'source': 'gts-home'},
      {'email': 'a@b.co', 'source': 'somewhere-else'},
      {'email': 'a@b.co'},
      ['a@b.co'],
    ].indexed) {
      final (status, _) = await send(_post(body, ip: '192.0.2.$i'));
      expect(status, 400, reason: '$body');
    }
    final (status, _) = await send(_post({}, raw: 'not json'));
    expect(status, 400);
    expect(store.recorded, isEmpty);
  });

  test(
    'a filled honeypot is answered like success and stored nowhere',
    () async {
      final (status, body) = await send(
        _post({
          'email': 'bot@spam.example',
          'source': 'gts-home',
          'website': 'x',
        }),
      );
      expect(status, 201);
      expect(body, {'status': 'received'});
      expect(store.recorded, isEmpty);
    },
  );

  test('refuses an oversized body', () async {
    final (status, _) = await send(
      _post({}, raw: '{"email":"${'a' * 20000}"}'),
    );
    expect(status, 413);
  });

  test('limits bursts per client address, not globally', () async {
    for (var i = 0; i < 5; i++) {
      expect(
        (await send(
          _post({'email': 'a$i@b.co', 'source': 'gts-home'}),
        )).$1,
        201,
      );
    }
    expect(
      (await send(_post({'email': 'x@b.co', 'source': 'gts-home'}))).$1,
      429,
    );
    expect(
      (await send(
        _post({
          'email': 'y@b.co',
          'source': 'gts-home',
        }, ip: '198.51.100.1'),
      )).$1,
      201,
    );
  });

  test('the window slides', () {
    var now = DateTime(2026, 10, 2);
    final limiter = RateLimiter(
      limit: 2,
      window: const Duration(minutes: 10),
      clock: () => now,
    );
    expect(limiter.allow('c'), isTrue);
    expect(limiter.allow('c'), isTrue);
    expect(limiter.allow('c'), isFalse);
    now = now.add(const Duration(minutes: 11));
    expect(limiter.allow('c'), isTrue);
  });

  group('forms', () {
    Map<String, Object?> info([Map<String, Object?> extra = const {}]) => {
      'source': 'gts-contact',
      'kind': 'contact',
      'name': ' Sam ',
      'contact': 'Sam@Shop.Example',
      'message': 'Hi',
      ...extra,
    };

    test('records a contact form, trimmed and normalised', () async {
      final (status, _) = await send(
        _post(info({'company': ' Shop Co ', 'plan': null})),
      );
      expect(status, 201);
      final e = store.recorded.single;
      expect(e.kind, EnquiryKind.contact);
      expect(e.source, 'gts-contact');
      expect(e.contact, 'sam@shop.example');
      expect(e.contactType, ContactType.email);
      expect(e.fields, {'name': 'Sam', 'company': 'Shop Co', 'message': 'Hi'});
    });

    test('accepts a phone number, keeping digits and a leading +', () async {
      final (status, _) = await send(_post(info({'contact': '+65 9789-5638'})));
      expect(status, 201);
      expect(store.recorded.single.contact, '+6597895638');
      expect(store.recorded.single.contactType, ContactType.phone);
    });

    test('records the plan asked about', () async {
      final (status, _) = await send(_post(info({'plan': 'growth'})));
      expect(status, 201);
      expect(store.recorded.single.fields['plan'], 'growth');
    });

    test('refuses what the form would never send', () async {
      for (final (i, (body, message)) in [
        (info({'name': '  '}), 'Enter your name'),
        (
          info({'contact': 'call me'}),
          'Enter an email address or phone number',
        ),
        (info({'contact': '12345'}), 'Enter a valid phone number'),
        (info({'contact': 'a@b'}), 'Enter a valid email address'),
        (info({'kind': 'other'}), 'Unknown kind'),
        (info({'name': 'x' * 101}), 'name is too long'),
        (info({'company': 7}), 'Expected text for company'),
        (info({'message': ' '}), 'Tell us what you need'),
        (info({'message': 'x' * 4001}), 'message is too long'),
        (info({'plan': 'enterprise'}), 'Unknown option'),
      ].indexed) {
        final (status, res) = await send(_post(body, ip: '192.0.2.${i + 50}'));
        expect(status, 400, reason: '$body');
        expect(res['error'], message);
      }
      expect(store.recorded, isEmpty);
    });

    test('an identical resend is one record; a changed one is another', () {
      Enquiry parse(Map<String, Object?> b) =>
          parseEnquiry(b, sources: {'gts-contact'})!;
      final a = parse(info({'message': 'one'}));
      expect(parse(info({'message': 'one'})).id, a.id);
      expect(parse(info({'message': 'two'})).id, isNot(a.id));
      // The address alone keeps its own, older identity.
      expect(
        Enquiry.email(email: 'sam@shop.example', source: 'gts-contact').id,
        isNot(a.id),
      );
    });
  });

  test('a store failure is a 500 that does not leak the cause', () async {
    store.failWith = StateError('credentials for projects/gts-site expired');
    final (status, body) = await send(
      _post({'email': 'a@b.co', 'source': 'gts-home'}),
    );
    expect(status, 500);
    expect(jsonEncode(body), isNot(contains('gts-site')));
  });

  test('only POST /api/enquiries exists', () async {
    final get = await handler(
      Request('GET', Uri.parse('http://localhost/api/enquiries')),
    );
    expect(get.statusCode, anyOf(404, 405));
    final other = await handler(
      Request('POST', Uri.parse('http://localhost/api/other')),
    );
    expect(other.statusCode, 404);
  });
}
