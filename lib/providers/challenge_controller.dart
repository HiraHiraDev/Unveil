import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/challenge_repository.dart';
import '../data/database.dart';
import 'history_providers.dart';
import 'repositories.dart';

/// Every write the UI can make, in one place.
///
/// Screens do not call repositories directly. Not for tidiness: several of
/// these operations already touch more than one thing — finishing a challenge
/// also has to drop it from the history cache — and once notifications land,
/// completing will have to cancel scheduled ones and pausing will have to move
/// the return alarm. That belongs here rather than inside a widget.
///
/// Reads go the other way, through providers. The rule for `features/` is:
/// watch a provider, call the controller, nothing else.
class ChallengeController {
  const ChallengeController(this._ref);

  final Ref _ref;

  ChallengeRepository get _repo => _ref.read(challengeRepositoryProvider);

  /// Completion state lives in the database, so there is nothing to keep in
  /// sync client-side — the streams push the change back to the UI.
  Future<void> toggleCompletion({
    required String challengeId,
    required String activityId,
    required DateTime date,
    required bool isCompleted,
  }) {
    return _repo.setCompletion(
      challengeId: challengeId,
      activityId: activityId,
      date: date,
      isCompleted: isCompleted,
    );
  }

  /// Records a watched reveal. Never moves backwards — see the repository.
  Future<void> markRevealsSeen(String challengeId, int slotIndex) =>
      _repo.markRevealsSeen(challengeId, slotIndex);

  Future<void> pause(String challengeId, DateTime from) =>
      _repo.pause(challengeId, from);

  Future<void> resume(String challengeId, DateTime on) =>
      _repo.resume(challengeId, on);

  Future<void> complete(String challengeId) =>
      _finish(challengeId, ChallengeStatus.completed);

  Future<void> abandon(String challengeId) =>
      _finish(challengeId, ChallengeStatus.abandoned);

  /// Both endings do the same two things; keeping them together means the
  /// history list cannot go stale because one caller forgot to refresh it.
  Future<void> _finish(String challengeId, ChallengeStatus status) async {
    await _repo.setStatus(challengeId, status);
    _ref.invalidate(historyProvider);
  }
}

final challengeControllerProvider =
    Provider<ChallengeController>(ChallengeController.new);

/// Settings writes, kept separate because they are device-wide rather than
/// tied to a challenge.
class AppSettingsController {
  const AppSettingsController(this._ref);

  final Ref _ref;

  Future<void> setNotificationsEnabled(bool enabled) => _ref
      .read(appStateRepositoryProvider)
      .setNotificationsEnabled(enabled);

  Future<void> setNotificationTime({required int hour, required int minute}) =>
      _ref
          .read(appStateRepositoryProvider)
          .setNotificationTime(hour: hour, minute: minute);
}

final appSettingsControllerProvider =
    Provider<AppSettingsController>(AppSettingsController.new);
