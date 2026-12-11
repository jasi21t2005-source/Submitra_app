import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/router.dart';
import '../../core/strings.dart';
import '../../core/theme/submitra_theme.dart';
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
  bool _isDark = false;
  bool _isLight = false;

  @override
  void initState() {
    super.initState();
    final brightness =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    _isDark = brightness == Brightness.dark;
    _isLight = brightness == Brightness.light;
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: colors.ink,
      appBar: _buildAppBar(context, colors),
      body: _buildBody(context, colors, isDark),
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

  Widget _buildBody(BuildContext context, SubmitraColors colors, bool isDark) {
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Appearance',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        _ThemeToggle(
          selected: _isDark,
          onChanged: (isDark) {
            setState(() {
              _isDark = isDark;
              _isLight = !isDark;
              HapticFeedback.lightImpact();
            });
          },
        ),
        const SizedBox(height: 4),
        _ThemeOption(
          label: 'System',
          value: WidgetsBinding.instance.platformDispatcher.platformBrightness ==
              Brightness.dark,
          onTap: () {
            HapticFeedback.lightImpact();
          },
        ),
        _ThemeOption(
          label: 'Dark',
          value: _isDark,
          onTap: () {
            setState(() {
              _isDark = true;
              _isLight = false;
            });
            HapticFeedback.lightImpact();
          },
        ),
        _ThemeOption(
          label: 'Light',
          value: _isLight,
          onTap: () {
            setState(() {
              _isDark = false;
              _isLight = true;
            });
            HapticFeedback.lightImpact();
          },
        ),
      ],
    );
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
          title: 'Delete all data',
          subtitle: 'Delete all projects and settings',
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
          title: 'Contact',
          subtitle: 'Contact us',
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
    final uri = Uri.parse('mailto:$contactEmailPlaceholder');
    try {
      final launched = await launchUrl(uri);
      if (!launched && mounted) {
        await Clipboard.setData(
          const ClipboardData(text: contactEmailPlaceholder),
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Contact email copied: $contactEmailPlaceholder'),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      await Clipboard.setData(
        const ClipboardData(text: contactEmailPlaceholder),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Contact email copied: $contactEmailPlaceholder'),
        ),
      );
    }
  }

  void _showDeleteConfirm(BuildContext context, SubmitraColors colors) {
    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: const Text('Delete all data'),
        content: const Text(
          'Are you sure you want to delete all projects and settings? This cannot be undone.',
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

class _ThemeToggle extends StatefulWidget {
  final bool selected;
  final ValueChanged<bool> onChanged;

  const _ThemeToggle({
    required this.selected,
    required this.onChanged,
  });

  @override
  State<_ThemeToggle> createState() => _ThemeToggleState();
}

class _ThemeToggleState extends State<_ThemeToggle> {
  late bool _value;

  @override
  void initState() {
    super.initState();
    _value = widget.selected;
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return Switch(
      activeThumbColor: colors.signal,
      activeTrackColor: colors.signal.withValues(alpha: 0.16),
      inactiveTrackColor: colors.hairline,
      inactiveThumbColor: colors.paperMuted,
      value: _value,
      onChanged: (bool newValue) {
        setState(() {
          _value = newValue;
          widget.onChanged(newValue);
        });
      },
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final String label;
  final bool value;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return ListTile(
      title: Text(
        label,
        style: TextStyle(
          fontFamily: 'Manrope',
          color: value ? colors.textPrimary : colors.textTertiary,
        ),
      ),
      trailing: Icon(
        Icons.check_rounded,
        color: value ? colors.signal : colors.textTertiary,
      ),
      onTap: onTap,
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
