import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/widgets/perforation_divider.dart';
import '../../core/theme/submitra_theme.dart';
import '../../data/models/checklist_item.dart';

/// Checklist screen - store-specific checklist per store target.
class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen>
    with SingleTickerProviderStateMixin {
  int _currentStore = 0; // 0 = App Store, 1 = Google Play
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(vsync: this, length: 2);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
      title: const Text('Checklist'),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () => context.pop(),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SubmitraColors colors, bool isDark) {
    return Column(
      children: [
        _StoreSwitcher(
          currentStore: _currentStore,
          onStoreChanged: (value) {
            setState(() => _currentStore = value);
          },
          colors: colors,
        ),
        const Divider(height: 1),
        TabBar(
          controller: _tabController,
          indicator: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(10),
          ),
          labelColor: colors.signal,
          unselectedLabelColor: colors.textSecondary,
          tabs: const [
            Tab(text: 'App Store'),
            Tab(text: 'Google Play'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _ChecklistSection(
                items: _sampleIosItems,
                store: 'App Store',
                colors: colors,
              ),
              _ChecklistSection(
                items: _sampleAndroidItems,
                store: 'Google Play',
                colors: colors,
              ),
            ],
          ),
        ),
      ],
    );
  }

  static final List<ChecklistItem> _sampleIosItems = [
    ChecklistItem(
      id: 'ios_1',
      title: 'App icon 1024×1024 with no transparency/alpha',
      section: 'Build',
      why: 'The App Store requires app icons to be provided without transparency or alpha channels.',
      guideline: '5.1.1',
    ),
    ChecklistItem(
      id: 'ios_2',
      title: 'Launch screen present',
      section: 'Build',
      why: 'A launch screen must be present and show the actual app branding.',
      guideline: '5.1.1',
    ),
  ];

  static final List<ChecklistItem> _sampleAndroidItems = [
    ChecklistItem(
      id: 'android_1',
      title: 'Data safety completed',
      section: 'Data safety',
      why: 'The Data safety section in Play Console must be completed.',
    ),
    ChecklistItem(
      id: 'android_2',
      title: 'Privacy policy URL',
      section: 'Metadata',
      why: 'A valid privacy policy URL must be provided in Play Console.',
    ),
  ];

  Widget _StoreSwitcher({
    required int currentStore,
    required ValueChanged<int> onStoreChanged,
    required SubmitraColors colors,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _StoreChip(
            label: 'App Store',
            isSelected: currentStore == 0,
            onSelected: () => onStoreChanged(0),
            colors: colors,
          ),
          const SizedBox(width: 12),
          _StoreChip(
            label: 'Google Play',
            isSelected: currentStore == 1,
            onSelected: () => onStoreChanged(1),
            colors: colors,
          ),
        ],
      ),
    );
  }
}

class _StoreChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onSelected;
  final SubmitraColors colors;

  const _StoreChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(
        label,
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
      side: BorderSide(color: isSelected ? colors.signal : colors.hairline),
      onSelected: (_) => onSelected(),
    );
  }
}

/// Checklist section with items.
class _ChecklistSection extends StatefulWidget {
  final List<ChecklistItem> items;
  final String store;
  final SubmitraColors colors;

  const _ChecklistSection({
    required this.items,
    required this.store,
    required this.colors,
  });

  @override
  State<_ChecklistSection> createState() => _ChecklistSectionState();
}

class _ChecklistSectionState extends State<_ChecklistSection> {
  final Set<String> _doneItems = {};

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    final applicableCount = widget.items.length;
    final doneCount = _doneItems.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '$doneCount / $applicableCount CLEARED',
                style: TextStyle(
                  fontFamily: 'JetBrainsMono',
                  fontSize: 14,
                  color: colors.textTertiary,
                ),
              ),
              const Spacer(),
              SizedBox(
                width: 100,
                child: LinearProgressIndicator(
                  value: applicableCount > 0 ? doneCount / applicableCount : 1.0,
                  backgroundColor: colors.surfaceRaised,
                  valueColor: AlwaysStoppedAnimation<Color>(colors.cleared),
                  minHeight: 4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ..._buildSections(context, colors),
        ],
      ),
    );
  }

  List<Widget> _buildSections(BuildContext context, SubmitraColors colors) {
    final sections = <String, List<ChecklistItem>>{};
    for (final item in widget.items) {
      final section = item.section ?? 'General';
      if (sections[section] == null) {
        sections[section] = [];
      }
      sections[section]!.add(item);
    }

    final widgets = <Widget>[];
    sections.forEach((sectionTitle, sectionItems) {
      widgets.add(_SectionHeader(title: sectionTitle));
      for (final item in sectionItems) {
        widgets.add(_ChecklistItem(
          item: item,
          isDone: _doneItems.contains(item.id),
          onToggle: (done) {
            setState(() {
              if (done) {
                _doneItems.add(item.id);
              } else {
                _doneItems.remove(item.id);
              }
              HapticFeedback.selectionClick();
            });
          },
          colors: colors,
        ));
      }
      widgets.add(const PerforationDivider());
    });

    return widgets;
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
          color: colors.textTertiary,
        ),
      ),
    );
  }
}

class _ChecklistItem extends StatelessWidget {
  final ChecklistItem item;
  final bool isDone;
  final ValueChanged<bool> onToggle;
  final SubmitraColors colors;

  const _ChecklistItem({
    required this.item,
    required this.isDone,
    required this.onToggle,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => onToggle(!isDone),
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border.all(color: isDone ? colors.signal : colors.hairline),
                borderRadius: BorderRadius.circular(4),
              ),
              child: isDone
                  ? Icon(
                      Icons.check_rounded,
                      color: colors.signal,
                      size: 14,
                    )
                  : const SizedBox.shrink(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () => onToggle(!isDone),
              child: Text(
                item.title,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 13,
                  color: colors.textPrimary,
                  decoration: isDone ? TextDecoration.lineThrough : TextDecoration.none,
                ),
              ),
            ),
          ),
          if (item.guideline != null) ...[
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border.all(color: colors.hairline),
                borderRadius: BorderRadius.circular(3),
              ),
              child: Text(
                item.guideline!,
                style: TextStyle(
                  fontFamily: 'JetBrainsMono',
                  fontSize: 10,
                  color: colors.signal,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
