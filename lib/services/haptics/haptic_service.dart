import 'package:flutter/services.dart';

enum HapticIntensity { light, medium, heavy, selection }

class HapticService {
  bool enabled;

  HapticService({this.enabled = true});

  Future<void> trigger(HapticIntensity intensity) async {
    if (!enabled) return;
    switch (intensity) {
      case HapticIntensity.light:
        await HapticFeedback.lightImpact();
      case HapticIntensity.medium:
        await HapticFeedback.mediumImpact();
      case HapticIntensity.heavy:
        await HapticFeedback.heavyImpact();
      case HapticIntensity.selection:
        await HapticFeedback.selectionClick();
    }
  }
}
