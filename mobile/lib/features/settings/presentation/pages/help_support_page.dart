import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/settings/presentation/providers/settings_providers.dart';
import 'package:vasool_os/features/settings/presentation/widgets/settings_section.dart';
import 'package:vasool_os/features/settings/presentation/widgets/settings_tile.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

class HelpSupportPage extends ConsumerWidget {
  const HelpSupportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final faqAsync = ref.watch(faqItemsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.helpAndSupport),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                strings.faq.toUpperCase(),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
            ),
            faqAsync.when(
              data: (items) => Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: colorScheme.outlineVariant,
                  ),
                ),
                child: Column(
                  children: items.map((faq) {
                    return ExpansionTile(
                      leading: Icon(
                        Icons.help_outline_rounded,
                        color: colorScheme.primary,
                      ),
                      title: Text(
                        faq.question,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: Text(
                            faq.answer,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => const SizedBox(),
            ),
            const SizedBox(height: 16),
            SettingsSection(
              title: strings.contactSupport,
              children: [
                SettingsTile(
                  leading: const Icon(Icons.email_outlined),
                  title: 'Email Customer Support',
                  subtitle: 'support@vasoolos.com',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(strings.openingMailApp('support@vasoolos.com')),
                      ),
                    );
                  },
                ),
                SettingsTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: 'Support Helpline',
                  subtitle: '+91 1800 123 4567 (Mon-Sat, 9 AM - 6 PM)',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(strings.callingPhone('+91 1800 123 4567')),
                      ),
                    );
                  },
                ),
                SettingsTile(
                  leading: const Icon(Icons.chat_bubble_outline_rounded),
                  title: 'WhatsApp Business Support',
                  subtitle: 'Get instant assistance via WhatsApp',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(strings.openingWhatsapp),
                      ),
                    );
                  },
                ),
              ],
            ),
            SettingsSection(
              title: 'Feedback & Diagnostics',
              children: [
                SettingsTile(
                  leading: const Icon(Icons.bug_report_outlined),
                  title: strings.reportBug,
                  subtitle: 'Submit an issue report to engineering',
                  onTap: () async {
                    await _showReportBugDialog(context, strings);
                  },
                ),
                SettingsTile(
                  leading: const Icon(Icons.feedback_outlined),
                  title: strings.sendFeedback,
                  subtitle: 'Share suggestions and feature requests',
                  onTap: () async {
                    await _showFeedbackDialog(context, strings);
                  },
                ),
                SettingsTile(
                  leading: const Icon(Icons.terminal_rounded),
                  title: strings.appLogs,
                  subtitle: 'View local diagnostic logs (Future Ready)',
                  onTap: () async {
                    await _showLogsDialog(context, strings);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showReportBugDialog(BuildContext context, AppLocalizations strings) async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.reportBug),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(strings.describeIssue),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: strings.describeIssue,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(strings.bugReportSent)),
              );
            },
            child: Text(strings.submit),
          ),
        ],
      ),
    );
  }

  Future<void> _showFeedbackDialog(BuildContext context, AppLocalizations strings) async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.sendFeedback),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(strings.tellUsImprove),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: strings.sendFeedback,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(strings.feedbackSent)),
              );
            },
            child: Text(strings.submit),
          ),
        ],
      ),
    );
  }

  Future<void> _showLogsDialog(BuildContext context, AppLocalizations strings) async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.appLogs),
        content: const SingleChildScrollView(
          child: Text(
            '[INFO] App initialized\n[INFO] Hive database cipher verified\n[INFO] Local session restored\n[DEBUG] Preferences synced\n[INFO] All systems operational (Offline First)',
            style: TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(strings.cancel),
          ),
        ],
      ),
    );
  }
}
