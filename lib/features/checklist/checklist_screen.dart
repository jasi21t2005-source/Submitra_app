import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/router.dart';
import '../../core/widgets/perforation_divider.dart';
import '../../core/theme/submitra_theme.dart';
import '../../data/models/checklist_item.dart';
import '../../data/models/project.dart';
import '../../data/repositories/project_repository.dart';

/// Checklist screen - store-specific checklist per store target.
class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key, this.project});

  final Project? project;

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late Map<String, bool> _checklist;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final stores = widget.project?.stores;
    _tabController = TabController(
      vsync: this,
      length: 2,
      initialIndex: stores?.length == 1 && stores?.first == StoreTarget.googlePlay
          ? 1
          : 0,
    );
    _checklist = Map.of(widget.project?.checklist ?? const {});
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
        onPressed: () => safePop(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SubmitraColors colors, bool isDark) {
    return Column(
      children: [
        ListenableBuilder(
          listenable: _tabController,
          builder: (context, child) => _buildStoreSwitcher(
            currentStore: _tabController.index,
            onStoreChanged: _tabController.animateTo,
            colors: colors,
          ),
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
                checklist: _checklist,
                onToggle: _setDone,
                colors: colors,
              ),
              _ChecklistSection(
                items: _sampleAndroidItems,
                checklist: _checklist,
                onToggle: _setDone,
                colors: colors,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _setDone(String itemId, bool done) async {
    if (_isSaving) return;
    _isSaving = true;
    final updated = {..._checklist, itemId: done};
    HapticFeedback.selectionClick();
    try {
      final id = widget.project?.id;
      if (id != null) {
        await ProjectRepository.instance.update(
          id,
          (project) => project.copyWith(
            checklist: {...project.checklist, itemId: done},
          ),
        );
      }
      if (mounted) setState(() => _checklist = updated);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save the checklist change.')),
      );
    } finally {
      _isSaving = false;
    }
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

  Widget _buildStoreSwitcher({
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
class _ChecklistSection extends StatelessWidget {
  final List<ChecklistItem> items;
  final Map<String, bool> checklist;
  final void Function(String, bool) onToggle;
  final SubmitraColors colors;

  const _ChecklistSection({
    required this.items,
    required this.checklist,
    required this.onToggle,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final applicableCount = items.length;
    final doneCount = items.where((item) => checklist[item.id] == true).length;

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
    for (final item in items) {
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
          isDone: checklist[item.id] == true,
          onToggle: (done) => onToggle(item.id, done),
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
