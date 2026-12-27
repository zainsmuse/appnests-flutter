import 'package:appnests/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('absUrl joins relative paths', () {
    expect(absUrl('/assets/logo.png'), 'https://appnests.pages.dev/assets/logo.png');
    expect(absUrl('https://example.com/a.apk'), 'https://example.com/a.apk');
    expect(absUrl(''), '');
  });

  test('StoreApp parses live API shape', () {
    final app = StoreApp({
      'id': 'netpulse',
      'name': 'NetPulse',
      'icon': '/assets/netpulse.png',
      'screenshots': ['/assets/netpulse-shot.png'],
      'downloads': 3,
      'rating': 5,
      'published': true,
    });
    expect(app.name, 'NetPulse');
    expect(app.icon, 'https://appnests.pages.dev/assets/netpulse.png');
    expect(app.downloads, 3);
  });
}
