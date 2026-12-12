import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ironpulse/core/database/hive_service.dart';
import 'package:ironpulse/core/routes/app_routes.dart';
import 'package:local_auth/local_auth.dart';

class AuthController with WidgetsBindingObserver {
  static const MethodChannel _deviceSettingsChannel = MethodChannel(
    'ironpulse/device_settings',
  );

  final LocalAuthentication _localAuth = LocalAuthentication();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController gymNameController = TextEditingController(
    text: 'IRON PULSE GYM',
  );
  final TextEditingController ownerNameController = TextEditingController();
  final TextEditingController monthlyRateController = TextEditingController(
    text: '1000',
  );

  final ValueNotifier<bool> hasDeviceLock = ValueNotifier<bool>(false);
  final ValueNotifier<bool> isLockEnabled = ValueNotifier<bool>(false);
  final ValueNotifier<bool> showUnlockRetry = ValueNotifier<bool>(false);
  final ValueNotifier<String> authStatus = ValueNotifier<String>(
    'Use your phone screen lock to unlock',
  );
  final ValueNotifier<bool> isAuthenticating = ValueNotifier<bool>(false);

  bool _isSetupInitialized = false;
  bool _openedLockSettings = false;
  bool _splashStarted = false;
  BuildContext? _setupContext;

  // Hive-il save cheytha gym name edukkanulla getter.
  String get gymName => HiveService.gymName;

  // Phone-il screen lock (PIN/pattern/fingerprint) set cheythittundo enn check cheyyan.
  static Future<bool> checkDeviceLock() async {
    try {
      return await LocalAuthentication().isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  // App open aakumpol onboarding, gym setup, lock screen, allenkil dashboard-il ethilekk pokanam enn decide cheyyan.
  static Future<String> checkInitialRoute() async {
    if (!HiveService.isOnboardingDone) {
      return AppRoutes.onboarding;
    }
    if (!HiveService.isRegistered) {
      return AppRoutes.gymSetup;
    }
    if (!HiveService.isLockEnabled) {
      return AppRoutes.dashboard;
    }
    final supported = await checkDeviceLock();
    return supported ? AppRoutes.splash : AppRoutes.dashboard;
  }

  // Splash screen thudangumpol 1 second splash kaanichittu onboarding, setup, unlock prompt, allenkil dashboard-ilekk pokan.
  Future<void> startSplashFlow(BuildContext context) async {
    if (_splashStarted) return;
    _splashStarted = true;

    await Future<void>.delayed(const Duration(seconds: 1));
    if (!context.mounted) return;

    if (!HiveService.isOnboardingDone) {
      Navigator.pushReplacementNamed(context, AppRoutes.onboarding);
      return;
    }

    if (!HiveService.isRegistered) {
      Navigator.pushReplacementNamed(context, AppRoutes.gymSetup);
      return;
    }

    if (!HiveService.isLockEnabled) {
      Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
      return;
    }

    final supported = await checkDeviceLock();
    if (!supported) {
      if (context.mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
      }
      return;
    }

    if (context.mounted) {
      await authenticateUser(context);
    }
  }

  // Setup screen thudangumpol lifecycle observer add cheythu device lock status check cheyyan.
  void initSetup(BuildContext context) {
    _setupContext = context;
    if (_isSetupInitialized) return;
    _isSetupInitialized = true;
    WidgetsBinding.instance.addObserver(this);
    refreshLockStatus();
  }

  // Device lock undo enn veendum check cheythu hasDeviceLock, isLockEnabled values update cheyyan.
  Future<void> refreshLockStatus() async {
    final supported = await checkDeviceLock();
    hasDeviceLock.value = supported;
    isLockEnabled.value = supported;
  }

  // Native MethodChannel vazhi phone-inte security/lock settings page open cheyyan.
  Future<void> openPhoneLockSettings() async {
    _openedLockSettings = true;
    try {
      await _deviceSettingsChannel.invokeMethod<void>('openLockSettings');
    } catch (_) {
      _openedLockSettings = false;
    }
  }

  // App background-il ninnu thirich varumpol (resumed) lock status veendum check cheyyan.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _handleAppResumed();
    }
  }

