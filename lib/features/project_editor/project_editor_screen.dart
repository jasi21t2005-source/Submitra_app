import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/router.dart';
import '../../core/theme/submitra_theme.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/widgets/primary_button.dart';
import '../../data/models/project.dart';
import '../../data/repositories/project_repository.dart';

/// Project Editor - create & edit modal full-screen sheet.
class ProjectEditorScreen extends StatefulWidget {
  final Project? project;

  const ProjectEditorScreen({super.key, this.project});

  @override
  State<ProjectEditorScreen> createState() => _ProjectEditorScreenState();
}

class _ProjectEditorScreenState extends State<ProjectEditorScreen> {
  late final TextEditingController _appNameController;
  late final TextEditingController _bundleIdController;
  late final ScrollController _scrollController;
  late final bool _isEditing;
  String _selectedColorTag = 'signal';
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
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.project;
    _isEditing = existing != null;
    _appNameController = TextEditingController(text: existing?.name ?? '');
    _bundleIdController = TextEditingController(text: existing?.bundleId ?? '');
    _scrollController = ScrollController();

    if (existing != null) {
      _selectedStores.addAll(existing.stores);
      _selectedColorTag = existing.colorTag;
      _appTraits['hasAccounts'] = existing.traits.hasAccounts;
      _appTraits['thirdPartyLogin'] = existing.traits.thirdPartyLogin;
      _appTraits['hasIAP'] = existing.traits.hasIAP;
      _appTraits['hasSubscriptions'] = existing.traits.hasSubscriptions;
      _appTraits['hasAds'] = existing.traits.hasAds;
      _appTraits['hasUGC'] = existing.traits.hasUGC;
      _appTraits['forKids'] = existing.traits.forKids;
      _appTraits['usesTracking'] = existing.traits.usesTracking;
    } else {
      _selectedStores.add(StoreTarget.appStore);
    }
    _updateFormValidity(notify: false);
  }

  @override
  void dispose() {
    _appNameController.dispose();
    _bundleIdController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _updateFormValidity({bool notify = true}) {
    final name = _appNameController.text.trim();
    final validName = name.isNotEmpty && name.length <= 30;
    final hasStore = _selectedStores.isNotEmpty;
    final nextValid = validName && hasStore;
    final nextError = !validName
        ? 'App name must be 1-30 characters'
        : (!hasStore ? 'Select at least one store' : null);

    if (notify) {
      setState(() {
        _formValid = nextValid;
        _validationError = nextError;
      });
    } else {
      _formValid = nextValid;
      _validationError = nextError;
    }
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

    return Scaffold(
      backgroundColor: colors.ink,
      appBar: _buildAppBar(colors),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _appNameController,
                style: TextStyle(color: colors.textPrimary),
                onChanged: (_) => _updateFormValidity(),
                decoration: const InputDecoration(
                  labelText: 'App name',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _bundleIdController,
                style: TextStyle(color: colors.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Bundle ID',
                  hintText: 'com.company.app',
                ),
                keyboardType: TextInputType.text,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9._-]')),
                ],
                onChanged: (_) => _updateFormValidity(),
                validator: _validateBundleId,
              ),
              const SizedBox(height: 16),
              _buildStoresSection(colors),
              const SizedBox(height: 16),
              _buildColorSection(colors),
              const SizedBox(height: 16),
              _buildAboutSection(colors),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              text: 'Save project',
              enabled: _formValid && !_isSaving,
              onPressed: _onSave,
            ),
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(SubmitraColors colors) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 20,
          color: colors.textPrimary,
        ),
        onPressed: _onCancel,
      ),
      title: Text(
        _isEditing ? 'Edit project' : 'New project',
        style: TextStyle(
          fontFamily: 'InstrumentSerif',
          fontSize: 24,
          height: 28 / 24,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.3,
          color: colors.textPrimary,
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.close, color: colors.textPrimary),
          onPressed: _onCancel,
        ),
      ],
    );
  }

  Widget _buildStoresSection(SubmitraColors colors) {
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
                if (selected) {
                  _selectedStores.add(StoreTarget.appStore);
                } else {
                  _selectedStores.remove(StoreTarget.appStore);
                }
                _updateFormValidity();
              },
            ),
            const SizedBox(width: 12),
            _StoreToggle(
              label: 'Google Play',
              isSelected: _selectedStores.contains(StoreTarget.googlePlay),
              onSelected: (selected) {
                if (selected) {
                  _selectedStores.add(StoreTarget.googlePlay);
                } else {
                  _selectedStores.remove(StoreTarget.googlePlay);
                }
                _updateFormValidity();
              },
            ),
          ],
        ),
        if (_validationError != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              _validationError!,
              style: TextStyle(
                color: colors.rejected,
                fontFamily: 'Manrope',
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildColorSection(SubmitraColors colors) {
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
          runSpacing: 8,
          children: [
            _ColorSwatch(
              label: 'Signal',
              color: SubmitraColors.dark().signal,
              isSelected: _selectedColorTag == 'signal',
              onSelected: () {
                setState(() => _selectedColorTag = 'signal');
                HapticFeedback.lightImpact();
              },
            ),
            _ColorSwatch(
              label: 'Cleared',
              color: SubmitraColors.dark().cleared,
              isSelected: _selectedColorTag == 'cleared',
              onSelected: () {
                setState(() => _selectedColorTag = 'cleared');
                HapticFeedback.lightImpact();
              },
            ),
            _ColorSwatch(
              label: 'Info',
              color: SubmitraColors.dark().info,
              isSelected: _selectedColorTag == 'info',
              onSelected: () {
                setState(() => _selectedColorTag = 'info');
                HapticFeedback.lightImpact();
              },
            ),
            _ColorSwatch(
              label: 'Rejected',
              color: SubmitraColors.dark().rejected,
              isSelected: _selectedColorTag == 'rejected',
              onSelected: () {
                setState(() => _selectedColorTag = 'rejected');
                HapticFeedback.lightImpact();
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAboutSection(SubmitraColors colors) {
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
        ),
        _buildToggleRow(
          'Uses third-party login',
          _appTraits['thirdPartyLogin'] ?? false,
          (v) => setState(() => _appTraits['thirdPartyLogin'] = v),
          colors,
        ),
        _buildToggleRow(
          'Sells in-app purchases',
          _appTraits['hasIAP'] ?? false,
          (v) => setState(() => _appTraits['hasIAP'] = v),
          colors,
        ),
        _buildToggleRow(
          'Has subscriptions',
          _appTraits['hasSubscriptions'] ?? false,
          (v) => setState(() => _appTraits['hasSubscriptions'] = v),
          colors,
        ),
        _buildToggleRow(
          'Shows ads',
          _appTraits['hasAds'] ?? false,
          (v) => setState(() => _appTraits['hasAds'] = v),
          colors,
        ),
        _buildToggleRow(
          'Users can post content',
          _appTraits['hasUGC'] ?? false,
          (v) => setState(() => _appTraits['hasUGC'] = v),
          colors,
        ),
        _buildToggleRow(
          'Made for kids',
          _appTraits['forKids'] ?? false,
          (v) => setState(() => _appTraits['forKids'] = v),
          colors,
        ),
        _buildToggleRow(
          'Tracks users across other apps',
          _appTraits['usesTracking'] ?? false,
          (v) => setState(() => _appTraits['usesTracking'] = v),
          colors,
        ),
      ],
    );
  }

  Widget _buildToggleRow(
    String title,
    bool value,
    ValueChanged<bool> onChanged,
    SubmitraColors colors,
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

  Future<void> _onSave() async {
    if (!_formValid || _isSaving) return;
    setState(() => _isSaving = true);
    HapticFeedback.mediumImpact();
    final now = DateTime.now();
    final existing = widget.project;
    final bundleText = _bundleIdController.text.trim();

    final saved = Project(
      id: existing?.id ?? Project.generateId(),
      name: _appNameController.text.trim(),
      bundleId: bundleText.isEmpty ? null : bundleText,
      stores: Set<StoreTarget>.from(_selectedStores),
      traits: AppTraits(
        hasAccounts: _appTraits['hasAccounts'] ?? false,
        thirdPartyLogin: _appTraits['thirdPartyLogin'] ?? false,
        hasIAP: _appTraits['hasIAP'] ?? false,
        hasSubscriptions: _appTraits['hasSubscriptions'] ?? false,
        hasAds: _appTraits['hasAds'] ?? false,
        hasUGC: _appTraits['hasUGC'] ?? false,
        forKids: _appTraits['forKids'] ?? false,
        usesTracking: _appTraits['usesTracking'] ?? false,
      ),
      sdkIds: existing?.sdkIds ?? {},
      ownData: existing?.ownData ?? [],
      permissions: existing?.permissions ?? [],
      checklist: existing?.checklist ?? {},
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
      colorTag: _selectedColorTag,
    );

    try {
      await ProjectRepository.instance.save(saved);
      if (mounted) safePop(context);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save the project. Try again.')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _onCancel() {
    HapticFeedback.lightImpact();
    safePop(context);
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
    return GestureDetector(
      onTap: onSelected,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.2) : Colors.transparent,
          border: Border.all(
            color: isSelected ? color : colors.hairline,
            width: isSelected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
                letterSpacing: 0.3,
              ),
            ),
          ],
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
      activeThumbColor: widget.activeColor,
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
