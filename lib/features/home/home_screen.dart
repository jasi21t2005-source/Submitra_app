import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/submitra_theme.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/ticket_card.dart';
import '../../data/models/project.dart';
import '../../data/repositories/project_repository.dart';

/// Home screen — "Departures".
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final ScrollController _scrollController;
  List<Project> _projects = [];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _loadProjects();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _loadProjects() {
    final loaded = ProjectRepository.instance.getAll();
    if (mounted) {
      setState(() => _projects = loaded);
    } else {
      _projects = loaded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final clearedCount =
        _projects.where((p) => p.readinessScore >= 85).length;

    return Scaffold(
      backgroundColor: colors.ink,
      body: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            automaticallyImplyLeading: false,
            backgroundColor: colors.ink,
            elevation: 0,
            title: _buildLargeTitle(
              colors,
              _projects.length,
              clearedCount,
            ),
            actions: [
              IconButton(
                icon: Icon(
                  Icons.document_scanner_rounded,
                  size: 22,
                  color: colors.textSecondary,
                ),
                onPressed: () => context.push('/decoder'),
              ),
              IconButton(
                icon: Icon(
                  Icons.tune_rounded,
                  size: 22,
                  color: colors.textSecondary,
                ),
                onPressed: () async {
                  await context.push('/settings');
                  _loadProjects();
                },
              ),
            ],
          ),
          if (_projects.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final project = _projects[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TicketCard(
                        projectName: project.name,
                        readinessScore: project.readinessScore,
                        colorTag: project.getColorTag(context),
                        onTap: () async {
                          HapticFeedback.selectionClick();
                          await context.push(
                            '/project-dashboard',
                            extra: project,
                          );
                          _loadProjects();
                        },
                        onDelete: () => _showDeleteConfirm(context, project),
                      ),
                    );
                  },
                  childCount: _projects.length,
                ),
              ),
            )
          else
            SliverFillRemaining(
              hasScrollBody: false,
              child: _EmptyState(onCreatePressed: _onNewProject),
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

  Widget _buildLargeTitle(
    SubmitraColors colors,
    int projectCount,
    int clearedCount,
  ) {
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
          '$projectCount PROJECTS · $clearedCount CLEARED',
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

  void _showDeleteConfirm(BuildContext context, Project project) {
    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: const Text('Delete project'),
        content: Text('Delete "${project.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await ProjectRepository.instance.delete(project.id);
              HapticFeedback.lightImpact();
              _loadProjects();
            },
            child: Text(
              'Delete',
              style: TextStyle(color: SubmitraTheme.of(context).colors.rejected),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onNewProject() async {
    HapticFeedback.mediumImpact();
    await context.push('/project-editor');
    _loadProjects();
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onCreatePressed;

  const _EmptyState({required this.onCreatePressed});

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
              onPressed: onCreatePressed,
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
