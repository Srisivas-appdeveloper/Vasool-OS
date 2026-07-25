import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/features/settings/domain/entities/about_info.dart';
import 'package:vasool_os/features/settings/presentation/providers/settings_providers.dart';
import 'package:vasool_os/features/settings/presentation/widgets/about_card.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

class AboutPage extends ConsumerWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final aboutAsync = ref.watch(aboutInfoProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.about),
      ),
      body: aboutAsync.when(
        data: (info) => _buildBody(context, info, strings),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => _buildBody(context, AboutInfo.defaultInfo, strings),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AboutInfo info, AppLocalizations strings) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          AboutCard(aboutInfo: info),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => context.push(AppRoutes.settingsLicenses),
            icon: const Icon(Icons.copyright_rounded),
            label: Text(strings.licenses),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
