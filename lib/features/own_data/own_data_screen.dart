import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/strings.dart';
import '../../core/theme/submitra_theme.dart';
import '../../core/haptics.dart';

/// Your Data - own-code collection wizard.
class YourDataScreen extends StatefulWidget {
  const YourDataScreen({super.key});

  @override
  State<YourDataScreen> createState() => _YourDataScreenState;
}

class _YourDataScreenState extends State<YourDataScreen>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  int _currentStep = 0;
  final Set<String> _selectedCategories = {};
  final Set<String> _selectedDataTypes = {};
  final List<Map<String, dynamic>> _selectedDataTypeDetails = [];
  bool _showNothingCollects = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? colors.ink : colors.surface,
      appBar: _buildAppBar(context, colors, isDark),
      body: _buildBody(context, colors, isDark),
      bottomNavigationBar: _buildBottomBar(colors, isDark),
    );
  }

  AppBar _buildAppBar(BuildContext context, SubmitraColors colors, bool isDark) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: const Text('Your Data'),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () => context.pop(),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SubmitraColors colors, bool isDark) {
    // Three steps of the wizard
    switch (_currentStep) {
      case 0:
        return _Step1CategorySelection(
          onNext: _onStep1Next,
          colors: colors,
          isDark: isDark,
        );
      case 1:
        return _Step2DataTypeSelection(
          onNext: _onStep2Next,
          selectedCategories: _selectedCategories,
          colors: colors,
          isDark: isDark,
        );
      case 2:
        return _Step3DataTypeDetails(
          onSave: _onSave,
          selectedDataTypes: _selectedDataTypes,
          selectedDetails: _selectedDataTypeDetails,
          colors: colors,
          isDark: isDark,
        );
      default:
        return const Center(child: Text('Step error'));
    }
  }

  Widget _buildBottomBar(SubmitraColors colors, bool isDark) {
    if (_currentStep < 2) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: PrimaryButton(
          onPressed: _onStep1Next,
          child: const Text('Next'),
        ),
      );
    } else {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: ElevatedButton(
          onPressed: _onSave,
          child: const Text('Save'),
        ),
      );
    }
  }

  void _onStep1Next() {
    HapticFeedback.lightImpact();
    if (_selectedCategories.isNotEmpty || _showNothingCollects) {
      setState(() => _currentStep = 1);
    }
  }

  void _onStep2Next() {
    HapticFeedback.lightImpact();
    if (_selectedDataTypes.isNotEmpty) {
      setState(() => _currentStep = 2);
    }
  }

  void _onSave() {
    HapticFeedback.mediumImpact();
    // Save own data to project
    // Navigator.pop(context);
    if (context.mounted) {
      context.pop();
    }
  }
}

/// Step 1: Grid of Apple data categories (14 tiles, 2 columns).
class _Step1CategorySelection extends StatefulWidget {
  final VoidCallback onNext;
  final SubmitraColors colors;
  final bool isDark;

  const _Step1CategorySelection({
    required this.onNext,
    required this.colors,
    required this.isDark,
  });

  @override
  State<_Step1CategorySelection> createState() => _Step1CategorySelectionState();
}

class _Step1CategorySelectionState extends State<_Step1CategorySelection> {
  // 14 Apple data categories
  static const List<String> _categoryNames = [
      'email_address',
      'phone_number',
      'physical_address',
      'device_id',
      'product_interaction',
      'browsing_history',
      'search_history',
      'user_id',
      'credit_info',
      'payment_info',
      'health',
      'fitness',
      'sensitive_info',
      'contacts',
    ];

    // Track selection in the parent state
    // Final selection synchronized with parent _selectedCategories

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Step 1: Select data categories',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Color(0xE8EDF2),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'What does your own code collect? Don\'t include SDKs — we already handled them.',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 13,
              color: Color(0x9AA6B2),
            ),
          ),
          const SizedBox(height: 24),
          // Grid of 14 categories in 2 columns
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: List.generate(_categoryNames.length, (index) {
              final category = _categoryNames[index];
              final isSelected = _selectedCategories.contains(category);
              return _CategoryChip(
                label: _categoryDisplayName(category),
                isSelected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedCategories.add(category);
                    } else {
                      _selectedCategories.remove(category);
                    }
                    HapticFeedback.lightImpact();
                  });
                },
              );
            }),
          ),
          const Spacer(),
          // "My code collects nothing" option
          _NothingCollectsButton(
            onTap: () {
              setState(() {
                _showNothingCollects = true;
              });
              HapticFeedback.lightImpact();
            },
          ),
        ],
      ),
    );
  }

  String _categoryDisplayName(String type) {
    final names = {
      'email_address': 'Email Address',
      'phone_number': 'Phone Number',
      'physical_address': 'Physical Address',
      'device_id': 'Device ID',
      'product_interaction': 'Product Interaction',
      'browsing_history': 'Browsing History',
      'search_history': 'Search History',
      'user_id': 'User ID',
      'credit_info': 'Credit Info',
      'payment_info': 'Payment Info',
      'health': 'Health',
      'fitness': 'Fitness',
      'sensitive_info': 'Sensitive Info',
      'contacts': 'Contacts',
    };
    return names[type] ?? type;
  }
}

/// Category chip widget.
class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final ValueChanged<bool> onSelected;

  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isSelected ? colors.onSignal : colors.textPrimary,
        ),
      ),
      selected: isSelected,
      selectedColor: colors.signal.withOpacity(0.16),
      backgroundColor: Colors.transparent,
      checkmarkColor: colors.onSignal,
      side: BorderSide(color: colors.hairline),
      onSelected: (_) => onSelected(!isSelected),
    );
  }
}

