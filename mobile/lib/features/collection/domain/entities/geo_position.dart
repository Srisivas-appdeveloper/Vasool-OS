import 'package:equatable/equatable.dart';

/// A plain lat/long pair, decoupled from any specific location package so
/// the domain layer doesn't depend on `geolocator`.
final class GeoPosition extends Equatable {
  const GeoPosition({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => <Object?>[latitude, longitude];
}
