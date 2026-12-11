import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/router.dart';
import '../../core/theme/submitra_theme.dart';
import '../../core/widgets/readiness_gauge.dart';
import '../../data/models/project.dart';
import '../../data/repositories/project_repository.dart';
import '../../engine/readiness_score.dart';

/// Project Dashboard - central hub for a project.
class ProjectDashboardScreen extends StatefulWidget {
  final Project? project;

  const ProjectDashboardScreen({
    super.key,
    this.project,
  });

  @override
  State<ProjectDashboardScreen> createState() => _ProjectDashboardScreenState();
}

class _ProjectDashboardScreenState extends State<ProjectDashboardScreen> {
  late final ScrollController _scrollController;
  Project? _project;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _project = widget.project;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _refreshProject() {
    final currentId = _project?.id;
    if (currentId == null) return;
    final fresh = ProjectRepository.instance.getById(currentId);
    if (fresh != null && mounted) {
      setState(() => _project = fresh);
    }
  }

  @override
  Widget build(BuildContext context) {
    final project = _project;
    final colors = SubmitraTheme.of(context).colors;

    final score = project?.readinessScore ?? 0;
    final band = ReadinessScore.getBand(score);

    return Scaffold(
      backgroundColor: colors.ink,
      body: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 100,
            floating: false,
            pinned: true,
            automaticallyImplyLeading: false,
            backgroundColor: colors.ink,
            elevation: 0,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 20,
                color: colors.textPrimary,
              ),
              onPressed: () => safePop(context),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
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
                    color: _bandColor(colors, band),
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: Icon(Icons.edit, color: colors.textPrimary),
                onPressed: () async {
                  await context.push('/project-editor', extra: _project);
                  _refreshProject();
                },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: _buildBody(context, project, colors, score),
          ),
        ],
      ),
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
    int score,
  ) {
    final String nextStep;
    final String nextRoute;
    if (project?.sdkIds.isEmpty ?? true) {
      nextStep = 'Review SDK stack';
      nextRoute = '/sdk-picker';
    } else if (project?.ownData.isEmpty ?? true) {
      nextStep = 'Configure your data';
      nextRoute = '/your-data';
    } else if (project?.permissions.isEmpty ?? true) {
      nextStep = 'Add permissions';
      nextRoute = '/permissions';
    } else if (!(project?.checklist.values.any((e) => e) ?? false)) {
      nextStep = 'Complete checklist';
      nextRoute = '/checklist';
    } else {
      nextStep = 'View outputs';
      nextRoute = '/outputs';
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: ReadinessGauge(
              currentScore: score,
              targetScore: score,
              animate: false,
            ),
          ),
          const SizedBox(height: 24),
          _NextStepCard(
            title: nextStep,
            onTap: () async {
              HapticFeedback.selectionClick();
              await context.push(nextRoute, extra: project);
              _refreshProject();
            },
          ),
          const SizedBox(height: 20),
          _ModuleGrid(
            sdkCount: project?.sdkIds.length ?? 0,
            ownDataCount: project?.ownData.length ?? 0,
            permissionsCount: project?.permissions.length ?? 0,
            checklistDoneCount:
                project?.checklist.values.where((v) => v).length ?? 0,
            onSdkTap: () async {
              await context.push('/sdk-picker', extra: project);
              _refreshProject();
            },
            onDataTap: () async {
              await context.push('/your-data', extra: project);
              _refreshProject();
            },
            onPermissionsTap: () async {
              await context.push('/permissions', extra: project);
              _refreshProject();
            },
            onChecklistTap: () async {
              await context.push('/checklist', extra: project);
              _refreshProject();
            },
          ),
          const SizedBox(height: 24),
          _OutputsTile(
            onTap: () async {
              await context.push('/outputs', extra: project);
              _refreshProject();
            },
          ),
        ],
      ),
    );
  }
}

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
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.hairline),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 3,
              height: 20,
              color: colors.signal,
            ),
            const SizedBox(width: 12),
            Expanded(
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
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: colors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleGrid extends StatelessWidget {
  final int sdkCount;
  final int ownDataCount;
  final int permissionsCount;
  final int checklistDoneCount;
  final VoidCallback onSdkTap;
  final VoidCallback onDataTap;
  final VoidCallback onPermissionsTap;
  final VoidCallback onChecklistTap;

  const _ModuleGrid({
    required this.sdkCount,
    required this.ownDataCount,
    required this.permissionsCount,
    required this.checklistDoneCount,
    required this.onSdkTap,
    required this.onDataTap,
    required this.onPermissionsTap,
    required this.onChecklistTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _ModuleTile(
                icon: Icons.code_rounded,
                title: 'SDK stack',
                subtitle: '$sdkCount SDKs',
                onTap: onSdkTap,
                colors: colors,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ModuleTile(
                icon: Icons.person_add_rounded,
                title: 'Your data',
                subtitle: '$ownDataCount types',
                onTap: onDataTap,
                colors: colors,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ModuleTile(
                icon: Icons.lock_outline_rounded,
                title: 'Permissions',
                subtitle: '$permissionsCount entries',
                onTap: onPermissionsTap,
                colors: colors,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ModuleTile(
                icon: Icons.checklist_rounded,
                title: 'Checklist',
                subtitle: '$checklistDoneCount cleared',
                onTap: onChecklistTap,
                colors: colors,
              ),
            ),
          ],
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
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.hairline),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: colors.signal,
              size: 20,
            ),
            const SizedBox(height: 10),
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
      ),
    );
  }
}

class _OutputsTile extends StatelessWidget {
  final VoidCallback onTap;

  const _OutputsTile({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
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
