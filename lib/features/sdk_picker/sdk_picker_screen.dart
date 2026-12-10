import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/haptics.dart';
import '../../core/theme/submitra_theme.dart';

/// SDK Picker - search and select SDKs for the project.
class SdkPickerScreen extends StatefulWidget {
  const SdkPickerScreen({super.key});

  @override
  State<SdkPickerScreen> createState() => _SdkPickerScreenState;
}

class _SdkPickerScreenState extends State<SdkPickerScreen>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _searchController;
  String _filter = '';
  String _selectedCategory = 'All';
  final Set<String> _selectedSdkIds = {};
  late final FocusNode _focusNode;
  bool _isLoading = true;

  // SDK catalog data (normally from sdks.json via CatalogLoader)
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

  // Category filter options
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
    _loadCatalog();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadCatalog() async {
    // In a real app, load from CatalogLoader
    // For now, simulated delay
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() => _isLoading = false);
  }

  // Filter SDKs by category and search
  List<Map<String, dynamic>> get filteredSdkEntries {
    return _allSdkEntries.where(( sdk) {
      final matchesCategory =
          _selectedCategory == 'All' || sdk['category'] == _selectedCategory;
      final matchesSearch = sdk['name']
          .toLowerCase()
          .contains(_filter.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final submitraColors = SubmitraTheme.of(context).colors;
    final colors = submitraColors;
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
        onPressed: () => context.pop(),
      ),
      actions: [
        // Done button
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
    // Category filter chips
    final categoryChipRows = <Widget>[];
    for (var i = 0; i < _categories.length; i++) {
      final isSelected = _selectedCategory == _categories[i];
      categoryChipRows.add Padding(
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
              // Reset search when category changes
              _searchController.clear();
              _filter = '';
            });
          },
          selectedColor: colors.signal.withOpacity(0.16),
          backgroundColor: Colors.transparent,
          checkmarkColor: colors.onSignal,
          side: BorderSide(color: isSelected ? colors.signal : colors.hairline),
        ),
      );
    }

    // SDK list grouped by category
    final sdkByCategory = <String, List<Map<String, dynamic>>>{};
    for (final sdk in filteredEntries) {
      if (sdkByCategory[sdk['category']] == null) {
        sdkByCategory[sdk['category']] = [];
      }
      sdkByCategory[sdk['category']]!.add(sdk);
    }

    final widgets = <Widget>[];
    for (final category in _categories) {
      final sdkList = sdkByCategory[category] ?? [];

      // Category header
      widgets.add Padding(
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
      );

      // SDK rows
      for (final sdk in sdkList) {
        final isSelected = _selectedSdkIds.contains(sdk['id']);
        widgets.add _SdkRow(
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
        );
      }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search field
          _SearchField(
            controller: _searchController,
            focusNode: _focusNode,
            onChanged: (value) {
              setState(() => _filter = value);
            },
            hint: 'Search 17 SDKs',
          ),
          const SizedBox(height: 16),
          // Category chips
          Wrap(
            spacing: 8,
            children: categoryChipRows,
          ),
          const SizedBox(height: 24),
          // SDK list (will be built above)
          ...widgets,
          const Spacer(),
          // "Not listed?" row
          _NotListedRow(
            onTap: () {
              // Explain to declare under "Your data"
              HapticFeedback.lightImpact();
              // Show a snackbar or dialog
            },
          ),
        ],
      ),
    );
  }

  Widget _SdkRow({
    required Map<String, dynamic> sdk,
    required bool isSelected,
    required ValueChanged<bool> onToggle,
    required SubmitraColors colors,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          // Vendor initials in a rounded square
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: colors.surfaceRaised,
              border: BorderSide(color: colors.hairline),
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
          // SDK info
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
          // Custom checkbox (rounded square 22px)
          GestureDetector(
            onTap: () => onToggle(!isSelected),
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: isSelected ? colors.signal.withOpacity(0.16) : Colors.transparent,
                border: BorderSide(color: isSelected ? colors.signal : colors.hairline),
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

  Widget _buildBottomBar(
      BuildContext context, SubmitraColors colors, bool isDark,
      ) {
    return Container(
      margin: const EdgeInsets.only(top: 20, left: 20, right: 20),
      child: PrimaryButton(
        onPressed: _onDonePressed,
        text: 'Done · 5 selected',
      ),
    );
  }

  void _onDonePressed() {
    HapticFeedback.mediumImpact();
    // Mark SDK step as reviewed
    // Store in settings
    if (context.mounted) {
      context.pop();
    }
  }
}

/// Search field at top (sticky).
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
    final submitraColors = SubmitraTheme.of(context).colors;
    final colors = submitraColors;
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

/// "Not listed?" row at the end.
class _NotListedRow extends StatelessWidget {
  final VoidCallback onTap;

  const _NotListedRow({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final submitraColors = SubmitraTheme.of(context).colors;
    final colors = submitraColors;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Row(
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
      ),
    );
  }
}