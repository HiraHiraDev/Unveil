import 'package:flutter/material.dart';

import 'features/complete/challenge_complete_screen.dart';
import 'features/path/path_screen.dart';
import 'features/planner/day_planner_screen.dart';
import 'features/reveal/reveal_screen.dart';
import 'features/setup/create_challenge_screen.dart';
import 'features/settings/settings_screen.dart';

/// Every push in the app, in one place.
///
/// Without this the home screen has to import every screen it can reach, so
/// adding a screen means editing the home screen. Here the dependency points
/// one way: screens know about navigation, navigation knows about screens.
///
/// Deliberately not `go_router`: with seven screens and no deep links it would
/// be a dependency without a return. Revisit if deep links, web URLs or
/// restorable navigation ever land.
abstract final class AppRoutes {
  static Future<void> openPlanner(
    BuildContext context,
    String challengeId,
    DateTime date,
  ) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            DayPlannerScreen(challengeId: challengeId, date: date),
      ),
    );
  }

  /// Opens any challenge as a path — running or archived. The screen works out
  /// from the challenge itself whether it is still editable.
  static Future<void> openChallenge(BuildContext context, String challengeId) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PathScreen(challengeId: challengeId),
      ),
    );
  }

  static Future<void> openNewChallenge(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CreateChallengeScreen()),
    );
  }

  /// The unveil moment. Reached from the home tile that signals it, since the
  /// home screen now sits in front of it (ADR-0009).
  static Future<void> openReveal(BuildContext context, String challengeId) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RevealScreen(challengeId: challengeId),
      ),
    );
  }

  static Future<void> openChallengeSummary(
    BuildContext context,
    String challengeId,
  ) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChallengeCompleteScreen(challengeId: challengeId),
      ),
    );
  }

  static Future<void> openSettings(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
    );
  }
}
