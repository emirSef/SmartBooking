import 'package:flutter/material.dart';

/// App-wide messenger key so non-widget layers (e.g. the API client) can show
/// SnackBars without a local BuildContext. Wired into `MaterialApp.router`.
final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

/// Shows a friendly, app-wide message. Safe to call from anywhere.
void showGlobalMessage(String message, {bool isError = false}) {
  final messenger = rootScaffoldMessengerKey.currentState;
  if (messenger == null) {
    return;
  }
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? const Color(0xFFDC2626) : const Color(0xFF047857),
      ),
    );
}
