import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/router.dart';
import '../../core/strings.dart';
import '../../core/theme/submitra_theme.dart';
import '../../core/theme/theme_preference.dart';
import '../../data/repositories/project_repository.dart';

/// Settings screen - grouped preferences and actions.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final GlobalKey _exportTileKey = GlobalKey();
  bool _isExporting = false;
  bool _isSavingTheme = false;

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;

    return Scaffold(
      backgroundColor: colors.ink,
      appBar: _buildAppBar(context, colors),
      body: _buildBody(context, colors),
    );
  }

  AppBar _buildAppBar(BuildContext context, SubmitraColors colors) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: Text(
        'Settings',
        style: TextStyle(color: colors.textPrimary),
      ),
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 20,
          color: colors.textPrimary,
        ),
        onPressed: () => safePop(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SubmitraColors colors) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildAppearanceSection(context, colors),
        const Divider(height: 32),
        _buildDataSection(context, colors),
        const Divider(height: 32),
        _buildAboutSection(context, colors),
      ],
    );
  }

  Widget _buildAppearanceSection(
    BuildContext context,
    SubmitraColors colors,
  ) {
    final preference = ThemePreference.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          settingsAppearance,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        RadioGroup<ThemeMode>(
          groupValue: preference.mode,
          onChanged: (mode) {
            if (mode != null) _saveTheme(preference, mode);
          },
          child: Column(
            children: [
              for (final (mode, label) in const [
                (ThemeMode.system, settingsThemeSystem),
                (ThemeMode.dark, settingsThemeDark),
                (ThemeMode.light, settingsThemeLight),
              ])
                RadioListTile<ThemeMode>(
                  value: mode,
                  enabled: !_isSavingTheme,
                  title: Text(label),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _saveTheme(ThemePreference preference, ThemeMode mode) async {
    if (_isSavingTheme || mode == preference.mode) return;
    setState(() => _isSavingTheme = true);
    HapticFeedback.lightImpact();
    try {
      await preference.setMode(mode);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save the appearance setting.')),
      );
    } finally {
      if (mounted) setState(() => _isSavingTheme = false);
    }
  }

  Widget _buildDataSection(BuildContext context, SubmitraColors colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Data',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          key: _exportTileKey,
          child: _SettingRow(
            leading: Icons.download_rounded,
            title: 'Export all projects',
            subtitle: 'JSON via share sheet',
            onTap: _onExportProjects,
          ),
        ),
        const SizedBox(height: 8),
        _SettingRow(
          leading: Icons.upload_rounded,
          title: 'Import projects',
          subtitle: 'Paste exported JSON to merge',
          onTap: _onImportProjects,
        ),
        const SizedBox(height: 8),
        _SettingRow(
          leading: Icons.delete_rounded,
          title: settingsDataDelete,
          subtitle: 'Remove all saved projects from this device',
          onTap: () => _showDeleteConfirm(context, colors),
        ),
      ],
    );
  }

  Future<void> _onExportProjects() async {
    if (_isExporting) return;
    _isExporting = true;
    HapticFeedback.lightImpact();
    try {
      final projects = ProjectRepository.instance.getAll();
      if (projects.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No projects to export yet.')),
        );
        return;
      }

      final jsonText = ProjectRepository.instance.exportAllJson();
      Rect? shareOrigin;
      final renderBox = _exportTileKey.currentContext?.findRenderObject();
      if (renderBox is RenderBox && renderBox.attached && renderBox.hasSize) {
        final offset = renderBox.localToGlobal(Offset.zero);
        final origin = offset & renderBox.size;
        if (origin.isFinite && !origin.isEmpty) shareOrigin = origin;
      }

      try {
        final result = await Share.share(
          jsonText,
          subject: 'Submitra Projects Export',
          sharePositionOrigin: shareOrigin,
        );
        if (result.status != ShareResultStatus.unavailable) return;
      } catch (_) {
        // Sharing can fail when the platform has no available share target.
      }
      if (!mounted) return;
      await Clipboard.setData(ClipboardData(text: jsonText));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Exported JSON copied to clipboard.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(toastExportFailed)),
      );
    } finally {
      _isExporting = false;
    }
  }

  Future<void> _onImportProjects() async {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    await context.push<void>('/settings/import');
  }

  Widget _buildAboutSection(BuildContext context, SubmitraColors colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'About',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        _SettingRow(
          leading: Icons.info_rounded,
          title: 'Privacy Policy',
          subtitle: 'Submitra\'s privacy policy',
          onTap: () {
            HapticFeedback.lightImpact();
            context.push('/privacy-policy');
          },
        ),
        const SizedBox(height: 8),
        _SettingRow(
          leading: Icons.description_rounded,
          title: 'Disclaimer',
          subtitle: 'Terms and limitations',
          onTap: () {
            HapticFeedback.lightImpact();
            context.push('/disclaimer');
          },
        ),
        const SizedBox(height: 8),
        _SettingRow(
          leading: Icons.contact_phone_rounded,
          title: settingsContact,
          subtitle: supportEmail,
          onTap: _onContactTap,
        ),
        const SizedBox(height: 8),
        ListTile(
          title: Text(
            'Version',
            style: TextStyle(color: colors.textPrimary),
          ),
          trailing: Text(
            appVersion,
            style: TextStyle(
              color: colors.textTertiary,
            ),
          ),
          dense: true,
        ),
      ],
    );
  }

  Future<void> _onContactTap() async {
    HapticFeedback.lightImpact();
    final uri = Uri(scheme: 'mailto', path: supportEmail);
    try {
      final launched = await launchUrl(uri);
      if (!launched && mounted) {
        await Clipboard.setData(
          const ClipboardData(text: supportEmail),
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Contact email copied: $supportEmail'),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      await Clipboard.setData(
        const ClipboardData(text: supportEmail),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Contact email copied: $supportEmail'),
        ),
      );
    }
  }

  void _showDeleteConfirm(BuildContext context, SubmitraColors colors) {
    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: const Text(settingsDataDelete),
        content: const Text(
          'Delete all projects saved on this device? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await ProjectRepository.instance.clearAll();
              HapticFeedback.lightImpact();
              if (!mounted) return;
              ScaffoldMessenger.of(this.context).showSnackBar(
                const SnackBar(content: Text('All projects deleted.')),
              );
            },
            child: Text(
              'Delete',
              style: TextStyle(color: colors.rejected),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final IconData leading;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingRow({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return ListTile(
      leading: Icon(
        leading,
        color: colors.textSecondary,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontFamily: 'Manrope',
          color: colors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontFamily: 'Manrope',
          color: colors.textTertiary,
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios_rounded,
        size: 16,
        color: colors.textTertiary,
      ),
      onTap: onTap,
    );
  }
}
