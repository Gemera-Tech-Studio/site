import 'dart:convert';

import 'package:http/http.dart' as http;

import 'enquiry.dart';

abstract interface class EnquiryStore {
  Future<void> record(Enquiry enquiry);
}

/// Firestore refused or failed a write.
class StoreFailure implements Exception {
  StoreFailure(this.status, this.body);
  final int status;
  final String body;
  @override
  String toString() => 'Firestore answered $status: $body';
}

/// Stores enquiries in the `enquiries` collection of the project's
/// `(default)` Firestore database, through the REST `documents:commit` call.
///
/// Every record carries `kind` (`email` or `contact`), `contact` and
/// `contactType`, and `email` when the contact is an address.
///
/// The first submission creates the record; later ones only bump
/// `submissions` and `lastSubmittedAt`, so `status` — which the operator
/// edits while following up — is never overwritten.
class FirestoreEnquiryStore implements EnquiryStore {
  FirestoreEnquiryStore({
    required this.client,
    required this.projectId,
    String rootUrl = 'https://firestore.googleapis.com/',
  }) : _commit = Uri.parse(
         '${rootUrl}v1/projects/$projectId/databases/(default)/documents:commit',
       );

  final http.Client client;
  final String projectId;
  final Uri _commit;

  static const collection = 'enquiries';

  @override
  Future<void> record(Enquiry enquiry) async {
    final name =
        'projects/$projectId/databases/(default)/documents/'
        '$collection/${enquiry.id}';
    const bump = [
      {'fieldPath': 'lastSubmittedAt', 'setToServerValue': 'REQUEST_TIME'},
      {
        'fieldPath': 'submissions',
        'increment': {'integerValue': '1'},
      },
    ];

    final created = await _write({
      'update': {
        'name': name,
        'fields': {
          'source': {'stringValue': enquiry.source},
          'kind': {'stringValue': enquiry.kind.name},
          'contact': {'stringValue': enquiry.contact},
          'contactType': {'stringValue': enquiry.contactType.name},
          if (enquiry.contactType == ContactType.email)
            'email': {'stringValue': enquiry.contact},
          for (final MapEntry(:key, :value) in enquiry.fields.entries)
            key: _value(value),
          'status': {'stringValue': 'new'},
        },
      },
      'currentDocument': {'exists': false},
      'updateTransforms': [
        {'fieldPath': 'firstSubmittedAt', 'setToServerValue': 'REQUEST_TIME'},
        ...bump,
      ],
    });
    // 409: already recorded — count the repeat and move on.
    if (created.statusCode == 409) {
      _check(
        await _write({
          'transform': {'document': name, 'fieldTransforms': bump},
          'currentDocument': {'exists': true},
        }),
      );
    } else {
      _check(created);
    }
  }

  /// The form fields are strings and lists of strings.
  static Map<String, Object> _value(Object value) => switch (value) {
    final List<String> l => {
      'arrayValue': {
        'values': [
          for (final s in l) {'stringValue': s},
        ],
      },
    },
    _ => {'stringValue': '$value'},
  };

  Future<http.Response> _write(Map<String, Object?> write) => client.post(
    _commit,
    headers: {'content-type': 'application/json'},
    body: jsonEncode({
      'writes': [write],
    }),
  );

  void _check(http.Response response) {
    if (response.statusCode != 200) {
      throw StoreFailure(response.statusCode, response.body);
    }
  }
}
