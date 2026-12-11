import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/router.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/theme/submitra_theme.dart';
import '../../data/models/project.dart';
import '../../data/repositories/project_repository.dart';

/// SDK Picker - search and select SDKs for the project.
class SdkPickerScreen extends StatefulWidget {
  const SdkPickerScreen({super.key, this.project});

  final Project? project;

  @override
  State<SdkPickerScreen> createState() => _SdkPickerScreenState();
}

class _SdkPickerScreenState extends State<SdkPickerScreen>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _searchController;
  String _filter = '';
  String _selectedCategory = 'All';
  final Set<String> _selectedSdkIds = {};
  late final FocusNode _focusNode;
  bool _isLoading = true;
  bool _isSaving = false;

  final List<Map<String, dynamic>> _allSdkEntries = [
    {'id': 'firebase_analytics', 'name': 'Firebase Analytics', 'vendor': 'Google', 'category': 'analytics'},
    {'id': 'firebase_crashlytics', 'name': 'Firebase Crashlytics', 'vendor': 'Google', 'category': 'crash'},
    {'id': 'firebase_auth', 'name': 'Firebase Auth', 'vendor': 'Google', 'category': 'auth'},
    {'id': 'cloud_firestore', 'name': 'Cloud Firestore', 'vendor': 'Google', 'category': 'database'},
    {'id': 'firebase_messaging', 'name': 'Firebase Cloud Messaging', 'vendor': 'Google', 'category': 'messaging'},
    {'id': 'google_admob', 'name': 'Google AdMob', 'vendor': 'Google', 'category': 'ads'},
    {'id': 'google_sign_in', 'name': 'Google Sign-In', 'vendor': 'Google', 'category': 'auth'},
    {'id': 'facebook_login', 'name': 'Facebook Login', 'vendor': 'Meta', 'category': 'ads'},
    {'id': 'meta_audience_network', 'name': 'Meta Audience Network', 'vendor': 'Meta', 'category': 'ads'},
    {'id': 'revenuecat', 'name': 'RevenueCat', 'vendor': 'RevenueCat', 'category': 'payments'},
    {'id': 'onesignal', 'name': 'OneSignal', 'vendor': 'OneSignal', 'category': 'messaging'},
    {'id': 'supabase', 'name': 'Supabase', 'vendor': 'Supabase', 'category': 'database'},
    {'id': 'sentry', 'name': 'Sentry', 'vendor': 'Sentry', 'category': 'crash'},
    {'id': 'mixpanel', 'name': 'Mixpanel', 'vendor': 'Mixpanel', 'category': 'analytics'},
    {'id': 'amplitude', 'name': 'Amplitude', 'vendor': 'Amplitude', 'category': 'analytics'},
    {'id': 'stripe', 'name': 'Stripe', 'vendor': 'Stripe', 'category': 'payments'},
    {'id': 'google_maps', 'name': 'Google Maps', 'vendor': 'Google', 'category': 'maps'},
  ];

  final List<String> _categories = [
    'All',
    'Analytics',
    'Crash',
    'Auth',
    'Database',
    'Messaging',
    'Ads',
    'Payments',
    'Maps',
  ];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _focusNode = FocusNode();
    _selectedSdkIds.addAll(widget.project?.sdkIds ?? const {});
    _loadCatalog();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadCatalog() async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  List<Map<String, dynamic>> get filteredSdkEntries {
    return _allSdkEntries.where((sdk) {
      final matchesCategory =
          _selectedCategory == 'All' || sdk['category'] == _selectedCategory.toLowerCase();
      final matchesSearch = sdk['name']
          .toLowerCase()
          .contains(_filter.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: colors.ink,
      appBar: _buildAppBar(context, colors, isDark),
      body: _isLoading
          ? _buildLoadingState(context)
          : _buildBody(context, colors, isDark, filteredSdkEntries),
      bottomNavigationBar: _buildBottomBar(context, colors, isDark),
    );
  }

  AppBar _buildAppBar(BuildContext context, SubmitraColors colors, bool isDark) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: const Text('SDK Picker'),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () => safePop(context),
      ),
      actions: [
        TextButton(
          onPressed: _onDonePressed,
          child: Text(
            'Done • ${_selectedSdkIds.length} selected',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: colors.signal,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  Widget _buildBody(
      BuildContext context,
      SubmitraColors colors,
      bool isDark,
      List<Map<String, dynamic>> filteredEntries,
      ) {
    final categoryChipRows = <Widget>[];
    for (var i = 0; i < _categories.length; i++) {
      final isSelected = _selectedCategory == _categories[i];
      categoryChipRows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: FilterChip(
            label: Text(
              _categories[i],
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isSelected ? colors.onSignal : colors.textPrimary,
              ),
            ),
            selected: isSelected,
            onSelected: (bool selected) {
              setState(() {
                _selectedCategory = selected ? _categories[i] : 'All';
                _searchController.clear();
                _filter = '';
              });
            },
            selectedColor: colors.signal,
            backgroundColor: Colors.transparent,
            checkmarkColor: colors.onSignal,
            side: BorderSide(color: isSelected ? colors.signal : colors.hairline),
          ),
        ),
      );
    }

    final sdkByCategory = <String, List<Map<String, dynamic>>>{};
    for (final sdk in filteredEntries) {
      final cat = sdk['category'] ?? 'other';
      if (sdkByCategory[cat] == null) {
        sdkByCategory[cat] = [];
      }
      sdkByCategory[cat]!.add(sdk);
    }

    final widgets = <Widget>[];
    for (final category in _categories) {
      if (category == 'All') continue;
      final catKey = category.toLowerCase();
      final sdkList = sdkByCategory[catKey] ?? [];
      if (sdkList.isEmpty) continue;

      widgets.add(
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 4),
          child: Text(
            category,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
              color: colors.textTertiary,
            ),
          ),
        ),
      );

      for (final sdk in sdkList) {
        final isSelected = _selectedSdkIds.contains(sdk['id']);
        widgets.add(
          _SdkRowItem(
            sdk: sdk,
            isSelected: isSelected,
            onToggle: (selected) {
              setState(() {
                if (selected) {
                  _selectedSdkIds.add(sdk['id']);
                } else {
                  _selectedSdkIds.remove(sdk['id']);
                }
                HapticFeedback.selectionClick();
              });
            },
            colors: colors,
          ),
        );
      }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SearchField(
            controller: _searchController,
            focusNode: _focusNode,
            onChanged: (value) {
              setState(() => _filter = value);
            },
            hint: 'Search 17 SDKs',
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: categoryChipRows,
          ),
          const SizedBox(height: 24),
          ...widgets,
          const SizedBox(height: 24),
          _NotListedRow(
            onTap: () {
              HapticFeedback.lightImpact();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(
      BuildContext context, SubmitraColors colors, bool isDark,
      ) {
    return Container(
      margin: const EdgeInsets.only(top: 20, left: 20, right: 20, bottom: 20),
      child: PrimaryButton(
        onPressed: _onDonePressed,
        text: 'Done · ${_selectedSdkIds.length} selected',
      ),
    );
  }

  Future<void> _onDonePressed() async {
    if (_isSaving) return;
    _isSaving = true;
    HapticFeedback.mediumImpact();
    try {
      final id = widget.project?.id;
      if (id != null) {
        await ProjectRepository.instance.update(
          id,
          (project) => project.copyWith(sdkIds: Set.of(_selectedSdkIds)),
        );
      }
      if (mounted) safePop(context);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save the SDK selection.')),
      );
    } finally {
      _isSaving = false;
    }
  }
}

