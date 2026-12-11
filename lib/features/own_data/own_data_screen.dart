import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/router.dart';
import '../../core/theme/submitra_theme.dart';
import '../../core/widgets/primary_button.dart';
import '../../data/models/data_practice.dart';
import '../../data/models/project.dart';
import '../../data/repositories/project_repository.dart';

/// Your Data - own-code collection wizard.
class YourDataScreen extends StatefulWidget {
  const YourDataScreen({super.key, this.project});

  final Project? project;

  @override
  State<YourDataScreen> createState() => _YourDataScreenState();
}

class _YourDataScreenState extends State<YourDataScreen> {
  int _currentStep = 0;
  final Set<String> _selectedCategories = {};
  final Set<String> _selectedDataTypes = {};
  bool _nothingCollects = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final dataTypes = widget.project?.ownData.map((data) => data.dataType);
    if (dataTypes != null) {
      _selectedCategories.addAll(dataTypes);
      _selectedDataTypes.addAll(dataTypes);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;

    return Scaffold(
      backgroundColor: colors.ink,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          'Your Data',
          style: TextStyle(color: colors.textPrimary),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: colors.textPrimary,
          ),
          onPressed: () {
            if (_currentStep > 0) {
              setState(() => _currentStep--);
            } else {
              safePop(context);
            }
          },
        ),
      ),
      body: SafeArea(child: _buildBody(colors)),
      bottomNavigationBar: SafeArea(child: _buildBottomBar()),
    );
  }

  Widget _buildBody(SubmitraColors colors) {
    switch (_currentStep) {
      case 0:
        return _Step1CategorySelection(
          selectedCategories: _selectedCategories,
          nothingCollects: _nothingCollects,
          onToggleCategory: (cat) {
            setState(() {
              _nothingCollects = false;
              if (_selectedCategories.contains(cat)) {
                _selectedCategories.remove(cat);
                _selectedDataTypes.remove(cat);
              } else {
                _selectedCategories.add(cat);
                _selectedDataTypes.add(cat);
              }
            });
          },
          onToggleNothing: (val) {
            setState(() {
              _nothingCollects = val;
              if (val) {
                _selectedCategories.clear();
                _selectedDataTypes.clear();
              }
            });
          },
          colors: colors,
        );
      case 1:
        return _Step2DataTypeSelection(
          selectedCategories: _selectedCategories,
          selectedDataTypes: _selectedDataTypes,
          onToggleType: (type) {
            setState(() {
              if (_selectedDataTypes.contains(type)) {
                _selectedDataTypes.remove(type);
              } else {
                _selectedDataTypes.add(type);
              }
            });
          },
          colors: colors,
        );
      case 2:
        return _Step3DataTypeDetails(
          selectedDataTypes: _selectedDataTypes,
          colors: colors,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildBottomBar() {
    final canProceed = !_isSaving && (_currentStep == 0
        ? (_selectedCategories.isNotEmpty || _nothingCollects)
        : (_currentStep == 1 ? _selectedDataTypes.isNotEmpty : true));

    return Padding(
      padding: const EdgeInsets.all(20),
      child: PrimaryButton(
        text: (_currentStep >= 2 || (_currentStep == 0 && _nothingCollects))
            ? 'Save'
            : 'Next',
        enabled: canProceed,
        onPressed: _onBottomAction,
      ),
    );
  }

  void _onBottomAction() {
    HapticFeedback.lightImpact();
    if (_currentStep == 0) {
      if (_nothingCollects) {
        _onSave();
        return;
      }
      if (_selectedCategories.isNotEmpty) {
        setState(() => _currentStep = 1);
      }
    } else if (_currentStep == 1) {
      if (_selectedDataTypes.isNotEmpty) {
        setState(() => _currentStep = 2);
      }
    } else {
      _onSave();
    }
  }

  Future<void> _onSave() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    HapticFeedback.mediumImpact();
    try {
      final id = widget.project?.id;
      if (id != null) {
        final selectedTypes = Set.of(_selectedDataTypes);
        await ProjectRepository.instance.update(id, (project) {
          final savedTypes = project.ownData.map((data) => data.dataType).toSet();
          return project.copyWith(ownData: [
            ...project.ownData.where((data) => selectedTypes.contains(data.dataType)),
            for (final type in selectedTypes.difference(savedTypes))
              DataPractice(
                dataType: type,
                purposes: const {},
                linkedToUser: false,
                usedForTracking: false,
                optional: false,
                source: 'own',
              ),
          ]);
        });
      }
      if (mounted) safePop(context);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save your data selection.')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}

class _Step1CategorySelection extends StatelessWidget {
  final Set<String> selectedCategories;
  final bool nothingCollects;
  final ValueChanged<String> onToggleCategory;
  final ValueChanged<bool> onToggleNothing;
  final SubmitraColors colors;

  const _Step1CategorySelection({
    required this.selectedCategories,
    required this.nothingCollects,
    required this.onToggleCategory,
    required this.onToggleNothing,
    required this.colors,
  });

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

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Step 1: Select data categories',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'What does your own code collect? Don\'t include SDKs — we already handled them.',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 13,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          FilterChip(
            label: Text(
              'My code collects nothing',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: nothingCollects ? colors.onSignal : colors.textPrimary,
              ),
            ),
            selected: nothingCollects,
            selectedColor: colors.signal,
            backgroundColor: Colors.transparent,
            checkmarkColor: colors.onSignal,
            side: BorderSide(
              color: nothingCollects ? colors.signal : colors.hairline,
            ),
            onSelected: onToggleNothing,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _categoryNames.map((category) {
              final isSelected = selectedCategories.contains(category);
              return FilterChip(
                label: Text(
                  _categoryDisplayName(category),
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? colors.onSignal : colors.textPrimary,
                  ),
                ),
                selected: isSelected,
                selectedColor: colors.signal,
                backgroundColor: Colors.transparent,
                checkmarkColor: colors.onSignal,
                side: BorderSide(
                  color: isSelected ? colors.signal : colors.hairline,
                ),
                onSelected: (_) {
                  HapticFeedback.lightImpact();
                  onToggleCategory(category);
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  static String _categoryDisplayName(String type) {
    const names = {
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

class _Step2DataTypeSelection extends StatelessWidget {
  final Set<String> selectedCategories;
  final Set<String> selectedDataTypes;
  final ValueChanged<String> onToggleType;
  final SubmitraColors colors;

  const _Step2DataTypeSelection({
    required this.selectedCategories,
    required this.selectedDataTypes,
    required this.onToggleType,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Step 2: Confirm data types',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Confirm the specific data types collected by your app:',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 13,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: selectedCategories.map((type) {
              final isSelected = selectedDataTypes.contains(type);
              return FilterChip(
                label: Text(
                  _Step1CategorySelection._categoryDisplayName(type),
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? colors.onSignal : colors.textPrimary,
                  ),
                ),
                selected: isSelected,
                selectedColor: colors.signal,
                backgroundColor: Colors.transparent,
                checkmarkColor: colors.onSignal,
                side: BorderSide(
                  color: isSelected ? colors.signal : colors.hairline,
                ),
                onSelected: (_) => onToggleType(type),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _Step3DataTypeDetails extends StatelessWidget {
  final Set<String> selectedDataTypes;
  final SubmitraColors colors;

  const _Step3DataTypeDetails({
    required this.selectedDataTypes,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Step 3: Review selected data',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        ...selectedDataTypes.map(
          (type) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.hairline),
            ),
            child: Text(
              _Step1CategorySelection._categoryDisplayName(type),
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
