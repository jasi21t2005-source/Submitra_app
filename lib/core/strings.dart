/// Centralized user-facing strings for the Submitra app (English UI only, v1).
/// All strings used in widgets, dialogs, and screens should import this file.

/// App store subtitle
const appStoreSubtitle = 'Pass App Review the first time';

/// Onboarding pages
const onboardingPage1Title = 'MY APP → APP STORE';
const onboardingPage1Headline = 'Ship without the guesswork.';
const onboardingPage1Body = 'Submitra checks your paperwork so you don\'t have to guess.';

const onboardingPage2Title = 'SDK CHIPPING';
const onboardingPage2Headline = 'Know what your SDKs collect.';
const onboardingPage2Body = 'Every third-party SDK brings data practices. We make them visible.';

const onboardingPage3Title = 'GET CLEARED';
const onboardingPage3Headline = 'Get cleared for takeoff.';
const onboardingPage3Body = 'Generate your privacy labels, xcprivacy, and policy in minutes.';

/// Home screen
const homeLargeTitle = 'Departures';
String homeNearbyProjects(int n) => '$n PROJECTS · 0 CLEARED';
const homeEmptyStateTitle = 'No departures yet';
const homeEmptyStateSubtitle = 'Create your first project to check it against App Store and Google Play rules';
const homeButtonNewProject = 'New project';
const homeDecoderIcon = 'Rejection Decoder';
const homeSettingsIcon = 'Settings';

// Module tiles
const moduleSdkStack = 'SDK stack';
const moduleYourData = 'Your data';
const modulePermissions = 'Permissions';
const moduleChecklist = 'Checklist';
const outputs = 'Outputs';

// Project editor
const projectEditorTitleNew = 'New project';
const projectEditorTitleEdit = 'Edit project';
const appNameLabel = 'App name';
const appNameMax = 30;
const appNameCounterFormat = '{current}/{max}';
const bundleIdLabel = 'Bundle ID';
const bundleIdPlaceholder = 'com.company.app';
const bundleIdValidation = 'Enter a valid reverse-DNS format';
const storesLabel = 'Stores';
const storeAppStore = 'App Store';
const storeGooglePlay = 'Google Play';
const storesRequired = 'At least one store is required';
const ticketColorLabel = 'Ticket color';
const colorSwatchSignal = 'Signal';
const colorSwatchCleared = 'Cleared';
const colorSwatchInfo = 'Info';
const colorSwatchRejected = 'Rejected';

// About your app toggles
const aboutHasAccounts = 'Has user accounts';
const aboutThirdPartyLogin = 'Uses third-party login';
const aboutHasIAP = 'Sells in-app purchases';
const aboutHasSubscriptions = 'Has subscriptions';
const aboutShowsAds = 'Shows ads';
const aboutHasUGC = 'Users can post content';
const aboutForKids = 'Made for kids';
const aboutTracksUsers = 'Tracks users across other apps';

// Save button
const saveProject = 'Save project';

// Project dashboard
const projectNameDisplay = 'Project name';
const nextStep = 'Next step';
const readinessGaugeAria = 'Readiness gauge';

// Dashboard module titles
const moduleSdkStackTitle = 'SDK stack';
const moduleYourDataTitle = 'Your data';
const modulePermissionsTitle = 'Permissions';
const moduleChecklistTitle = 'Checklist';

// Outputs tab titles
const outputAppPrivacy = 'App Privacy';
const outputDataSafety = 'Data Safety';
const outputManifest = 'Manifest';
const outputPolicy = 'Policy';

// Outputs - App Privacy section
const appPrivacyPreview = 'Preview';
const appPrivacyExport = 'Export';
const appPrivacyStepFormat = 'Step {step}: {question}';

// Outputs - Data Safety section
const dataSafetyTitle = 'Data Safety';
const dataSafetyGlobalQuestions = [
  'Is all data encrypted in transit?',
  'Can users request data deletion?',
  'Is data shared with third parties?',
  'Is data collection required or optional?',
];
const dataSafetyConfirm = 'Confirm';

// Outputs - Manifest section
const manifestTitle = 'Manifest';
const manifestRequiredReasonApi = 'Required Reason API';
const manifestCodeBlockCopy = 'Copy';
const manifestShareFile = 'Share file';

// Outputs - Policy section
const policyTitle = 'Policy';
const policyContactEmail = '{contactEmail}';
const policyDisclaimerBanner =
    '*Template only — not legal advice. Review before publishing.';

// Checklist
const checklistStoreSwitcher = 'App Store / Google Play';
const checklistProgressFormat = '{done}/{total} CLEARED';
const checklistSectionBuild = 'Build';
const checklistSectionMetadata = 'Metadata';
const checklistSectionPrivacy = 'Privacy';
const checklistSectionAccounts = 'Accounts';
const checklistSectionPayments = 'Payments';
const checklistSectionContent = 'Content';
const checklistSectionReviewNotes = 'Review Notes';

// Rejection decoder
const decoderTitle = 'Rejection Decoder';
const decoderPlaceholder = 'Paste the message from App Review here…';
const decodeButton = 'Decode';
const noGuidelineFound = 'No guideline number found';
const possibleMatches = 'Possible matches by keywords';

// Guidelines library
const guidelinesTitle = 'Guideline Library';
const guidelinesReviewedOn = 'Content reviewed on {date}';
const guidelinesAlwaysCheck = 'Always check Apple\'s official guidelines.';

