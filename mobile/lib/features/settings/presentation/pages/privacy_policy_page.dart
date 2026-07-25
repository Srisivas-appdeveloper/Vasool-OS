import 'package:flutter/material.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.privacyPolicy),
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
                      'Vasool OS Privacy Policy',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Last updated: July 2026',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    _sectionTitle(theme, '1. Offline-First Data Storage'),
                    _sectionBody(
                      theme,
                      'Vasool OS prioritizes your privacy by keeping all customer records, collection entries, and financial logs strictly stored on your device in an AES-encrypted local Hive database. Data is never transmitted to unauthorized third parties.',
                    ),
                    const SizedBox(height: 16),
                    _sectionTitle(theme, '2. Information We Collect'),
                    _sectionBody(
                      theme,
                      'Only business records, customer contact details, loan amounts, and payment ledger entries created by your authorized collectors are saved locally. No personal analytics or tracking cookies are gathered.',
                    ),
                    const SizedBox(height: 16),
                    _sectionTitle(theme, '3. Device Security & Access'),
                    _sectionBody(
                      theme,
                      'Your sessions are protected by secure hardware credentials. You can enable Biometric Authentication or Auto Logout to secure field collection activity on lost or unattended devices.',
                    ),
                    const SizedBox(height: 16),
                    _sectionTitle(theme, '4. Contact Privacy Officer'),
                    _sectionBody(
                      theme,
                      'For questions regarding data security and privacy compliance, please email privacy@vasoolos.com.',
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
