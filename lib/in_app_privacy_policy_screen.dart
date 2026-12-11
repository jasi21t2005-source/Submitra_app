import 'package:flutter/material.dart';

import 'core/router.dart';
import 'core/strings.dart';
import 'core/theme/submitra_theme.dart';

class InAppPrivacyPolicyScreen extends StatelessWidget {
  const InAppPrivacyPolicyScreen({super.key});

  static const _sections = <(String, String)>[
    (
      'Information stored on your device',
      'Submitra saves the project details you enter or import in local app storage. '
          'These can include app names, bundle identifiers, store targets, app features, '
          'SDK selections, descriptions of data use, permission descriptions, checklist '
          'progress, and project timestamps. Submitra uses this information to organize '
          'your projects and track submission readiness. Your appearance preference '
          'and onboarding status are also stored locally.',
    ),
    (
      'Accounts, analytics, and tracking',
      'Submitra works offline and has no account, sign-in, project server, or cloud sync. '
          'The app does not send projects, device identifiers, usage analytics, or crash '
          'reports to the developer. It contains no advertising or cross-app tracking. '
          'SDKs shown in the catalog are references for your own app.',
    ),
    (
      'Rejection messages and device permissions',
      'The Rejection Decoder processes the text you enter on your device and does not '
          'save it as part of a project. The permissions editor records descriptions for '
          'your app. Submitra does not use that editor to access the camera, microphone, '
          'photos, contacts, or location on your device.',
    ),
    (
      'Importing, exporting, and copying',
      'You can paste a Submitra JSON backup to import projects. The Paste button reads '
          'text from your clipboard when you tap it. Export all projects passes a JSON '
          'copy of your projects to your platform’s sharing feature or copies it to the '
          'clipboard if sharing is unavailable. The backup contains the project details '
          'you entered, including any personal information you included. Apps and '
          'services you share with handle the copy under their own policies.',
    ),
    (
      'Retention, deletion, and backups',
      'Projects stay in local app storage until you delete them. In Settings, choose '
          'Delete all projects to remove every saved project. Appearance and onboarding '
          'preferences remain in local settings. Clearing the app’s local data or '
          'uninstalling it removes its local storage. Exports, shared copies, and device '
          'backups are managed separately and may still contain those projects. Exported '
          'JSON is readable text. Submitra has no server copy it can retrieve or delete for you.',
    ),
    (
      'Support and external services',
      'Choosing Contact opens your email app when available. If you send a message, '
          'the support inbox receives your email address and what you send, including '
          'any attachments. This information is used to respond and follow up. Email '
          'providers handle those messages under their own policies. External websites '
          'you open are also governed by their own privacy policies.',
    ),
    (
      'Children’s privacy',
      'Submitra is a tool for app developers and does not ask users for their age or '
          'create accounts for children. Please contact support if a child has sent '
          'personal information by email.',
    ),
    (
      'Policy updates and contact',
      'The latest policy date appears at the top of this page. For privacy questions '
          'or requests about information you sent to support, email $supportEmail.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.ink,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => safePop(context),
        ),
        title: const Text(settingsPrivacyPolicy),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: SelectionArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Last updated December 11, 2026',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Submitra keeps projects on your device. You choose what '
                      'to export, share, or send to support.',
                    ),
                    for (final (title, body) in _sections) ...[
                      const SizedBox(height: 24),
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: textTheme.titleMedium?.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        body,
                        style: textTheme.bodyMedium?.copyWith(height: 1.55),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
