import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/features/settings/domain/entities/about_info.dart';
import 'package:vasool_os/features/settings/domain/entities/backup_info.dart';
import 'package:vasool_os/features/settings/domain/entities/user_profile.dart';
import 'package:vasool_os/features/settings/presentation/widgets/about_card.dart';
import 'package:vasool_os/features/settings/presentation/widgets/backup_card.dart';
import 'package:vasool_os/features/settings/presentation/widgets/logout_button.dart';
import 'package:vasool_os/features/settings/presentation/widgets/profile_header.dart';
import 'package:vasool_os/features/settings/presentation/widgets/settings_section.dart';
import 'package:vasool_os/features/settings/presentation/widgets/settings_tile.dart';
import 'package:vasool_os/features/settings/presentation/widgets/toggle_setting.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

import 'settings_test_fakes.dart';

Widget _wrap(Widget child) {
  return ProviderScope(
    overrides: [
      authenticationControllerProvider
          .overrideWith(StubAuthenticationController.new),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  group('Settings Reusable Widgets Tests', () {
    testWidgets('SettingsTile renders title, subtitle and triggers onTap', (
      WidgetTester tester,
    ) async {
      bool tapped = false;
      await tester.pumpWidget(_wrap(
        SettingsTile(
          title: 'Account Settings',
          subtitle: 'Manage profile details',
          leading: const Icon(Icons.person),
          onTap: () => tapped = true,
        ),
      ));

      expect(find.text('Account Settings'), findsOneWidget);
      expect(find.text('Manage profile details'), findsOneWidget);
      expect(find.byIcon(Icons.person), findsOneWidget);

      await tester.tap(find.byType(SettingsTile));
      expect(tapped, isTrue);
    });

    testWidgets('SettingsSection groups children with header', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_wrap(
        const SettingsSection(
          title: 'Preferences',
          children: [
            Text('Item 1'),
            Text('Item 2'),
          ],
        ),
      ));

      expect(find.text('PREFERENCES'), findsOneWidget);
      expect(find.text('Item 1'), findsOneWidget);
      expect(find.text('Item 2'), findsOneWidget);
    });

    testWidgets('ProfileHeader displays avatar initials and user details', (
      WidgetTester tester,
    ) async {
      bool editTapped = false;
      await tester.pumpWidget(_wrap(
        ProfileHeader(
          profile: UserProfile.defaultProfile,
          onTapEdit: () => editTapped = true,
        ),
      ));

      expect(find.text('Rajesh Kumar'), findsOneWidget);
      expect(find.text('RK'), findsOneWidget);
      expect(find.text('Senior Field Collector'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.edit_outlined));
      expect(editTapped, isTrue);
    });

    testWidgets('ToggleSetting renders switch and triggers onChanged', (
      WidgetTester tester,
    ) async {
      bool value = false;
      await tester.pumpWidget(_wrap(
        StatefulBuilder(
          builder: (context, setState) => ToggleSetting(
            title: 'Push Notifications',
            subtitle: 'Enable notifications',
            value: value,
            onChanged: (val) => setState(() => value = val),
          ),
        ),
      ));

      expect(find.text('Push Notifications'), findsOneWidget);
      expect(find.byType(Switch), findsOneWidget);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(value, isTrue);
    });

    testWidgets('AboutCard displays branding and version details', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_wrap(
        const AboutCard(aboutInfo: AboutInfo.defaultInfo),
      ));

      expect(find.text('Vasool OS'), findsOneWidget);
      expect(find.textContaining('Version 1.0.0'), findsOneWidget);
      expect(find.text('Production (Offline First)'), findsOneWidget);
    });

    testWidgets('BackupCard triggers export and import actions', (
      WidgetTester tester,
    ) async {
      bool exported = false;
      bool imported = false;

      await tester.pumpWidget(_wrap(
        BackupCard(
          backupInfo: BackupInfo.defaultInfo,
          onExport: () => exported = true,
          onImport: () => imported = true,
        ),
      ));

      expect(find.text('Local Encrypted Database'), findsOneWidget);
      await tester.tap(find.text('Export'));
      expect(exported, isTrue);

      await tester.tap(find.text('Import'));
      expect(imported, isTrue);
    });

    testWidgets('SettingsLogoutButton shows confirmation dialog on tap', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_wrap(const SettingsLogoutButton()));

      expect(find.text('Log out'), findsOneWidget);
      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();

      expect(find.text('Log out of Vasool OS?'), findsOneWidget);
    });
  });
}
