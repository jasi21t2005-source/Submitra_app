import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/theme/submitra_theme.dart';
import '../../data/models/project.dart';

/// Project Editor - create & edit modal full-screen sheet.
class ProjectEditorScreen extends StatefulWidget {
  const ProjectEditorScreen({super.key});

  @override
  State<ProjectEditorScreen> createState() => _ProjectEditorScreenState();
}

class _ProjectEditorScreenState extends State<ProjectEditorScreen>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _appNameController;
  late final TextEditingController _bundleIdController;
  late final ScrollController _scrollController;
  bool _isEditing = false;
  Color _selectedColor = SubmitraColors.dark().signal;
  final Set<StoreTarget> _selectedStores = {};
  final Map<String, bool> _appTraits = {
    'hasAccounts': false,
    'thirdPartyLogin': false,
    'hasIAP': false,
    'hasSubscriptions': false,
    'hasAds': false,
    'hasUGC': false,
    'forKids': false,
    'usesTracking': false,
  };
  String? _validationError;
  bool _formValid = false;

  @override
  void initState() {
    super.initState();
    _appNameController = TextEditingController();
    _bundleIdController = TextEditingController();
    _scrollController = ScrollController();
    _initializeForm();
  }

  @override
  void dispose() {
    _appNameController.dispose();
    _bundleIdController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _initializeForm() {
    _updateFormValidity();
  }

  void _updateFormValidity() {
    final name = _appNameController.text.trim();
    final validName = name.isNotEmpty && name.length <= 30;
    final hasStore = _selectedStores.isNotEmpty;
    setState(() {
      _formValid = validName && hasStore;
      _validationError =
          validName ? null : 'App name must be 1-30 characters';
    });
  }

  String? _validateBundleId(String? value) {
    if (value == null || value.isEmpty) return null;
    final regex = RegExp(r'^[a-zA-Z0-9]([a-zA-Z0-9._-]*[a-zA-Z0-9])?$');
    if (!regex.hasMatch(value)) {
      return 'Enter a valid reverse-DNS format (e.g. com.company.app)';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: colors.ink,
      appBar: _buildAppBar(context, colors, isDark),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEditing ? 'Edit project' : 'New project',
              style: TextStyle(
                fontFamily: 'InstrumentSerif',
                fontSize: 30,
                height: 34 / 30,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.3,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _appNameController,
              decoration: const InputDecoration(
                labelText: 'App name',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _bundleIdController,
              decoration: const InputDecoration(
                labelText: 'Bundle ID',
                hintText: 'com.company.app',
              ),
              keyboardType: TextInputType.text,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9._-]')),
              ],
              onChanged: (_) {
                _bundleIdController.text = _bundleIdController.text
                    .split('/')
                    .last;
                _updateFormValidity();
              },
              validator: _validateBundleId,
            ),
            const SizedBox(height: 12),
            _buildStoresSection(colors, isDark),
            const SizedBox(height: 12),
            _buildColorSection(colors, isDark),
            const SizedBox(height: 12),
            _buildAboutSection(colors, isDark),
            const SizedBox(height: 24),
            _buildSaveButton(colors, isDark),
          ],
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context, SubmitraColors colors, bool isDark) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: Text(
        _isEditing ? 'Edit project' : 'New project',
        style: TextStyle(
          fontFamily: 'InstrumentSerif',
          fontSize: 20,
          height: 22 / 20,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.3,
          color: colors.textPrimary,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.close),
          onPressed: _onCancel,
        ),
      ],
    );
  }

  Widget _buildStoresSection(SubmitraColors colors, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Stores',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            _StoreToggle(
              label: 'App Store',
              isSelected: _selectedStores.contains(StoreTarget.appStore),
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedStores.add(StoreTarget.appStore);
                  } else {
                    _selectedStores.remove(StoreTarget.appStore);
                  }
                  _updateFormValidity();
                });
              },
            ),
            const SizedBox(width: 12),
            _StoreToggle(
              label: 'Google Play',
              isSelected: _selectedStores.contains(StoreTarget.googlePlay),
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedStores.add(StoreTarget.googlePlay);
                  } else {
                    _selectedStores.remove(StoreTarget.googlePlay);
                  }
                  _updateFormValidity();
                });
              },
            ),
          ],
        ),
        if (_validationError != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              _validationError!,
              style: const TextStyle(
                color: Color(0xFFD63B3B),
                fontFamily: 'Manrope',
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildColorSection(SubmitraColors colors, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ticket color',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          children: [
            _ColorSwatch(
              label: 'Signal',
              color: SubmitraColors.dark().signal,
              isSelected: _selectedColor == SubmitraColors.dark().signal,
              onSelected: () {
                setState(() => _selectedColor = SubmitraColors.dark().signal);
                HapticFeedback.lightImpact();
              },
            ),
            _ColorSwatch(
              label: 'Cleared',
              color: SubmitraColors.dark().cleared,
              isSelected: _selectedColor == SubmitraColors.dark().cleared,
              onSelected: () {
                setState(() => _selectedColor = SubmitraColors.dark().cleared);
                HapticFeedback.lightImpact();
              },
            ),
            _ColorSwatch(
              label: 'Info',
              color: SubmitraColors.dark().info,
              isSelected: _selectedColor == SubmitraColors.dark().info,
              onSelected: () {
                setState(() => _selectedColor = SubmitraColors.dark().info);
                HapticFeedback.lightImpact();
              },
            ),
            _ColorSwatch(
              label: 'Rejected',
              color: SubmitraColors.dark().rejected,
              isSelected: _selectedColor == SubmitraColors.dark().rejected,
              onSelected: () {
                setState(() => _selectedColor = SubmitraColors.dark().rejected);
                HapticFeedback.lightImpact();
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAboutSection(SubmitraColors colors, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'About your app',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        _buildToggleRow(
          'Has user accounts',
          _appTraits['hasAccounts'] ?? false,
          (v) => setState(() => _appTraits['hasAccounts'] = v),
          colors,
          isDark,
        ),
        _buildToggleRow(
          'Uses third-party login',
          _appTraits['thirdPartyLogin'] ?? false,
          (v) => setState(() => _appTraits['thirdPartyLogin'] = v),
          colors,
          isDark,
        ),
        _buildToggleRow(
          'Sells in-app purchases',
          _appTraits['hasIAP'] ?? false,
          (v) => setState(() => _appTraits['hasIAP'] = v),
          colors,
          isDark,
        ),
        _buildToggleRow(
          'Has subscriptions',
          _appTraits['hasSubscriptions'] ?? false,
          (v) => setState(() => _appTraits['hasSubscriptions'] = v),
          colors,
          isDark,
        ),
        _buildToggleRow(
          'Shows ads',
          _appTraits['hasAds'] ?? false,
          (v) => setState(() => _appTraits['hasAds'] = v),
          colors,
          isDark,
        ),
        _buildToggleRow(
          'Users can post content',
          _appTraits['hasUGC'] ?? false,
          (v) => setState(() => _appTraits['hasUGC'] = v),
          colors,
          isDark,
        ),
        _buildToggleRow(
          'Made for kids',
          _appTraits['forKids'] ?? false,
          (v) => setState(() => _appTraits['forKids'] = v),
          colors,
          isDark,
        ),
        _buildToggleRow(
          'Tracks users across other apps',
          _appTraits['usesTracking'] ?? false,
          (v) => setState(() => _appTraits['usesTracking'] = v),
          colors,
          isDark,
        ),
      ],
    );
  }

  Widget _buildToggleRow(
      String title,
      bool value,
      ValueChanged<bool> onChanged,
      SubmitraColors colors,
      bool isDark,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 14,
                color: colors.textPrimary,
              ),
            ),
          ),
          _AppToggle(
            initialValue: value,
            onChanged: onChanged,
            activeColor: colors.signal,
            inactiveTrackColor: colors.hairline,
            inactiveThumbColor: colors.paperMuted,
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton(SubmitraColors colors, bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: ElevatedButton(
        onPressed: _formValid ? () => _onSave(context, colors, isDark) : null,
        child: const Text('Save project'),
      ),
    );
  }

  void _onSave(BuildContext context, SubmitraColors colors, bool isDark) {
    HapticFeedback.mediumImpact();
    if (context.mounted) {
      context.pop();
    }
  }

  void _onCancel() {
    HapticFeedback.lightImpact();
    Navigator.pop(context);
  }
}

