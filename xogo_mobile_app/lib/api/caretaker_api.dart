import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:uuid/uuid.dart';
import 'package:xogo_mobile_app/api/api_client.dart';
import 'package:xogo_mobile_app/api/models.dart';

/// The Caretaker's view of the API: their account, linked Players and tasks.
class CaretakerApi {
  CaretakerApi._();

  static final CaretakerApi instance = CaretakerApi._();

  /// Pushed notifications bump this, so open lists reload.
  final ValueNotifier<int> tasksChanged = ValueNotifier<int>(0);

  final ApiClient _api = ApiClient.instance;

  static const int _pageSize = 100;

  /// A five-minute ticket to show a headset on the same Wi-Fi before sending it
  /// commands. The headset asks the API whether this Caretaker is linked to the
  /// Player it is playing as.
  Future<String> createRemoteTicket() async {
    final response = await _api.post('/v1/caretaker/remote-tickets');
    return response['ticket'] as String;
  }

  Future<Account> getAccount() async {
    return Account.fromJson(await _api.get('/v1/account'));
  }

  /// Finishes sign-up. Safe to retry; needs a verified email.
  Future<void> createCaretakerAccount() async {
    await _api.post('/v1/accounts', {'role': 'caretaker'});
  }

  Future<void> deleteAccount() async {
    await _api.delete('/v1/account', {});
  }

  Future<List<LinkedPlayer>> listPlayers() async {
    final response = await _api.get('/v1/caretaker/players');
    return (response['players'] as List)
        .map((json) => LinkedPlayer.fromJson(json))
        .toList();
  }

  /// Asks to link with a Player by email. They approve it on their side.
  Future<void> requestPlayerLink(String email) async {
    await _api.post('/v1/caretaker/player-requests', {'email': email});
  }

  Future<void> unlinkPlayer(String playerId) async {
    await _api.delete('/v1/caretaker/players/${_seg(playerId)}');
  }

  /// A linked Player's sessions and finished levels, for the progress charts.
  Future<PlayerProgress> getPlayerProgress(String playerId) async {
    return PlayerProgress.fromJson(
        await _api.get('/v1/caretaker/players/${_seg(playerId)}/progress')
            as Map<String, dynamic>);
  }

  /// A Player's tasks, newest first. [done] picks finished or open ones.
  Future<List<CareTask>> listPlayerTasks(
    String playerId, {
    required bool done,
  }) async {
    final List<CareTask> tasks = [];
    String? cursor;
    do {
      final response = await _api.get(
        '/v1/caretaker/players/${_seg(playerId)}/tasks',
        query: {
          'status': done ? 'done' : 'open',
          'limit': '$_pageSize',
          if (cursor != null) 'cursor': cursor,
        },
      );
      tasks.addAll((response['tasks'] as List)
          .map((json) => CareTask.fromJson(json)));
      cursor = response['nextCursor'] as String?;
    } while (cursor != null);
    return tasks;
  }

  Future<void> createTask(
    String playerId, {
    required String category,
    required String text,
    String? details,
  }) async {
    await _api.post('/v1/caretaker/players/${_seg(playerId)}/tasks', {
      // The app picks the ID, so a retry can never make a second task.
      'taskId': const Uuid().v4(),
      'category': category,
      'text': text,
      if (details != null && details.isNotEmpty) 'details': details,
    });
  }

  Future<void> setTaskDone(CareTask task, bool done) async {
    await _api.post(
      '/v1/caretaker/players/${_seg(task.playerId)}/tasks/${_seg(task.taskId)}/'
      '${done ? 'done' : 'reopen'}',
      {'revision': task.revision},
    );
  }

  /// The API lets a Caretaker delete only the tasks they created.
  Future<void> deleteTask(CareTask task) async {
    await _api.delete(
      '/v1/caretaker/players/${_seg(task.playerId)}/tasks/${_seg(task.taskId)}',
      {'revision': task.revision},
    );
  }

  Future<Avatar?> setMyAvatarPhoto(Uint8List photo) {
    return _uploadAvatar('/v1/caretaker/avatar', photo);
  }

  Future<Avatar?> setPlayerAvatarPhoto(String playerId, Uint8List photo) {
    return _uploadAvatar('/v1/caretaker/players/${_seg(playerId)}/avatar', photo);
  }

  Future<Avatar?> _uploadAvatar(String path, Uint8List photo) async {
    final Uint8List shrunk = await compute(_shrinkAvatar, photo);
    final response = await _api.putBytes(path, shrunk, 'image/jpeg');
    return Avatar.fromJson(response['avatar']);
  }

  String _seg(String value) => Uri.encodeComponent(value);
}

/// The API only checks photos, so each app shrinks them first: EXIF orientation
/// applied, a centred square, 256x256, one JPEG encode at quality 50.
Uint8List _shrinkAvatar(Uint8List photo) {
  final img.Image? decoded = img.decodeImage(photo);
  if (decoded == null) {
    throw ApiException(400, 'invalid_image', 'That photo could not be read.');
  }
  final img.Image square =
      img.copyResizeCropSquare(img.bakeOrientation(decoded), size: 256);
  return img.encodeJpg(square, quality: 50);
}
