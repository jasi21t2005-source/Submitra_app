import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/router.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/theme/submitra_theme.dart';
import '../../engine/permission_quality.dart';
import '../../data/models/permission_entry.dart';
import '../../data/models/project.dart';
import '../../data/repositories/project_repository.dart';

/// Permissions screen - list and manage permission entries.
class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key, this.project});

  final Project? project;

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  late List<PermissionEntry> _permissions;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _permissions = List.of(widget.project?.permissions ?? const []);
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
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
        onPressed: () => safePop(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SubmitraColors colors, bool isDark) {
    if (_permissions.isEmpty) {
      return _EmptyPermissionsState(
        onAddPressed: _onAddPressed,
        colors: colors,
      );
    }

    return _PermissionList(
      permissions: _permissions,
      onAddPressed: _onAddPressed,
      onEdit: _onEditPressed,
      onRemove: _onRemove,
      colors: colors,
      isDark: isDark,
    );
  }

  Widget _buildBottomBar(SubmitraColors colors, bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: PrimaryButton(
        text: 'Done',
        onPressed: () => safePop(context),
      ),
    );
  }

  Future<void> _onAddPressed() async {
    if (_isUpdating) return;
    HapticFeedback.lightImpact();
    final result = await context.push<PermissionEntry>('/permission-editor');
    if (result != null && mounted) {
      await _savePermissions([..._permissions, result]);
    }
  }

  Future<void> _onEditPressed(int index) async {
    if (_isUpdating) return;
    HapticFeedback.lightImpact();
    final result = await context.push<PermissionEntry>(
      '/permission-editor',
      extra: _permissions[index],
    );
    if (result != null && mounted) {
      final updated = [..._permissions];
      updated[index] = result;
      await _savePermissions(updated);
    }
  }

  Future<void> _onRemove(PermissionEntry permission) async {
    HapticFeedback.mediumImpact();
    await _savePermissions([..._permissions]..remove(permission));
  }

  Future<void> _savePermissions(List<PermissionEntry> permissions) async {
    if (_isUpdating) return;
    _isUpdating = true;
    try {
      final id = widget.project?.id;
      if (id != null) {
        await ProjectRepository.instance.update(
          id,
          (project) => project.copyWith(permissions: permissions),
        );
      }
      if (mounted) setState(() => _permissions = permissions);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save permissions.')),
      );
    } finally {
      _isUpdating = false;
    }
  }
}

class _EmptyPermissionsState extends StatelessWidget {
  final VoidCallback onAddPressed;
  final SubmitraColors colors;

  const _EmptyPermissionsState({
    required this.onAddPressed,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.lock,
            size: 80,
            color: Color(0xFF5C6773),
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

class _PermissionList extends StatefulWidget {
  final List<PermissionEntry> permissions;
  final VoidCallback onAddPressed;
  final ValueChanged<int> onEdit;
  final ValueChanged<PermissionEntry> onRemove;
  final SubmitraColors colors;
  final bool isDark;

  const _PermissionList({
    required this.permissions,
    required this.onAddPressed,
    required this.onEdit,
    required this.onRemove,
    required this.colors,
    required this.isDark,
  });

  @override
  State<_PermissionList> createState() => _PermissionListState();
}

class _PermissionListState extends State<_PermissionList> {
  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: widget.permissions.length,
      itemBuilder: (context, index) {
        final perm = widget.permissions[index];
        return _PermissionCard(
          permission: perm,
          onEdit: () => widget.onEdit(index),
          onRemove: () => widget.onRemove(perm),
          colors: colors,
        );
      },
    );
  }
}

class _PermissionCard extends StatelessWidget {
  final PermissionEntry permission;
  final VoidCallback onEdit;
  final VoidCallback onRemove;
  final SubmitraColors colors;

  const _PermissionCard({
    required this.permission,
    required this.onEdit,
    required this.onRemove,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (qualityScore, _) = PermissionQuality.scoreText(
      generatedText: permission.generatedText,
      featureDescription: permission.featureDescription,
    );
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
                _QualityBadge(score: qualityScore, colors: colors),
                const SizedBox(width: 4),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Uses: ${permission.featureDescription.isEmpty ? '—' : permission.featureDescription}',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 12,
                color: colors.textTertiary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Usage: ${permission.generatedText.isEmpty ? '—' : permission.generatedText}',
              style: TextStyle(
                fontFamily: 'JetBrainsMono',
                fontSize: 11,
                color: colors.paperMuted,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: onEdit,
                  child: const Text('Edit'),
                ),
                TextButton(
                  onPressed: onRemove,
                  child: const Text(
                    'Remove',
                    style: TextStyle(color: Color(0xFF5D5D5D)),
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
    if (score >= 3) return colors.cleared;
    if (score >= 2) return colors.hold;
    return colors.rejected;
  }
}
