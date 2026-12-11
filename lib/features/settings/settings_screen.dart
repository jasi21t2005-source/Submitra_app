import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/strings.dart';
import '../../core/theme/submitra_theme.dart';

/// Settings screen - grouped preferences and actions.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isDark = false;
  bool _isLight = false;
  bool _hapticsEnabled = true;

  @override
  void initState() {
    super.initState();
    final brightness = WidgetsBinding.instance.platformDispatcher
        .platformBrightness;
    _isDark = brightness == Brightness.dark;
    _isLight = brightness == Brightness.light;
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: colors.ink,
      appBar: _buildAppBar(context, colors, isDark),
      body: _buildBody(context, colors, isDark),
    );
  }

  AppBar _buildAppBar(BuildContext context, SubmitraColors colors, bool isDark) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: const Text('Settings'),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () => context.pop(),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SubmitraColors colors, bool isDark) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildAppearanceSection(context, colors, isDark),
        const Divider(height: 32),
        _buildDataSection(context, colors),
        const Divider(height: 32),
        _buildAboutSection(context, colors),
      ],
    );
  }

  Widget _buildAppearanceSection(
      BuildContext context, SubmitraColors colors, bool isDark) {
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
          value: WidgetsBinding.instance.platformDispatcher
              .platformBrightness == Brightness.dark,
          activeColor: colors.signal,
          inactiveColor: colors.textTertiary,
          onTap: () {
            HapticFeedback.lightImpact();
          },
        ),
        _ThemeOption(
          label: 'Dark',
          value: _isDark,
          activeColor: colors.signal,
          inactiveColor: colors.textTertiary,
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
          activeColor: colors.signal,
          inactiveColor: colors.textTertiary,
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

  Widget _buildDataSection(
      BuildContext context, SubmitraColors colors) {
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
        _SettingRow(
          leading: Icons.download_rounded,
          title: 'Export all projects',
          subtitle: 'JSON via share sheet',
          onTap: () {
            HapticFeedback.lightImpact();
          },
        ),
        const SizedBox(height: 8),
        _SettingRow(
          leading: Icons.upload_rounded,
          title: 'Import projects',
          subtitle: 'Paste exported JSON to merge',
          onTap: () {
            HapticFeedback.lightImpact();
            context.go('/settings/import');
          },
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

  Widget _buildAboutSection(
      BuildContext context, SubmitraColors colors) {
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
            context.go('/privacy-policy');
            HapticFeedback.lightImpact();
          },
        ),
        const SizedBox(height: 8),
        _SettingRow(
          leading: Icons.description_rounded,
          title: 'Disclaimer',
          subtitle: 'Terms and limitations',
          onTap: () {
            context.go('/disclaimer');
            HapticFeedback.lightImpact();
          },
        ),
        const SizedBox(height: 8),
        _SettingRow(
          leading: Icons.contact_phone_rounded,
          title: 'Contact',
          subtitle: 'Contact us',
          onTap: () {
            final url = 'mailto:${contactEmailPlaceholder}';
            launchUrl(Uri.parse(url));
            HapticFeedback.lightImpact();
          },
        ),
        const SizedBox(height: 8),
        ListTile(
          title: const Text('Version'),
          trailing: Text(
            '1.0.0',
            style: TextStyle(
              color: colors.textTertiary,
            ),
          ),
          dense: true,
        ),
      ],
    );
  }

  void _showDeleteConfirm(BuildContext context, SubmitraColors colors) {
    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Delete all data'),
        content: const Text(
            'Are you sure you want to delete all projects and settings? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              HapticFeedback.lightImpact();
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
      activeColor: colors.signal,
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
  final Color activeColor;
  final Color inactiveColor;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.label,
    required this.value,
    required this.activeColor,
    required this.inactiveColor,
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
