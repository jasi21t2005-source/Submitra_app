import 'package:flutter/material.dart';
import 'core/router.dart';
import 'core/strings.dart';
import 'core/theme/submitra_theme.dart';

/// In-app Privacy Policy screen - short text version.
class InAppPrivacyPolicyScreen extends StatefulWidget {
  const InAppPrivacyPolicyScreen({super.key});

  @override
  State<InAppPrivacyPolicyScreen> createState() => _InAppPrivacyPolicyScreenState();
}

class _InAppPrivacyPolicyScreenState extends State<InAppPrivacyPolicyScreen> {
  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? colors.ink : colors.surface,
      appBar: _buildAppBar(context, colors, isDark),
      body: _buildBody(context, colors, isDark),
    );
  }

  AppBar _buildAppBar(BuildContext context, SubmitraColors colors, bool isDark) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: const Text('Privacy Policy'),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () => safePop(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SubmitraColors colors, bool isDark) {
    final text = inAppPrivacyPolicyOverview;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 16,
          height: 1.6,
          color: colors.textPrimary,
        ),
      ),
    );
  }
}
