import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/project.dart';
import '../../core/widgets/ticket_card.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/theme/submitra_theme.dart';

/// Home screen — "Departures".
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final int _projectCount = 0;
  final int _clearedCount = 0;
  late final ScrollController _scrollController;
  bool _hasAppeared = false;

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
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final projects = _buildSampleProjects(context);

    return Scaffold(
      backgroundColor: colors.ink,
      body: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
            floating: false,
            pinned: true,
            automaticallyImplyLeading: false,
            backgroundColor: colors.ink,
            elevation: 0,
            title: _buildLargeTitle(context, colors, isDark),
            actions: [
              IconButton(
                icon: Icon(
                  Icons.document_scanner_rounded,
                  size: 22,
                  color: colors.textSecondary,
                ),
                onPressed: () => context.go('/decoder'),
              ),
              IconButton(
                icon: Icon(
                  Icons.tune_rounded,
                  size: 22,
                  color: colors.textSecondary,
                ),
                onPressed: () => context.go('/settings'),
              ),
            ],
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final project = projects[index];
                return TicketCard(
                  projectName: project.name,
                  readinessScore: project.readinessScore,
                  colorTag: project.getColorTag(context),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    context.go('/project-dashboard',
                        extra: {'project': project});
                  },
                  onDelete: () => _showDeleteConfirm(context, project),
                );
              },
              childCount: projects.length,
            ),
          ),
          if (projects.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _EmptyState(),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: _BottomNewProjectBar(
          onNewProject: _onNewProject,
        ),
      ),
    );
  }

  Widget _buildLargeTitle(BuildContext context, SubmitraColors colors, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Departures',
          style: TextStyle(
            fontFamily: 'InstrumentSerif',
            fontSize: 32,
            height: 36 / 32,
            fontWeight: FontWeight.w400,
            letterSpacing: -0.5,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '$_projectCount PROJECTS · $_clearedCount CLEARED',
          style: TextStyle(
            fontFamily: 'JetBrainsMono',
            fontSize: 12,
            height: 16 / 12,
            fontWeight: FontWeight.w400,
            letterSpacing: 0,
            color: colors.textTertiary,
          ),
        ),
      ],
    );
  }

  List<Project> _buildSampleProjects(BuildContext context) {
    return [];
  }

  void _showDeleteConfirm(BuildContext context, Project project) {
    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Delete project'),
        content: Text('Delete "${project.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              HapticFeedback.lightImpact();
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Color(0xFF5D5D5D)),
            ),
          ),
        ],
      ),
    );
  }

  void _onNewProject() {
    HapticFeedback.mediumImpact();
    context.go('/project-editor');
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'No departures yet',
              style: TextStyle(
                fontFamily: 'InstrumentSerif',
                fontSize: 30,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.3,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Create your first project to check it against App Store and Google Play rules.',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 16,
                fontWeight: FontWeight.w500,
                letterSpacing: 0,
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            PrimaryButton(
              secondary: true,
              onPressed: () => context.go('/project-editor'),
              text: 'New project',
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomNewProjectBar extends StatelessWidget {
  final VoidCallback onNewProject;

  const _BottomNewProjectBar({
    required this.onNewProject,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;

    return Container(
      margin: const EdgeInsets.only(bottom: 16, left: 20, right: 20),
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.hairline),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onNewProject,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_circle_outline_rounded,
                color: colors.signal,
                size: 22,
              ),
              const SizedBox(width: 8),
              Text(
                'New project',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
