import 'package:equatable/equatable.dart';

class AboutInfo extends Equatable {
  const AboutInfo({
    required this.appName,
    required this.appVersion,
    required this.buildNumber,
    required this.environment,
    required this.companyName,
    required this.companyWebsite,
    required this.supportEmail,
  });

  static const AboutInfo defaultInfo = AboutInfo(
    appName: 'Vasool OS',
    appVersion: '1.0.0',
    buildNumber: '100',
    environment: 'Production (Offline First)',
    companyName: 'Vasool OS Technologies Pvt Ltd',
    companyWebsite: 'https://vasoolos.com',
    supportEmail: 'support@vasoolos.com',
  );

  final String appName;
  final String appVersion;
  final String buildNumber;
  final String environment;
  final String companyName;
  final String companyWebsite;
  final String supportEmail;

  @override
  List<Object?> get props => <Object?>[
        appName,
        appVersion,
        buildNumber,
        environment,
        companyName,
        companyWebsite,
        supportEmail,
      ];
}