class _StoreToggle extends StatelessWidget {
  final String label;
  final bool isSelected;
  final ValueChanged<bool> onSelected;

  const _StoreToggle({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return PillChip(
      label: label,
      selected: isSelected,
      onSelectedChanged: () => onSelected(!isSelected),
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onSelected;

  const _ColorSwatch({
    required this.label,
    required this.color,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: GestureDetector(
        onTap: onSelected,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.16) : Colors.transparent,
            border: Border.all(
              color: isSelected ? colors.signal : colors.hairline,
              width: 1,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isSelected ? colors.onSignal : colors.textPrimary,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _AppToggle extends StatefulWidget {
  final bool initialValue;
  final ValueChanged<bool> onChanged;
  final Color activeColor;
  final Color inactiveTrackColor;
  final Color inactiveThumbColor;

  const _AppToggle({
    required this.initialValue,
    required this.onChanged,
    required this.activeColor,
    required this.inactiveTrackColor,
    required this.inactiveThumbColor,
  });

  @override
  State<_AppToggle> createState() => _AppToggleState();
}

class _AppToggleState extends State<_AppToggle> {
  late bool _value;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return Switch(
      activeColor: widget.activeColor,
      activeTrackColor: widget.activeColor.withValues(alpha: 0.16),
      inactiveTrackColor: widget.inactiveTrackColor,
      inactiveThumbColor: widget.inactiveThumbColor,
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