// Settings
const settingsTitle = 'Settings';
const settingsAppearance = 'Appearance';
const settingsThemeSystem = 'System';
const settingsThemeDark = 'Dark';
const settingsThemeLight = 'Light';
const settingsHaptics = 'Haptics';
const settingsHapticsOn = 'Haptics on';
const settingsHapticsOff = 'Haptics off';
const settingsDataExport = 'Export all projects';
const settingsDataImport = 'Import projects';
const settingsDataDelete = 'Delete all data';
const settingsAbout = 'About';
const settingsPrivacyPolicy = 'Privacy Policy';
const settingsDisclaimer = 'Disclaimer';
const settingsVersion = 'Version {version}';
const settingsContact = 'Contact';
const settingsContactEmail = '{CONTACT_EMAIL}';

// About screen
const aboutPrivacyPolicyShort =
    'Submitra collects no data, works fully offline, stores projects only on the device, '
    'no analytics, no tracking, no third parties.';

// In-app privacy policy screen
const inAppPrivacyPolicyOverview =
    'Submitra collects no data, works fully offline, stores projects only on the device, '
    'no analytics, no tracking, no third parties.';

// Disclaimer screen
const disclaimerText =
    'Submitra helps you prepare store submissions. It is not affiliated with Apple or Google, '
    'and it is not legal advice. Store rules and SDK practices change — always verify with '
    'official sources.';

// Version constant
const appVersion = '1.0.0';

// Contact email placeholder
const contactEmailPlaceholder = 'contact@submitra.app';

// Permission entry titles
const permissionCamera = 'Camera';
const permissionMicrophone = 'Microphone';
const permissionLocation = 'Location when in use';
const permissionContacts = 'Contacts';
const permissionFaceId = 'Face ID / Fingerprint';
const permissionBluetooth = 'Bluetooth';
const permissionTracking = 'Tracking';
const permissionMotion = 'Motion';
const permissionSpeech = 'Speech recognition';
const permissionLocalNetwork = 'Local network';
const permissionNotifications = 'Notifications';

// Empty permissions state
const noPermissions = 'This app uses no permissions';

// Quality meter
const qualityWeak = 'Weak';
const qualityOkay = 'Okay';
const qualityStrong = 'Strong';
const qualityTooShort = 'Too short';
const qualityNoFeatureMention = "Doesn't mention the feature";
const qualityVaguePhrase = "Contains vague phrase 'needs access'";

// Toast messages
const toastCopied = 'Copied';
const toastExportFailed = "Couldn't export. Try again.";
const toastImportSuccess = 'Imported {count} project(s)';
const toastDeleteConfirm = 'Are you sure you want to delete all data?';

// Haptic labels
const hapticSelection = 'selection';
const hapticLight = 'light';
const hapticMedium = 'medium';
const hapticSuccess = 'success';

// Empty state illustrations
const emptyStateTitle = 'No departures yet';
const emptyStateDescription =
    'Create your first project to check it against App Store and Google Play rules.';
const emptyStateButton = 'New project';

// SDK picker
const sdkPickerSearchPlaceholder = 'Search 17 SDKs';
const sdkPickerCategoryAll = 'All';
const sdkPickerCategoryAnalytics = 'Analytics';
const sdkPickerCategoryCrash = 'Crash';
const sdkPickerCategoryAuth = 'Auth';
const sdkPickerCategoryDatabase = 'Database';
const sdkPickerCategoryMessaging = 'Messaging';
const sdkPickerCategoryAds = 'Ads';
const sdkPickerCategoryPayments = 'Payments';
const sdkPickerCategoryMaps = 'Maps';

// Your data wizard
const yourDataIntro = 'What does your own code collect? Don\'t include SDKs — we already handled them.';
const yourDataStep1 = 'Step 1: Select data categories';
const yourDataStep2 = 'Step 2: Select data types';
const yourDataStep3 = 'Step 3: Configure each data type';
const yourDataProgress = 'Progress';
const yourDataSave = 'Save';
const yourDataNothingCollects = 'My code collects nothing';

// Permissions
const permissionsTitle = 'Permissions';
const permissionsAdd = 'Add permission';
const permissionsEmptyState = 'This app uses no permissions';
const permissionEditorTitle = 'Permission editor';
const permissionEditorFeature = 'What does the user do with it?';
const permissionEditorGenerated = 'Generated string';
const permissionEditorQuality = 'Quality meter';
const permissionEditorWeak = 'Weak';
const permissionEditorOkay = 'Okay';
const permissionEditorStrong = 'Strong';
const permissionEditorIssuesTooShort = 'Too short';
const permissionEditorIssuesNoFeature = "Doesn't mention the feature";
const permissionEditorIssuesVaguePhrase = "Contains vague phrase 'needs access'";

// Outputs tab
const outputsTabs = ['App Privacy', 'Data Safety', 'Manifest', 'Policy'];
const outputTabAppPrivacy = 0;
const outputTabDataSafety = 1;
const outputTabManifest = 2;
const outputTabPolicy = 3;

// Rejection decoder guidelines
const decoderGuidelinePrefix = 'Guideline ';

// Guidelines library
const guidelineCodePill = 'Code pill';
const guidelineTitle = 'Title';