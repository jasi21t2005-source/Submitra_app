import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/widgets/readiness_gauge.dart';
import '../../core/theme/submitra_theme.dart';
import '../../data/models/project.dart';
import '../../engine/readiness_score.dart';

/// Project Dashboard - central hub for a project.
class ProjectDashboardScreen extends StatefulWidget {
  final Project? project; // passed from route extra

  const ProjectDashboardScreen({
    super.key,
    this.project,
  });

  @override
  State<ProjectDashboardScreen> createState() => _ProjectDashboardScreenState();
}

class _ProjectDashboardScreenState extends State<ProjectDashboardScreen>
    with SingleTickerProviderStateMixin {
  late final ScrollController _scrollController;
  bool _hasAppeared = false;
  bool _showClearedStamp = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasAppeared) {
      _hasAppeared = true;
      // Check if readiness score just crossed 85 for the first time
      // final score = widget.project?.readinessScore ?? 0;
      // if (score >= 85 && !_showClearedStamp) {
      //   _showClearedStamp = true;
      //   HapticSuccess();
      // }
    }
  }

  @override
  Widget build(BuildContext context) {
    final project = widget.project;
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Calculate readiness score
    final score = project?.readinessScore ?? 0;
    final band = ReadinessScore.getBand(score);

    // Determine if we should show the CLEARED stamp (first time crossing 85)
    // This would use state management; for now, simple check
    final shouldShowStamp = score >= 85;

    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // App bar
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: _buildAppBar(context, colors, isDark, project, score, band),
          ),

          // Body content
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                // We'll have a single child layout
                return _buildBody(context, project, colors, isDark, score, band);
              },
              childCount: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(
      BuildContext context,
      SubmitraColors colors,
      bool isDark,
      Project? project,
      int score,
      String band,
      ) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      toolbarHeight: 80,
      automaticallyImplyLeading: false,
      title: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            project?.name ?? 'Project',
            style: TextStyle(
              fontFamily: 'InstrumentSerif',
              fontSize: 24,
              height: 26 / 24,
              fontWeight: FontWeight.w400,
              letterSpacing: -0.3,
              color: colors.textPrimary,
            ),
          ),
          Text(
            band,
            style: TextStyle(
              fontFamily: 'JetBrainsMono',
              fontSize: 13,
              height: 19 / 13,
              fontWeight: FontWeight.w400,
              letterSpacing: 0,
              color: _bandColor(colors, band),
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () => context.go('/project-editor'),
        ),
      ],
    );
  }

  Color _bandColor(SubmitraColors colors, String band) {
    if (band == 'Cleared') return colors.cleared;
    if (band == 'Hold') return colors.hold;
    return colors.rejected;
  }

  Widget _buildBody(
      BuildContext context,
      Project? project,
      SubmitraColors colors,
      bool isDark,
      int score,
      String band,
      ) {
    // Determine the "next step" - the single most valuable incomplete task
    String? nextStep;
    if (project?.sdkIds.isEmpty ?? true) {
      nextStep = 'Review SDK stack';
    } else if (project?.ownData.isEmpty ?? true) {
      nextStep = 'Configure your data';
    } else if (project?.permissions.isEmpty ?? true) {
      nextStep = 'Add permissions';
    } else if (project?.checklist.values?.any((e) => e) ?? false) {
      nextStep = 'View outputs';
    } else {
      nextStep = 'Complete checklist';
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Readiness gauge centered
          Center(
            child: ReadinessGauge(
              currentScore: score,
              targetScore: score, // no animation on direct build
              animate: false,
            ),
          ),
          const SizedBox(height: 24),

          // "Next step" card
          _NextStepCard(
            title: nextStep ?? '—',
            onTap: () => _onNextStepTap(context),
          ),
          const SizedBox(height: 24),

          // Module grid (2x2)
          _ModuleGrid(
            onSdkTap: () => context.go('/sdk-picker'),
            onDataTap: () => context.go('/your-data'),
            onPermissionsTap: () => context.go('/permissions'),
            onChecklistTap: () => context.go('/checklist'),
          ),
          const SizedBox(height: 32),

          // Outputs tile (full-width, paper ticket style)
          _OutputsTile(
            onTap: () => context.go('/outputs'),
          ),
        ],
      ),
    );
  }

  void _onNextStepTap(BuildContext context) {
    HapticFeedback.selectionClick();
    // Navigate to the relevant screen
    // In a real app, we'd determine the exact screen based on the project state
    context.go('/sdk-picker'); // default
  }
}

/// Card showing the single most valuable incomplete task.
class _NextStepCard extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _NextStepCard({
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.hairline),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Thin signal bar (3px)
          Container(
            width: 3,
            color: colors.signal,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: onTap,
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 2x2 module grid.
class _ModuleGrid extends StatelessWidget {
  final VoidCallback onSdkTap;
  final VoidCallback onDataTap;
  final VoidCallback onPermissionsTap;
  final VoidCallback onChecklistTap;

  const _ModuleGrid({
    required this.onSdkTap,
    required this.onDataTap,
    required this.onPermissionsTap,
    required this.onChecklistTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return Row(
      children: [
        Expanded(
          child: _ModuleTile(
            icon: Icons.code_rounded,
            title: 'SDK stack',
            subtitle: '5 SDKs',
            onTap: onSdkTap,
            colors: colors,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ModuleTile(
            icon: Icons.person_add_rounded,
            title: 'Your data',
            subtitle: '3 types',
            onTap: onDataTap,
            colors: colors,
          ),
        ),
      ],
    );
  }
}

class _ModuleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final SubmitraColors colors;

  const _ModuleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.hairline),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: colors.signal,
                size: 20,
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontFamily: 'JetBrainsMono',
              fontSize: 11,
              color: colors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Outputs tile (paper ticket style).
class _OutputsTile extends StatelessWidget {
  final VoidCallback onTap;

  const _OutputsTile({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: colors.paper,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.hairline),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Generate store answers',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: colors.paperInk,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: colors.paperMuted,
            ),
          ],
        ),
      ),
    );
  }
}