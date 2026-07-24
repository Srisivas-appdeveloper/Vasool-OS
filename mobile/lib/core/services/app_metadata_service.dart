import 'package:equatable/equatable.dart';
import 'package:package_info_plus/package_info_plus.dart';

final class AppMetadata extends Equatable {
  const AppMetadata({
    required this.version,
    required this.buildNumber,
    required this.packageName,
  });

  final String version;
  final String buildNumber;
  final String packageName;

  @override
  List<Object?> get props => <Object?>[version, buildNumber, packageName];
}

abstract interface class AppMetadataService {
  Future<AppMetadata> load();
}

final class PackageAppMetadataService implements AppMetadataService {
  @override
  Future<AppMetadata> load() async {
    final PackageInfo info = await PackageInfo.fromPlatform();
    return AppMetadata(
      version: info.version,
      buildNumber: info.buildNumber,
      packageName: info.packageName,
    );
  }
}
