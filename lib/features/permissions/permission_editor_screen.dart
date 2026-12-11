import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/router.dart';
import '../../core/theme/submitra_theme.dart';
import '../../core/widgets/primary_button.dart';
import '../../data/models/permission_entry.dart';
import '../../engine/permission_quality.dart';

/// Editor screen for creating or editing a permission entry.
class PermissionEditorScreen extends StatefulWidget {
  final PermissionEntry? initialEntry;

  const PermissionEditorScreen({super.key, this.initialEntry});

  @override
  State<PermissionEditorScreen> createState() => _PermissionEditorScreenState();
}

class _PermissionEditorScreenState extends State<PermissionEditorScreen> {
  static const Map<String, String> _capabilities = {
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

  late String _selectedCapability;
  late final TextEditingController _featureController;
  late final TextEditingController _generatedController;

  @override
  void initState() {
    super.initState();
    _selectedCapability = widget.initialEntry?.capabilityId ?? 'camera';
    _featureController = TextEditingController(
      text: widget.initialEntry?.featureDescription ?? '',
    );
    _generatedController = TextEditingController(
      text: widget.initialEntry?.generatedText ?? '',
    );
  }

  @override
  void dispose() {
    _featureController.dispose();
    _generatedController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final (quality, _) = PermissionQuality.scoreText(
      generatedText: _generatedController.text.trim(),
      featureDescription: _featureController.text.trim(),
    );
    final qualityLabel = PermissionQuality.getQualityLabel(quality);
    final qualityColor = quality >= 3
        ? colors.cleared
        : quality >= 2
            ? colors.hold
            : colors.rejected;

    return Scaffold(
      backgroundColor: colors.ink,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          'Permission editor',
          style: TextStyle(color: colors.textPrimary),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: colors.textPrimary,
          ),
          onPressed: () => safePop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Capability',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _selectedCapability,
                dropdownColor: colors.surface,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 14,
                  color: colors.textPrimary,
                ),
                items: _capabilities.entries
                    .map(
                      (e) => DropdownMenuItem<String>(
                        value: e.key,
                        child: Text(e.value),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedCapability = val);
                  }
                },
              ),
              const SizedBox(height: 20),
              Text(
                'What does the user do with it?',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _featureController,
                style: TextStyle(color: colors.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'e.g. Scan QR codes and upload profile photos',
                ),
                onChanged: (value) {
                  if (_generatedController.text.isEmpty && value.trim().isNotEmpty) {
                    _generatedController.text =
                        'Allow access to ${_capabilities[_selectedCapability]?.toLowerCase() ?? _selectedCapability} so you can ${value.trim()}.';
                  }
                  setState(() {});
                },
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Text(
                    'Generated usage string',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: colors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: qualityColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: qualityColor),
                    ),
                    child: Text(
                      qualityLabel,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: qualityColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _generatedController,
                maxLines: 3,
                style: TextStyle(
                  fontFamily: 'JetBrainsMono',
                  fontSize: 13,
                  color: colors.textPrimary,
                ),
                decoration: const InputDecoration(
                  hintText: 'Describe specifically why your app uses this capability...',
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  text: 'Save permission',
                  enabled: _generatedController.text.trim().isNotEmpty,
                  onPressed: _onSave,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onSave() {
    HapticFeedback.mediumImpact();
    final entry = PermissionEntry(
      capabilityId: _selectedCapability,
      featureDescription: _featureController.text.trim(),
      generatedText: _generatedController.text.trim(),
    );
    safePop(context, entry);
  }
}
