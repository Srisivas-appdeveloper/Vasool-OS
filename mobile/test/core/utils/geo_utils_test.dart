import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/utils/geo_utils.dart';

void main() {
  test('distance between identical coordinates is zero', () {
    expect(haversineMeters(13.0827, 80.2707, 13.0827, 80.2707), 0);
  });

  test('distance between two known Chennai coordinates is close to the '
      'expected straight-line value', () {
    // Chennai Central (13.0827, 80.2707) to Chennai Airport (12.9941, 80.1707)
    // is approximately 14.6 km as the crow flies.
    final double meters = haversineMeters(13.0827, 80.2707, 12.9941, 80.1707);

    expect(meters, greaterThan(13500));
    expect(meters, lessThan(15500));
  });

  test('distance increases monotonically with separation', () {
    final double near = haversineMeters(13.0827, 80.2707, 13.0830, 80.2710);
    final double far = haversineMeters(13.0827, 80.2707, 13.2000, 80.4000);

    expect(far, greaterThan(near));
  });
}
