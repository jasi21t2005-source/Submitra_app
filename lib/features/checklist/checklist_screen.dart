import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/strings.dart';
import '../../core/haptics.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/theme/submitra_theme.dart';
import '../../data/models/checklist_item.dart';

/// Checklist screen - store-specific checklist per store target.
class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState;
}

class _ChecklistScreenState extends State<ChecklistScreen>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  int _currentStore = 0; // 0 = App Store, 1 = Google Play
  late final TabController _tabController;
  bool _hasAppeared = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(vsync: this, length: 2);
    _pageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // tracker fields - moved to be proper class members
    bool _hasAppeared = false;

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
    // Determine which checklist to show based on store
    final isAppStore = _currentStore == 0;
    final checklistItems = isAppStore
        ? _iosChecklistItems
        : _androidChecklistItems;

    return Column(
      children [
        // Store switcher
        _StoreSwitcher(
          currentStore: _currentStore,
          onStoreChanged: (value) {
            setState(() => _currentStore = value);
          },
          colors: colors,
        ),
        const Divider(height: 1),

        // TabBar for iOS/Android specific checklists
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

        // Tabbed body
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _ChecklistSection(
                items: _iosChecklistItems,
                store: 'App Store',
                colors: colors,
              ),
              _ChecklistSection(
                items: _androidChecklistItems,
                store: 'Google Play',
                colors: colors,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // iOS checklist items (from spec)
  static final List<ChecklistItem> _iosChecklistItems = ChecklistItem.loadIosChecklist();

  // Android checklist items (from spec)
  static final List<ChecklistItem> _androidChecklistItems = ChecklistItem.loadAndroidChecklist();

  // For now, sample items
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
      title: 'Launch screen present (no placeholder/lorem text)',
      section: 'Build',
      why: 'A launch screen must be present and show the actual app branding.',
      guideline: '5.1.1',
    ),
    ChecklistItem(
      id: 'ios_3',
      title: 'No crashes on fresh install',
      section: 'Build',
      why: 'The app must launch without crashing on a fresh install from the App Store.',
      guideline: '5.1.1',
    ),
    ChecklistItem(
      id: 'ios_4',
      title: 'Tested on a real device or latest simulator',
      section: 'Build',
      why: 'Apps must be tested on real hardware or the latest simulator before submission.',
      guideline: '5.1.1',
    ),
    ChecklistItem(
      id: 'ios_5',
      title: 'ITSAppUsesNonExemptEncryption set if needed',
      section: 'Build',
      why: 'If the app uses encryption beyond Exempt, this key must be set in Info.plist.',
      guideline: '5.1.1',
    ),
    ChecklistItem(
      id: 'ios_6',
      title: 'Screenshots for required iPhone size',
      section: 'Metadata',
      why: 'Screenshot requirements vary by device size; all required sizes must be provided.',
      guideline: '5.2',
    ),
    ChecklistItem(
      id: 'ios_7',
      title: 'Screenshots show the real app UI',
      section: 'Metadata',
      why: 'Screenshots must depict the actual app experience, not mockups.',
      guideline: '5.2',
    ),
    ChecklistItem(
      id: 'ios_8',
      title: 'No mention of other platforms (Android, Google Play)',
      section: 'Metadata',
      why: 'App Store metadata must not reference other platforms.',
      guideline: '5.2',
    ),
    ChecklistItem(
      id: 'ios_9',
      title: 'Name ≤ 30 characters',
      section: 'Metadata',
      why: 'The app name field in App Store Connect must be 30 characters or fewer.',
      guideline: '5.2',
    ),
    ChecklistItem(
      id: 'ios_10',
      title: 'Subtitle ≤ 30 characters',
      section: 'Metadata',
      why: 'The subtitle field must be 30 characters or fewer.',
      guideline: '5.2',
    ),
    ChecklistItem(
      id: 'ios_11',
      title: 'Keywords ≤ 100 characters',
      section: 'Metadata',
      why: 'The keywords field must be 100 characters or fewer.',
      guideline: '5.2',
    ),
    ChecklistItem(
      id: 'ios_12',
      title: 'Support URL works',
      section: 'Metadata',
      why: 'The support URL must be valid and reachable.',
      guideline: '5.2',
    ),
    ChecklistItem(
      id: 'ios_13',
      title: 'Privacy policy URL works',
      section: 'Metadata',
      why: 'The privacy policy URL must be valid and reachable.',
      guideline: '5.2',
    ),
    ChecklistItem(
      id: 'ios_14',
      title: 'App Privacy answers completed',
      section: 'Privacy',
      why: 'All privacy nutrition label questions must be answered in App Store Connect.',
      guideline: '5.6',
    ),
    ChecklistItem(
      id: 'ios_15',
      title: 'PrivacyInfo.xcprivacy included',
      section: 'Privacy',
      why: 'The PrivacyInfo.xcprivacy file must be included in the app bundle.',
      guideline: '5.6',
    ),
    ChecklistItem(
      id: 'ios_16',
      title: 'Every permission has a specific purpose string',
      section: 'Privacy',
      why: 'Each usage description must be specific, not generic.',
      guideline: '5.6',
    ),
    ChecklistItem(
      id: 'ios_17',
      title: 'Privacy policy also reachable inside the app',
      section: 'Privacy',
      why: 'Users must be able to access the privacy policy from within the app.',
      guideline: '5.6',
    ),
    ChecklistItem(
      id: 'ios_18',
      title: 'ATT prompt shown before tracking (if usesTracking)',
      section: 'Privacy',
      appliesIf: 'usesTracking',
      why: 'The App Tracking Transparency prompt must be shown before any tracking begins.',
      guideline: '5.6',
    ),
    ChecklistItem(
      id: 'ios_19',
      title: 'In-app account deletion (if hasAccounts)',
      section: 'Accounts',
      appliesIf: 'hasAccounts',
      why: 'An account deletion mechanism must be provided if the app has accounts.',
      guideline: '5.1.1(v)',
    ),
    ChecklistItem(
      id: 'ios_20',
      title: 'Demo account in Review Notes (if hasAccounts)',
      section: 'Accounts',
      appliesIf: 'hasAccounts',
      why: 'Provide a demo account credentials in the Review Notes field.',
      guideline: '5.1.1(v)',
    ),
    ChecklistItem(
      id: 'ios_21',
      title: 'Equivalent privacy-focused login when thirdPartyLogin',
      section: 'Accounts',
      appliesIf: 'thirdPartyLogin',
      why: 'When third-party login exists, an equivalent privacy-focused option must be offered.',
      guideline: '4.8',
    ),
    ChecklistItem(
      id: 'ios_22',
      title: 'Digital goods use In-App Purchase (if hasIAP)',
      section: 'Payments',
      appliesIf: 'hasIAP',
      why: 'In-app purchases must be used for digital goods, not external links.',
      guideline: '3.1.1',
    ),
    ChecklistItem(
      id: 'ios_23',
      title: 'Restore Purchases button (if hasIAP)',
      section: 'Payments',
      appliesIf: 'hasIAP',
      why: 'A Restore Purchases button must be available on the paywall.',
      guideline: '3.1.1',
    ),
    ChecklistItem(
      id: 'ios_24',
      title: 'Subscription terms, price, and links to Terms/Privacy on paywall (if hasSubscriptions)',
      section: 'Payments',
      appliesIf: 'hasSubscriptions',
      why: 'Subscription terms, price, and links must be present on the paywall.',
      guideline: '3.1.1',
    ),
    ChecklistItem(
      id: 'ios_25',
      title: 'UGC has report + block + filtering (if hasUGC)',
      section: 'Content',
      appliesIf: 'hasUGC',
      why: 'User-generated content must have report, block, and filtering capabilities.',
      guideline: '1.2',
    ),
    ChecklistItem(
      id: 'ios_26',
      title: 'Kids category rules (if forKids)',
      section: 'Content',
      appliesIf: 'forKids',
      why: 'Apps categorized for kids must follow additional COPPA rules.',
      guideline: '1.3',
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
    ChecklistItem(
      id: 'android_3',
      title: 'Target API level requirement',
      section: 'Build',
      why: 'The min SDK version must meet the latest requirements.',
    ),
    ChecklistItem(
      id: 'android_4',
      title: 'Permissions declaration for sensitive permissions',
      section: 'Privacy',
      why: 'All sensitive permissions must be declared with proper rationale.',
    ),
    ChecklistItem(
      id: 'android_5',
      title: 'Account deletion URL (if hasAccounts)',
      section: 'Accounts',
      appliesIf: 'hasAccounts',
      why: 'A URL for account deletion must be provided.',
    ),
    ChecklistItem(
      id: 'android_6',
      title: 'Content rating questionnaire',
      section: 'Content',
      why: 'The content rating questionnaire must be completed in Play Console.',
    ),
    ChecklistItem(
      id: 'android_7',
      title: 'Ads declaration (if hasAds)',
      section: 'Business',
      appliesIf: 'hasAds',
      why: 'Ads declaration must be completed if the app shows ads.',
    ),
    ChecklistItem(
      id: 'android_8',
      title: 'Closed testing requirement for new personal developer accounts',
      section: 'Testing',
      why: 'New personal developer accounts must use closed testing tracks.',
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
        children [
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
  final ValueChanged<int> onSelected;
  final SubmitraColors colors;

  const _StoreChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final colors = this.colors;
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
      selectedColor: colors.signal.withOpacity(0.16),
      backgroundColor: Colors.transparent,
      checkmarkColor: colors.onSignal,
      side: BorderSide(color: isSelected ? colors.signal : colors.hairline),
      onSelected: (_) => onSelected(isSelected ? 1 : 0),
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
  State<_ChecklistSection> createState() => _ChecklistSectionState;
}

class _ChecklistSectionState extends State<_ChecklistSection>
    with SingleTickerProviderStateMixin {
  // Track which items are done
  final Set<String> _doneItems = {};

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final applicableCount = _calculateApplicableCount();
    final doneCount = _calculateDoneCount();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children [
          // Progress header
          Row(
            children [
              Text(
                '${doneCount} / $applicableCount CLEARED',
                style: TextStyle(
                  fontFamily: 'JetBrainsMono',
                  fontSize: 14,
                  color: colors.textTertiary,
                ),
              ),
              const Spacer(),
              // Progress bar
              LinearProgressIndicator(
                value: applicableCount > 0 ? doneCount / applicableCount : 1.0,
                backgroundColor: colors.surfaceRaised,
                valueColor:
                    AlwaysStoppedAnimation<Color>(colors.cleared),
                minHeight: 4,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Section headers and items
          ..._buildSections(context, colors),
        ],
      ),
    );
  }

  int _calculateApplicableCount() {
    var count = 0;
    for (final item in widget.items) {
      // Check if appliesIf matches project traits
      // For now, count all items
      count++;
    }
    return count;
  }

  int _calculateDoneCount() {
    var count = 0;
    for (final item in widget.items) {
      if (_doneItems.contains(item.id)) {
        count++;
      }
    }
    return count;
  }

  List<Widget> _buildSections(BuildContext context, SubmitraColors colors) {
    // Group items by section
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
      // Section header
      widgets.add(_SectionHeader(title: sectionTitle));
      // Items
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
      // Divider between sections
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

/// Individual checklist item.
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
    final colors = this.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children [
          // Custom checkbox
          Container(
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
          const SizedBox(width: 12),
          // Text
          Expanded(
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
          // Guideline code pill (if present)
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