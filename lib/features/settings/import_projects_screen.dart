import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/router.dart';
import '../../core/theme/submitra_theme.dart';
import '../../core/widgets/primary_button.dart';
import '../../data/repositories/project_repository.dart';

/// Screen to paste exported JSON and import/merge projects locally.
class ImportProjectsScreen extends StatefulWidget {
  const ImportProjectsScreen({super.key});

  @override
  State<ImportProjectsScreen> createState() => _ImportProjectsScreenState();
}

class _ImportProjectsScreenState extends State<ImportProjectsScreen> {
  final TextEditingController _jsonController = TextEditingController();
  String? _errorMessage;
  bool _isImporting = false;

  @override
  void dispose() {
    _jsonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;

    return Scaffold(
      backgroundColor: colors.ink,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          'Import projects',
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
        actions: [
          TextButton.icon(
            onPressed: _pasteFromClipboard,
            icon: Icon(Icons.content_paste_rounded, size: 18, color: colors.signal),
            label: Text(
              'Paste',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontWeight: FontWeight.w600,
                color: colors.signal,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Paste previously exported Submitra JSON below to import and merge projects.',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 14,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: TextField(
                  controller: _jsonController,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  onChanged: (_) {
                    if (_errorMessage != null) {
                      setState(() => _errorMessage = null);
                    }
                  },
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 13,
                    color: colors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: '{\n  "projects": [ ... ]\n}',
                    hintStyle: TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontSize: 13,
                      color: colors.textTertiary,
                    ),
                    filled: true,
                    fillColor: colors.surface,
                    alignLabelWithHint: true,
                  ),
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colors.rejected,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  text: _isImporting ? 'Importing...' : 'Import projects',
                  enabled: !_isImporting,
                  onPressed: _onImport,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pasteFromClipboard() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      if (!mounted) return;
      if (data?.text != null && data!.text!.isNotEmpty) {
        _jsonController.text = data.text!;
        setState(() => _errorMessage = null);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Clipboard is empty')),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Could not read from clipboard.');
    }
  }

  Future<void> _onImport() async {
    if (_isImporting) return;
    setState(() {
      _isImporting = true;
      _errorMessage = null;
    });

    try {
      final count = await ProjectRepository.instance.importFromJson(
        _jsonController.text,
      );
      HapticFeedback.mediumImpact();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Imported $count project(s)')),
      );
      safePop(context);
    } on FormatException catch (e) {
      if (!mounted) return;
      setState(() {
        _isImporting = false;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isImporting = false;
        _errorMessage = 'Failed to import projects. Check the JSON and try again.';
      });
    }
  }
}
