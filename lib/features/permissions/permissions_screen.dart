import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/strings.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/code_block.dart';
import '../../core/theme/submitra_theme.dart';
import '../../engine/permission_quality.dart';
import '../../data/models/permission_entry.dart';

/// Permissions screen - list and manage permission entries.
class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState;
}

class _PermissionsScreenState extends State<PermissionsScreen>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _featureController;
  late final ScrollController _scrollController;
  final List<PermissionEntry> _permissions = [];
  bool _showNoPermissions = true;
  int _qualityScore = 0;
  final _keyController = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _featureController = TextEditingController();
    _scrollController = ScrollController();
    // Initialize with empty state - "This app uses no permissions"
    // In a real app, load from project
    _loadPermissions();
  }

  @override
  void dispose() {
    _featureController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadPermissions() async {
    // Load permissions from project/Hive
    // For now, start with empty state
    setState(() {
      _showNoPermissions = true;
      _permissions.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final submitraColors = SubmitraTheme.of(context).colors;
    final colors = submitraColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: colors.ink,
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
      title: const Text('Permissions'),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () => context.pop(),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SubmitraColors colors, bool isDark) {
    if (_showNoPermissions) {
      return _EmptyPermissionsState(
        onAddPressed: _onAddPressed,
        colors: colors,
      );
    }

    return _PermissionList(
      permissions: _permissions,
      onAddPressed: _onAddPressed,
      onRemove: _onRemove,
      colors: colors,
      isDark: isDark,
    );
  }

  Widget _buildBottomBar(SubmitraColors colors, bool isDark) {
    return PrimaryButton(
      text: 'Done',
      onPressed: () => context.pop(),
    );
  }

  void _onAddPressed() {
    HapticFeedback.lightImpact();
    context.go('/permission-editor');
  }

  void _onRemove(PermissionEntry permission) {
    HapticFeedback.mediumImpact();
    setState(() {
      _permissions.remove(permission);
    });
    if (_permissions.isEmpty) {
      setState(() => _showNoPermissions = true);
    }
  }
}

/// Empty state when no permissions are added.
class _EmptyPermissionsState extends StatelessWidget {
  final VoidCallback onAddPressed;
  final SubmitraColors colors;

  const _EmptyPermissionsState({
    required this.onAddPressed,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final colors = this.colors;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.lock,
            size: 80,
            color: Color(0x5C6773),
          ),
          const SizedBox(height: 24),
          Text(
            'This app uses no permissions',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Add permission',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 14,
              color: colors.signal,
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.underline,
            ),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            secondary: true,
            text: 'Add permission',
            onPressed: onAddPressed,
          ),
        ],
      ),
    );
  }
}

/// List of permission cards.
class _PermissionList extends StatefulWidget {
  final List<PermissionEntry> permissions;
  final VoidCallback onAddPressed;
  final void Function(PermissionEntry) onRemove;
  final SubmitraColors colors;
  final bool isDark;

  const _PermissionList({
    required this.permissions,
    required this.onAddPressed,
    required this.onRemove,
    required this.colors,
    required this.isDark,
  });

  @override
  State<_PermissionList> createState() => _PermissionListState;
}

class _PermissionListState extends State<_PermissionList>
    with SingleTickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: widget.permissions.length,
      itemBuilder: (context, index) {
        final perm = widget.permissions[index];
        return _PermissionCard(
          permission: perm,
          onRemove: widget.onRemove,
          colors: colors,
        );
      },
    );
  }
}

/// Individual permission card.
class _PermissionCard extends StatelessWidget {
  final PermissionEntry permission;
  final void Function(PermissionEntry) onRemove;
  final SubmitraColors colors;

  const _PermissionCard({
    required this.permission,
    required this.onRemove,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final colors = this.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      color: colors.surface,
      elevation: isDark ? 0 : 2,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  _capabilityTitle(permission.capabilityId),
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const Spacer(),
                // Quality badge
                _QualityBadge(score: 3, colors: colors),
                const SizedBox(width: 4),
              ],
            ),
            const SizedBox(height: 4),
            // Feature description preview
            Text(
              'Uses: ${permission.featureDescription ?? '—'}',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 12,
                color: colors.textTertiary,
              ),
            ),
            const SizedBox(height: 4),
            // Generated text preview
            Text(
              'Usage: ${permission.generatedText ?? '—'}',
              style: TextStyle(
                fontFamily: 'JetBrainsMono',
                fontSize: 11,
                color: colors.paperMuted,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
            const SizedBox(height: 8),
            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => context.go('/permission-editor'),
                  child: const Text('Edit'),
                ),
                TextButton(
                  onPressed: onRemove,
                  child: const Text(
                    'Remove',
                    style: TextStyle(color: Color(0xFF5D5D)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _capabilityTitle(String id) {
    final titles = {
      'camera': 'Camera',
      'microphone': 'Microphone',
      'location_when_in_use': 'Location when in use',
      'contacts': 'Contacts',
      'face_id': 'Face ID / Fingerprint',
      'bluetooth': 'Bluetooth',
      'tracking': 'Tracking',
      'motion': 'Motion',
      'speech': 'Speech recognition',
      'local_network': 'Local network',
      'notifications': 'Notifications',
    };
    return titles[id] ?? id;
  }
}

/// Quality badge for permission.
class _QualityBadge extends StatelessWidget {
  final int score;
  final SubmitraColors colors;

  const _QualityBadge({
    required this.score,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final label = PermissionQuality.getQualityLabel(score);
    final color = _getColor(score, context);
    return Tooltip(
      message: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Color _getColor(int score, BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    if (score >= 3) return colors.cleared;
    if (score >= 2) return colors.hold;
    return colors.rejected;
  }
}