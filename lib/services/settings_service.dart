import 'package:flutter/material.dart';

/// Holds app-wide user preferences that multiple screens need to read,
/// e.g. ChatScreen (which owns the FlutterTts instance) and SettingsScreen
/// (which exposes the controls). Mirrors the ChatService singleton pattern.
class SettingsService {
  static final SettingsService instance = SettingsService._internal();

  SettingsService._internal();

  /// 0.1 (slow) .. 1.0 (fast) — passed straight to FlutterTts.setSpeechRate
  final ValueNotifier<double> speechRate = ValueNotifier<double>(0.5);

  /// Whether to play a short sound effect when the mic starts/stops listening.
  final ValueNotifier<bool> soundEffects = ValueNotifier<bool>(true);
}