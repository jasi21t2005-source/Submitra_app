import 'package:flutter/material.dart';
import '../../core/router.dart';
import '../../core/theme/submitra_theme.dart';

/// Outputs screen with tabs: App Privacy, Data Safety, Manifest, Policy.
class OutputsScreen extends StatefulWidget {
  const OutputsScreen({super.key});

  @override
  State<OutputsScreen> createState() => _OutputsScreenState();
}

class _OutputsScreenState extends State<OutputsScreen>
    with SingleTickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: colors.ink,
        appBar: _buildAppBar(context, colors, isDark),
        body: _buildBody(context, colors, isDark),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context, SubmitraColors colors, bool isDark) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: const Text('Outputs'),
      bottom: _buildTabBar(context, colors, isDark),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () => safePop(context),
      ),
    );
  }

  TabBar _buildTabBar(BuildContext context, SubmitraColors colors, bool isDark) {
    return TabBar(
      indicator: BoxDecoration(
        color: colors.paper,
        borderRadius: BorderRadius.circular(18),
      ),
      labelColor: colors.paperInk,
      unselectedLabelColor: colors.paperMuted,
      tabs: const [
        Tab(text: 'App Privacy'),
        Tab(text: 'Data Safety'),
        Tab(text: 'Manifest'),
        Tab(text: 'Policy'),
      ],
    );
  }

  Widget _buildBody(BuildContext context, SubmitraColors colors, bool isDark) {
    return const TabBarView(
      children: [
        _AppPrivacyTab(),
        _DataSafetyTab(),
        _ManifestTab(),
        _PolicyTab(),
      ],
    );
  }
}

/// App Privacy tab.
class _AppPrivacyTab extends StatefulWidget {
  const _AppPrivacyTab();

  @override
  State<_AppPrivacyTab> createState() => _AppPrivacyTabState();
}

class _AppPrivacyTabState extends State<_AppPrivacyTab> {
  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'App Privacy',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'App Store privacy details generated successfully.',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 14,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Data Safety tab.
class _DataSafetyTab extends StatefulWidget {
  const _DataSafetyTab();

  @override
  State<_DataSafetyTab> createState() => _DataSafetyTabState();
}

class _DataSafetyTabState extends State<_DataSafetyTab> {
  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Data Safety',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Google Play Data Safety report generated successfully.',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 14,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Manifest tab.
class _ManifestTab extends StatefulWidget {
  const _ManifestTab();

  @override
  State<_ManifestTab> createState() => _ManifestTabState();
}

class _ManifestTabState extends State<_ManifestTab> {
  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Manifest',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'PrivacyInfo.xcprivacy and required reasons generated successfully.',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 14,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Policy tab.
class _PolicyTab extends StatefulWidget {
  const _PolicyTab();

  @override
  State<_PolicyTab> createState() => _PolicyTabState();
}

class _PolicyTabState extends State<_PolicyTab> {
  @override
  Widget build(BuildContext context) {
    final colors = SubmitraTheme.of(context).colors;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Policy',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'In-app privacy policy text generated successfully.',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 14,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
