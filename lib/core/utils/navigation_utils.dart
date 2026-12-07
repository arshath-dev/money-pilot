import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NavigationUtils {
  /// Safely pops the current route if possible.
  /// If the stack is empty (e.g. opened via deep link or context.go root replacement),
  /// it navigates to the specified fallback route instead of closing the app.
  static void safePopOrGo(BuildContext context, String fallbackRoute) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(fallbackRoute);
    }
  }
}
