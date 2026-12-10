import 'package:flutter/services.dart';

// Light haptic for chip/toggle changes, copy, and card press.
void HapticLight() {
  try {
    HapticFeedback.lightImpact();
  } catch (_) {
    // Haptics not available, silently ignore
  }
}

// Selection haptic for chip/toggle changes.
void HapticSelection() {
  try {
    HapticFeedback.selectionClick();
  } catch (_) {
    // Haptics not available, silently ignore
  }
}

// Medium haptic for stamp entry.
void HapticMedium() {
  try {
    HapticFeedback.mediumImpact();
  } catch (_) {
    // Haptics not available, silently ignore
  }
}

// Success haptic (= heavyImpact) when readiness first crosses 85.
void HapticSuccess() {
  try {
    HapticFeedback.heavyImpact();
  } catch (_) {
    // Haptics not available, silently ignore
  }
}