  // Lock settings open cheythu thirich vannappol lock set aayittundel setup save cheythu Splash unlock-ilekk pokan.
  Future<void> _handleAppResumed() async {
    if (!_openedLockSettings) {
      final supported = await checkDeviceLock();
      if (hasDeviceLock.value != supported) {
        hasDeviceLock.value = supported;
        isLockEnabled.value = supported;
      }
      return;
    }

    _openedLockSettings = false;
    await refreshLockStatus();
    if (!hasDeviceLock.value) return;

    await HiveService.saveGymSetup(
      gymName: _resolvedGymName,
      ownerName: _resolvedOwnerName,
      monthlyRate: _resolvedMonthlyRate,
      isLockEnabled: true,
    );

    final context = _setupContext;
    if (context != null && context.mounted) {
      _cleanupObserver();
      Navigator.pushReplacementNamed(context, AppRoutes.splash);
    }
  }

  // Text field-il ninnu clean aaya gym name edukkan (empty aanenkil default peru kodukkum).
  String get _resolvedGymName {
    final trimmed = gymNameController.text.trim();
    return trimmed.isEmpty ? 'IRON PULSE GYM' : trimmed;
  }

  // Text field-il ninnu clean aaya owner name edukkan (empty aanenkil 'Owner' fallback).
  String get _resolvedOwnerName {
    final trimmed = ownerNameController.text.trim();
    return trimmed.isEmpty ? 'Owner' : trimmed;
  }

  // Text field-il ninnu monthly fee amount double aayi edukkan (invalid aanenkil 1000.0).
  double get _resolvedMonthlyRate =>
      double.tryParse(monthlyRateController.text.trim()) ?? 1000.0;

  // Gym name field empty aano enn validate cheyyan.
  String? validateGymName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Gym name is required';
    }
    return null;
  }

  // Owner name field empty aano enn validate cheyyan.
  String? validateOwnerName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Owner name is required';
    }
    return null;
  }

  // Monthly rate valid positive number aano enn validate cheyyan.
  String? validateMonthlyRate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Monthly fee is required';
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed <= 0) {
      return 'Enter a valid monthly fee';
    }
    return null;
  }

  // App lock preference on/off cheythu Hive-il save cheyyan (SettingsScreen-ilum upayogikkam).
  Future<void> toggleAppLock(bool enable) async {
    isLockEnabled.value = enable;
    await HiveService.setLockEnabled(enable);
  }

  // Form validate cheythu essential setup details ellam Hive-il save cheythittu Dashboard-ilekk pokan.
  Future<void> saveSetupAndLaunch(BuildContext context) async {
    final isValid = formKey.currentState?.validate() ?? true;
    if (!isValid) return;

    final supported = hasDeviceLock.value || await checkDeviceLock();
    final lockEnabled =
        supported && (hasDeviceLock.value ? isLockEnabled.value : true);

    await HiveService.saveGymSetup(
      gymName: _resolvedGymName,
      ownerName: _resolvedOwnerName,
      monthlyRate: _resolvedMonthlyRate,
      isLockEnabled: lockEnabled,
    );

    _cleanupObserver();
    if (context.mounted) {
      Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
    }
  }

  // Splash-inte mukalil phone-inte fingerprint/PIN/pattern unlock dialog open cheythu verify aayal Dashboard-ilekk pokan.
  Future<void> authenticateUser(BuildContext context) async {
    if (isAuthenticating.value) return;
    isAuthenticating.value = true;
    showUnlockRetry.value = false;

    try {
      final isSupported = await checkDeviceLock();
      if (!isSupported) {
        if (context.mounted) {
          Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
        }
        return;
      }

      final authenticated = await _localAuth.authenticate(
        localizedReason: "Use your phone's screen lock to continue",
        biometricOnly: false,
      );

      if (authenticated) {
        if (context.mounted) {
          Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
        }
      } else {
        showUnlockRetry.value = true;
        authStatus.value = 'Unlock cancelled. Tap below to try again.';
      }
    } catch (_) {
      showUnlockRetry.value = true;
      authStatus.value = 'Unable to verify lock. Tap below to try again.';
    } finally {
      isAuthenticating.value = false;
    }
  }

  // Lifecycle observer remove cheythu memory leak ozhivakkan.
  void _cleanupObserver() {
    if (_isSetupInitialized) {
      WidgetsBinding.instance.removeObserver(this);
      _isSetupInitialized = false;
    }
  }

  // Controller close aakumpol ella controllers-um ValueNotifiers-um dispose cheyyan.
  void dispose() {
    _cleanupObserver();
    gymNameController.dispose();
    ownerNameController.dispose();
    monthlyRateController.dispose();
    hasDeviceLock.dispose();
    isLockEnabled.dispose();
    showUnlockRetry.dispose();
    authStatus.dispose();
    isAuthenticating.dispose();
  }
}
