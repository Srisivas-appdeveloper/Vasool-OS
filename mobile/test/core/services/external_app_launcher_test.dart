import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/services/external_app_launcher.dart';
import 'package:vasool_os/features/customer/domain/entities/collection_location.dart';

void main() {
  const ExternalAppLauncher launcher = ExternalAppLauncher();

  group('buildTelUri', () {
    test('prefixes a bare 10-digit number with the India country code', () {
      expect(launcher.buildTelUri('9876543210').toString(), 'tel:+919876543210');
    });

    test('strips formatting characters before normalizing', () {
      expect(
        launcher.buildTelUri('98765 43210').toString(),
        'tel:+919876543210',
      );
    });

    test('does not double-prefix a number that already has the country code', () {
      expect(
        launcher.buildTelUri('919876543210').toString(),
        'tel:+919876543210',
      );
    });
  });

  group('buildWhatsAppUri', () {
    test('builds a native whatsapp:// deep link with the phone number', () {
      final Uri uri = launcher.buildWhatsAppUri('9876543210');

      expect(uri.scheme, 'whatsapp');
      expect(uri.host, 'send');
      expect(uri.queryParameters['phone'], '+919876543210');
      expect(uri.queryParameters.containsKey('text'), isFalse);
    });

    test('includes an optional message', () {
      final Uri uri = launcher.buildWhatsAppUri(
        '9876543210',
        message: 'Reminder: payment due today',
      );

      expect(uri.queryParameters['text'], 'Reminder: payment due today');
    });

    test('web fallback points at wa.me with the same number', () {
      final Uri uri = launcher.buildWhatsAppWebFallbackUri('9876543210');

      expect(uri.host, 'wa.me');
      expect(uri.pathSegments, <String>['919876543210']);
    });
  });

  group('buildMapsUri', () {
    test('uses a geo: URI when coordinates are available', () {
      const CollectionLocation location = CollectionLocation(
        id: 'loc-1',
        type: CollectionLocationType.shop,
        label: 'Main Shop',
        address: '1 Shop Street',
        city: 'Chennai',
        state: 'Tamil Nadu',
        pinCode: '600002',
        latitude: 13.0827,
        longitude: 80.2707,
      );

      final Uri uri = launcher.buildMapsUri(location);

      expect(uri.scheme, 'geo');
      expect(uri.toString(), contains('13.0827,80.2707'));
    });

    test('falls back to an address search query with no coordinates', () {
      const CollectionLocation location = CollectionLocation(
        id: 'loc-1',
        type: CollectionLocationType.home,
        label: 'Home',
        address: '12 Market Road',
        city: 'Chennai',
        state: 'Tamil Nadu',
        pinCode: '600001',
      );

      final Uri uri = launcher.buildMapsUri(location);

      expect(uri.host, 'www.google.com');
      expect(uri.path, '/maps/search/');
      expect(uri.queryParameters['query'], contains('12 Market Road'));
    });
  });
}
