import 'package:flutter_test/flutter_test.dart';
import 'package:gts_site/src/design/rich_copy.dart';
import 'package:gts_site/src/enquiry_client.dart';

void main() {
  test('RichCopy splits highlighted runs', () {
    expect(RichCopy.runs('lose **30%** of it'), [
      ('lose ', false),
      ('30%', true),
      (' of it', false),
    ]);
    expect(RichCopy.plain('a **b** c'), 'a b c');
    expect(RichCopy.runs('plain'), [('plain', false)]);
  });

  test('plausibility checks', () {
    expect(isPlausibleEmail('a@b.co'), isTrue);
    expect(isPlausibleEmail('a@b'), isFalse);
    expect(isPlausibleContact('+65 9123 4567'), isTrue);
    expect(isPlausibleContact('ada@example.com'), isTrue);
    expect(isPlausibleContact('abc'), isFalse);
  });
}