/// "My code collects nothing" button.
class _NothingCollectsButton extends StatelessWidget {
  final VoidCallback onTap;

  const _NothingCollectsButton({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return TextButton(
      onPressed: onTap,
      child: Text(
        'My code collects nothing',
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: colors.signal,
          decoration: TextDecoration.none,
        ),
      ),
    );
  }
}

/// Step 2: Data types as chips for each selected category.
class _Step2DataTypeSelection extends StatefulWidget {
  final VoidCallback onNext;
  final Set<String> selectedCategories;
  final SubmitraColors colors;
  final bool isDark;

  const _Step2DataTypeSelection({
    required this.onNext,
    required this.selectedCategories,
    required this.colors,
    required this.isDark,
  });

  @override
  State<_Step2DataTypeSelection> createState() => _Step2DataTypeSelectionState();
}

class _Step2DataTypeSelectionState extends State<_Step2DataTypeSelection> {
  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    final isDark = widget.isDark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Step 2: Select data types',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Color(0xE8EDF2),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'For each selected category, choose the specific data types:',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 13,
              color: Color(0x9AA6B2),
            ),
          ),
          const SizedBox(height: 24),
          // For each selected category, show its data types
          // Simplified: show a few example data types
          _DataTypeChip(
            label: 'Email',
            isSelected: widget.selectedCategories.contains('email_address'),
            onSelected: (_) {},
          ),
          const SizedBox(height: 8),
          _DataTypeChip(
            label: 'Phone',
            isSelected: widget.selectedCategories.contains('phone_number'),
            onSelected: (_) {},
          ),
          const SizedBox(height: 8),
          _DataTypeChip(
            label: 'Location',
            isSelected: widget.selectedCategories.contains('device_id'),
            onSelected: (_) {},
          ),
          const Spacer(),
          // Progress bar: 3 segments
          _ProgressBar(currentStep: 2, totalSteps: 3),
        ],
      ),
    );
  }
}

/// Data type chip.
class _DataTypeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final ValueChanged<bool> onSelected;

  const _DataTypeChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isSelected ? colors.onSignal : colors.textPrimary,
        ),
      ),
      selected: isSelected,
      selectedColor: colors.signal.withOpacity(0.16),
      backgroundColor: Colors.transparent,
      checkmarkColor: colors.onSignal,
      side: BorderSide(color: colors.hairline),
      onSelected: (_) => onSelected(!isSelected),
    );
  }
}

/// Progress bar with 3 segments.
class _ProgressBar extends StatelessWidget {
  final int currentStep;
  final int totalSteps;

  const _ProgressBar({
    required this.currentStep,
    required this.totalSteps,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return Row(
      children: List.generate(totalSteps, (index) {
        final isActive = index == currentStep;
        return Expanded(
          child: Container(
            margin: const EdgeInsets.only(left: index > 0 ? 4 : 0),
            height: 4,
            decoration: BoxDecoration(
              color: isActive ? colors.signal : colors.hairline,
              borderRadius: BorderRadius.horizontal(
                left: Radius.zero,
                right: Radius.zero,
              ),
            ),
          ),
        );
      }),
    );
  }
}

/// Step 3: For each selected data type → purposes, linked?, tracking?, optional?.
class _Step3DataTypeDetails extends StatefulWidget {
  final VoidCallback onSave;
  final Set<String> selectedDataTypes;
  final List<Map<String, dynamic>> selectedDetails;
  final SubmitraColors colors;
  final bool isDark;

  const _Step3DataTypeDetails({
    required this.onSave,
    required this.selectedDataTypes,
    required this.selectedDetails,
    required this.colors,
    required this.isDark,
  });

  @override
  State<_Step3DataTypeDetails> createState() => _Step3DataTypeDetailsState;
}

class _Step3DataTypeDetailsState extends State<_Step3DataTypeDetails>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  int _currentDetailStep = 0;
  final Set<String> _linkedFlags = {};
  final Set<String> _trackingFlags = {};
  final Set<String> _optionalFlags = {};

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? colors.ink : colors.surface,
      appBar: _buildAppBar(context, colors, isDark),
      body: _buildBody(context, colors, isDark),
    );
  }

  AppBar _buildAppBar(BuildContext context, SubmitraColors colors, bool isDark) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: const Text('Configure data practices'),
    );
  }

  Widget _buildBody(BuildContext context, SubmitraColors colors, bool isDark) {
    return PageView(
      controller: _pageController,
      children: [
        _Step3aPurposes(colors: colors, isDark: isDark),
        _Step3bLinkedTracking(
          colors: colors,
          isDark: isDark,
        ),
        _Step3cOptional(
          colors: colors,
          isDark: isDark,
        ),
      ],
    );
  }
}

class _Step3aPurposes extends StatelessWidget {
  final SubmitraColors colors;
  final bool isDark;

  const _Step3aPurposes({
    required this.colors,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Step 3a: Purposes',
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 18,
          color: colors.textPrimary,
        ),
      ),
    );
  }
}

class _Step3bLinkedTracking extends StatelessWidget {
  final SubmitraColors colors;
  final bool isDark;

  const _Step3bLinkedTracking({
    required this.colors,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Step 3b: Linked & Tracking',
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 18,
          color: colors.textPrimary,
        ),
      ),
    );
  }
}

class _Step3cOptional extends StatelessWidget {
  final SubmitraColors colors;
  final bool isDark;

  const _Step3cOptional({
    required this.colors,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Step 3c: Optional',
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 18,
          color: colors.textPrimary,
        ),
      ),
    );
  }
}