class _SdkRowItem extends StatelessWidget {
  final Map<String, dynamic> sdk;
  final bool isSelected;
  final ValueChanged<bool> onToggle;
  final SubmitraColors colors;

  const _SdkRowItem({
    required this.sdk,
    required this.isSelected,
    required this.onToggle,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(onTap: () => onToggle(!isSelected), child: _buildRow());
  }

  Widget _buildRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: colors.surfaceRaised,
              border: Border.all(color: colors.hairline),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(
              child: Text(
                _vendorInitials(sdk['vendor']),
                style: TextStyle(
                  fontFamily: 'JetBrainsMono',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colors.signal,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sdk['name'],
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  sdk['vendor'],
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 10,
                    color: colors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: isSelected
                  ? colors.signal.withValues(alpha: 0.16)
                  : Colors.transparent,
              border: Border.all(
                color: isSelected ? colors.signal : colors.hairline,
              ),
              borderRadius: BorderRadius.circular(6),
            ),
            child: isSelected
                ? Icon(
                    Icons.check_rounded,
                    color: colors.onSignal,
                    size: 14,
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  String _vendorInitials(String vendor) {
    if (vendor.isEmpty) return '?';
    final initials = vendor
        .split(' ')
        .map((s) => s.isNotEmpty ? s[0].toUpperCase() : '')
        .take(2)
        .join();
    return initials.length >= 2 ? initials : vendor.substring(0, min(2, vendor.length));
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final String hint;

  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 13,
          color: colors.textTertiary,
        ),
        filled: true,
        fillColor: colors.surface,
        border: OutlineInputBorder(
          borderSide: BorderSide(color: colors.hairline),
          borderRadius: BorderRadius.circular(10),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: colors.hairline),
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: colors.signal, width: 1.5),
          borderRadius: BorderRadius.circular(10),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      style: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 13,
        color: colors.textPrimary,
      ),
    );
  }
}

class _NotListedRow extends StatelessWidget {
  final VoidCallback onTap;

  const _NotListedRow({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return Row(
      children: [
        Text(
          'Not listed?',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 13,
            color: colors.textSecondary,
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: onTap,
          child: Text(
            'Declare it under "Your data"',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 13,
              color: colors.signal,
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}
