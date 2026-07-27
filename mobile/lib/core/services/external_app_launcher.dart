import 'package:url_launcher/url_launcher.dart';
import 'package:vasool_os/features/customer/domain/entities/collection_location.dart';

/// India-only default: stored customer numbers are bare 10-digit numbers
/// (see `CustomerValidation.phone`), so `tel:`/WhatsApp links need a country
/// code prefixed.
const String _defaultCountryCode = '91';

/// URI builders are pure and unit-testable; [launch] is the only part that
/// touches the platform.
final class ExternalAppLauncher {
  const ExternalAppLauncher();

  Uri buildTelUri(String phoneNumber) =>
      Uri(scheme: 'tel', path: _e164(phoneNumber));

  Uri buildWhatsAppUri(String phoneNumber, {String message = ''}) => Uri(
    scheme: 'whatsapp',
    host: 'send',
    queryParameters: <String, String>{
      'phone': _e164(phoneNumber),
      if (message.isNotEmpty) 'text': message,
    },
  );

  Uri buildWhatsAppWebFallbackUri(String phoneNumber, {String message = ''}) =>
      Uri.https(
        'wa.me',
        '/${_e164(phoneNumber).replaceFirst('+', '')}',
        <String, String>{if (message.isNotEmpty) 'text': message},
      );

  Uri buildMapsUri(CollectionLocation location) {
    if (location.hasCoordinates) {
      return Uri.parse(
        'geo:${location.latitude},${location.longitude}'
        '?q=${location.latitude},${location.longitude}(${Uri.encodeComponent(location.label)})',
      );
    }
    final String query = <String>[
      location.address,
      location.city,
      location.state,
      location.pinCode,
    ].where((String part) => part.isNotEmpty).join(', ');
    return Uri.https('www.google.com', '/maps/search/', <String, String>{
      'api': '1',
      'query': query,
    });
  }

  Uri buildMapsWebFallbackUri(CollectionLocation location) {
    if (location.hasCoordinates) {
      return Uri.https('www.google.com', '/maps/search/', <String, String>{
        'api': '1',
        'query': '${location.latitude},${location.longitude}',
      });
    }
    return buildMapsUri(location);
  }

  /// Attempts [uri]; if that fails (e.g. app not installed) tries
  /// [webFallback] when provided. Returns whether either attempt succeeded.
  Future<bool> launch(Uri uri, {Uri? webFallback}) async {
    if (await canLaunchUrl(uri)) {
      return launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    if (webFallback != null && await canLaunchUrl(webFallback)) {
      return launchUrl(webFallback, mode: LaunchMode.externalApplication);
    }
    return false;
  }

  String _e164(String phoneNumber) {
    final String digitsOnly = phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.startsWith(_defaultCountryCode) && digitsOnly.length > 10) {
      return '+$digitsOnly';
    }
    return '+$_defaultCountryCode$digitsOnly';
  }
}
