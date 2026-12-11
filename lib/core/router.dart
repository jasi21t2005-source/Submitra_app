import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:store_readiness_kit/data/models/permission_entry.dart';
import 'package:store_readiness_kit/data/models/project.dart';
import 'package:store_readiness_kit/disclaimer_screen.dart';
import 'package:store_readiness_kit/features/checklist/checklist_screen.dart';
import 'package:store_readiness_kit/features/decoder/rejection_decoder_screen.dart';
import 'package:store_readiness_kit/features/guidelines/guidelines_screen.dart';
import 'package:store_readiness_kit/features/home/home_screen.dart';
import 'package:store_readiness_kit/features/onboarding/home/onboarding_screen.dart';
import 'package:store_readiness_kit/features/outputs/outputs_screen.dart';
import 'package:store_readiness_kit/features/own_data/own_data_screen.dart';
import 'package:store_readiness_kit/features/permissions/permission_editor_screen.dart';
import 'package:store_readiness_kit/features/permissions/permissions_screen.dart';
import 'package:store_readiness_kit/features/project_dashboard/project_dashboard_screen.dart';
import 'package:store_readiness_kit/features/project_editor/project_editor_screen.dart';
import 'package:store_readiness_kit/features/sdk_picker/sdk_picker_screen.dart';
import 'package:store_readiness_kit/features/settings/import_projects_screen.dart';
import 'package:store_readiness_kit/features/settings/settings_screen.dart';
import 'package:store_readiness_kit/in_app_privacy_policy_screen.dart';

/// Safely pops the current route, falling back to `/home` if there is nothing on the stack.
void safePop<T extends Object?>(BuildContext context, [T? result]) {
  if (!context.mounted || ModalRoute.of(context)?.isCurrent == false) return;
  if (context.canPop()) {
    context.pop<T>(result);
  } else {
    context.go('/home');
  }
}

Project? _extractProject(Object? extra) {
  if (extra is Project) return extra;
  if (extra is Map && extra['project'] is Project) {
    return extra['project'] as Project;
  }
  return null;
}

/// Routes for the Submitra app.
final GoRouter router = GoRouter(
  initialLocation: '/',
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Page not found',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/home'),
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    ),
  ),
  routes: [
    // Onboarding (first launch only)
    GoRoute(
      path: '/',
      builder: (context, state) => const OnboardingScreen(),
    ),

    // Home / Departures
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeScreen(),
    ),

    // Project Editor (create & edit)
    GoRoute(
      path: '/project-editor',
      builder: (context, state) => ProjectEditorScreen(
        project: _extractProject(state.extra),
      ),
    ),

    // Project Dashboard
    GoRoute(
      path: '/project-dashboard',
      builder: (context, state) => ProjectDashboardScreen(
        project: _extractProject(state.extra),
      ),
    ),

    // SDK Picker
    GoRoute(
      path: '/sdk-picker',
      builder: (context, state) =>
          SdkPickerScreen(project: _extractProject(state.extra)),
    ),

    // Your Data (own-code collection wizard)
    GoRoute(
      path: '/your-data',
      builder: (context, state) =>
          YourDataScreen(project: _extractProject(state.extra)),
    ),

    // Permissions
    GoRoute(
      path: '/permissions',
      builder: (context, state) =>
          PermissionsScreen(project: _extractProject(state.extra)),
    ),

    // Permission Editor
    GoRoute(
      path: '/permission-editor',
      builder: (context, state) => PermissionEditorScreen(
        initialEntry:
            state.extra is PermissionEntry ? state.extra as PermissionEntry : null,
      ),
    ),

    // Outputs (tabs)
    GoRoute(
      path: '/outputs',
      builder: (context, state) => const OutputsScreen(),
    ),

    // Checklist
    GoRoute(
      path: '/checklist',
      builder: (context, state) =>
          ChecklistScreen(project: _extractProject(state.extra)),
    ),

    // Rejection Decoder
    GoRoute(
      path: '/decoder',
      builder: (context, state) => const RejectionDecoderScreen(),
    ),

    // Guideline Library
    GoRoute(
      path: '/guidelines',
      builder: (context, state) => const GuidelinesScreen(),
    ),

    // Settings
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
      routes: [
        GoRoute(
          path: 'import',
          builder: (context, state) => const ImportProjectsScreen(),
        ),
      ],
    ),

    // In-app Privacy Policy
    GoRoute(
      path: '/privacy-policy',
      builder: (context, state) => const InAppPrivacyPolicyScreen(),
    ),

    // Disclaimer
    GoRoute(
      path: '/disclaimer',
      builder: (context, state) => const DisclaimerScreen(),
    ),
  ],
);
