import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider with ChangeNotifier {
  static const String _keyTone = 'assistantTone';

  String _tone = 'Friendly';
  String get tone => _tone;

  SettingsProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _tone = prefs.getString(_keyTone) ?? 'Friendly';
    notifyListeners();
  }

  Future<void> setTone(String tone) async {
    if (_tone == tone) return;
    _tone = tone;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyTone, tone);
  }

  /// TTS parameters per tone.
  /// Returns {pitch, rate} to apply to FlutterTts.
  Map<String, double> get ttsParams {
    switch (_tone) {
      case 'Professional':
        return {'pitch': 1.10, 'rate': 0.85};
      case 'Casual':
        return {'pitch': 1.30, 'rate': 0.95};
      case 'Enthusiastic':
        return {'pitch': 1.50, 'rate': 1.05};
      case 'Friendly':
      default:
        return {'pitch': 1.35, 'rate': 0.90};
    }
  }
}
