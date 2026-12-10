@Tags(['emulator'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:enquiries/enquiries.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

/// Runs the real store against the Firestore emulator:
///   firebase emulators:exec --only firestore --project demo-enquiries \
///     'dart test --tags emulator'
void main() {
  final host = Platform.environment['FIRESTORE_EMULATOR_HOST'];
  const project = 'demo-enquiries';

  Future<Map<String, dynamic>> read(Enquiry e) async {
    final res = await http.get(
      Uri.parse(
        'http://$host/v1/projects/$project/databases/(default)/documents/'
        'enquiries/${e.id}',
      ),
      headers: {'authorization': 'Bearer owner'},
    );
    expect(res.statusCode, 200, reason: res.body);
    return (jsonDecode(res.body) as Map<String, dynamic>)['fields']
        as Map<String, dynamic>;
  }

  test(
    'first submission creates the record; repeats only count',
    () async {
      final store = FirestoreEnquiryStore(
        client: _OwnerClient(),
        projectId: project,
        rootUrl: 'http://$host/',
      );
      final enquiry = Enquiry.email(
        email: 'owner+${DateTime.now().microsecondsSinceEpoch}@shop.example',
        source: 'gts-contact',
      );

      await store.record(enquiry);
      var fields = await read(enquiry);
      expect(fields['email'], {'stringValue': enquiry.contact});
      expect(fields['kind'], {'stringValue': 'email'});
      expect(fields['contactType'], {'stringValue': 'email'});
      expect(fields['source'], {'stringValue': 'gts-contact'});
      expect(fields['status'], {'stringValue': 'new'});
      expect(fields['submissions'], {'integerValue': '1'});
      final first = fields['firstSubmittedAt']['timestampValue'] as String;
      expect(fields['lastSubmittedAt']['timestampValue'], first);

      // The operator marks it handled; a resubmission must not undo that.
      await http.patch(
        Uri.parse(
          'http://$host/v1/projects/$project/databases/(default)/documents/'
          'enquiries/${enquiry.id}?updateMask.fieldPaths=status',
        ),
        headers: {'authorization': 'Bearer owner'},
        body: jsonEncode({
          'fields': {
            'status': {'stringValue': 'contacted'},
          },
        }),
      );

      await Future<void>.delayed(const Duration(milliseconds: 20));
      await store.record(enquiry);
      fields = await read(enquiry);
      expect(fields['submissions'], {'integerValue': '2'});
      expect(fields['status'], {'stringValue': 'contacted'});
      expect(fields['firstSubmittedAt']['timestampValue'], first);
      expect(
        DateTime.parse(
          fields['lastSubmittedAt']['timestampValue'] as String,
        ).isAfter(DateTime.parse(first)),
        isTrue,
      );
    },
    skip: host == null ? 'FIRESTORE_EMULATOR_HOST is not set' : false,
  );

  test(
    'a contact form stores its fields',
    () async {
      final store = FirestoreEnquiryStore(
        client: _OwnerClient(),
        projectId: project,
        rootUrl: 'http://$host/',
      );
      final enquiry = parseEnquiry(
        {
          'source': 'gts-home',
          'kind': 'contact',
          'name': 'Sam',
          'contact': '+65 9789 5638',
          'message': 'Contact ${DateTime.now().microsecondsSinceEpoch}',
          'plan': 'growth',
        },
        sources: {'gts-home'},
      )!;

      await store.record(enquiry);
      final fields = await read(enquiry);
      expect(fields['kind'], {'stringValue': 'contact'});
      expect(fields['contact'], {'stringValue': '+6597895638'});
      expect(fields['contactType'], {'stringValue': 'phone'});
      expect(fields.containsKey('email'), isFalse);
      expect(fields['name'], {'stringValue': 'Sam'});
      expect(fields['plan'], {'stringValue': 'growth'});
      expect(fields['status'], {'stringValue': 'new'});
      expect(fields['submissions'], {'integerValue': '1'});
    },
    skip: host == null ? 'FIRESTORE_EMULATOR_HOST is not set' : false,
  );
}

class _OwnerClient extends http.BaseClient {
  final _inner = http.Client();
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers['authorization'] = 'Bearer owner';
    return _inner.send(request);
  }
}
