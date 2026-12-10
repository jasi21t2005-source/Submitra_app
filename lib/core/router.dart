import 'package:go_router/go_router.dart';
import 'package:store_readiness_kit/features/onboarding/home/onboarding_screen.dart';
import 'package:store_readiness_kit/features/home/home_screen.dart';
import 'package:store_readiness_kit/features/project_editor/project_editor_screen.dart';
import 'package:store_readiness_kit/features/project_dashboard/project_dashboard_screen.dart';
import 'package:store_readiness_kit/features/sdk_picker/sdk_picker_screen.dart';
import 'package:store_readiness_kit/features/own_data/own_data_screen.dart';
import 'package:store_readiness_kit/features/permissions/permissions_screen.dart';
import 'package:store_readiness_kit/features/outputs/outputs_screen.dart';
import 'package:store_readiness_kit/features/checklist/checklist_screen.dart';
import 'package:store_readiness_kit/features/decoder/rejection_decoder_screen.dart';
import 'package:store_readiness_kit/features/guidelines/guidelines_screen.dart';
import 'package:store_readiness_kit/features/settings/settings_screen.dart';
import 'package:store_readiness_kit/in_app_privacy_policy_screen.dart';
import 'package:store_readiness_kit/disclaimer_screen.dart';

/// Routes for the Submitra app.
final GoRouter router = GoRouter(
  initialLocation: '/',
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
      builder: (context, state) => const ProjectEditorScreen(),
    ),

    // Project Dashboard
    GoRoute(
      path: '/project-dashboard',
      builder: (context, state) => const ProjectDashboardScreen(),
    ),

    // SDK Picker
    GoRoute(
      path: '/sdk-picker',
      builder: (context, state) => const SdkPickerScreen(),
    ),

    // Your Data (own-code collection wizard)
    GoRoute(
      path: '/your-data',
      builder: (context, state) => const YourDataScreen(),
    ),

    // Permissions
    GoRoute(
      path: '/permissions',
      builder: (context, state) => const PermissionsScreen(),
    ),

    // Outputs (tabs)
    GoRoute(
      path: '/outputs',
      builder: (context, state) => const OutputsScreen(),
    ),

    // Checklist
    GoRoute(
      path: '/checklist',
      builder: (context, state) => const ChecklistScreen(),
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
  // Enable iOS swipe-back
  // safeNavigatorKey and backButtonDispatcher are not needed with go_router 13+
);