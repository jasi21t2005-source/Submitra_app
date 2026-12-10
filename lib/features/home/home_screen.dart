import 'package:flutter/material.dart';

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
      // Load project data from Hive
      // _loadProjects();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Sample projects for now
    final projects = _buildSampleProjects(context);

    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // Custom app bar with large serif title
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: _buildLargeTitle(context, colors, isDark),
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 20,
                color: colors.textPrimary,
              ),
              onPressed: () => context.pop(),
            ),
            actions: [
              // Decoder icon button
              IconButton(
                icon: Icon(
                  Icons.document_scanner_rounded,
                  size: 22,
                  color: colors.textSecondary,
                ),
                onPressed: () => context.go('/decoder'),
              ),
              // Settings icon button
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

          // Projects list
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

          // Empty state if no projects
          if (projects.isEmpty)
            SliverToBoxAdapter(
              child: _EmptyState(),
            ),
        ],
      ),

      // Bottom bar: "+ New project"
      bottomNavigationBar: _BottomNewProjectBar(
        onNewProject: _onNewProject,
      ),
    );
  }

  AppBar _buildLargeTitle(BuildContext context, SubmitraColors colors, bool isDark) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      toolbarHeight: 100,
      automaticallyImplyLeading: false,
      title: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Departures',
            style: isDark
                ? TextStyle(
                    fontFamily: 'InstrumentSerif',
                    fontSize: 40,
                    height: 44 / 40,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -0.5,
                    color: colors.textPrimary,
                  )
                : TextStyle(
                    fontFamily: 'InstrumentSerif',
                    fontSize: 40,
                    height: 44 / 40,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -0.5,
                    color: Color(0xFF14181D),
                  ),
          ),
          const SizedBox(height: 4),
          Text(
            '${_projectCount} PROJECTS · ${_clearedCount} CLEARED',
            style: TextStyle(
              fontFamily: 'JetBrainsMono',
              fontSize: 13,
              height: 19 / 13,
              fontWeight: FontWeight.w400,
              letterSpacing: 0,
              color: colors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  List<Project> _buildSampleProjects(BuildContext context) {
    // Return sample projects; in a real app, these would come from Hive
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
              style: TextStyle(color: Color(0xFF5D5D)),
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

/// Empty state illustration for when there are no projects.
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'No departures yet',
            style: TextStyle(
              fontFamily: 'InstrumentSerif',
              fontSize: 30,
              fontWeight: FontWeight.w400,
              letterSpacing: -0.3,
              color: Color(0xFF1A1D21),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Create your first project to check it against App Store and Google Play rules.',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 17,
              fontWeight: FontWeight.w500,
              letterSpacing: 0,
              color: Color(0xFF5C6773),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          PrimaryButton(
            secondary: true,
            onPressed: () => context.go('/project-editor'),
            text: 'New project',
          ),
        ],
      ),
    );
  }
}

/// Bottom bar for "New project" (not a FAB, per spec).
class _BottomNewProjectBar extends StatelessWidget {
  final VoidCallback onNewProject;

  const _BottomNewProjectBar({
    required this.onNewProject,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.hairline),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onNewProject,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.add_circle_outline_rounded,
                color: colors.signal,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                'New project',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: colors.onSignal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}