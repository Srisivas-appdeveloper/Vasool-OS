import 'package:flutter/material.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

class TermsConditionsPage extends StatelessWidget {
  const TermsConditionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.termsAndConditions),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: colorScheme.outlineVariant.withValues(alpha: 0.5)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Vasool OS Terms & Conditions',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Effective Date: July 2026',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    _sectionTitle(theme, '1. License and App Usage'),
                    _sectionBody(
                      theme,
                      'Vasool OS grants your organization a non-exclusive, non-transferable license to use the application for managing recurring payment collections, customer records, and ledger balances.',
                    ),
                    const SizedBox(height: 16),
                    _sectionTitle(theme, '2. User Responsibilities'),
                    _sectionBody(
                      theme,
                      'Users are responsible for maintaining the confidentiality of their credentials, security PINs, and exported backup files. You agree to enter truthful and accurate payment data.',
                    ),
                    const SizedBox(height: 16),
                    _sectionTitle(theme, '3. Data Integrity & Backups'),
                    _sectionBody(
                      theme,
                      'Because Vasool OS functions as an offline-first system, businesses are advised to perform regular local backups via Settings > Backup & Restore to prevent data loss due to damaged devices.',
                    ),
                    const SizedBox(height: 16),
                    _sectionTitle(theme, '4. Modifications & Updates'),
                    _sectionBody(
                      theme,
                      'We reserve the right to update these terms as new modules, cloud backups, and feature enhancements are introduced in future releases.',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(ThemeData theme, String text) {
    return Text(
      text,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _sectionBody(ThemeData theme, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(
          height: 1.5,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
