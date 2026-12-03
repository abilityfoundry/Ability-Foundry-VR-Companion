/// An account's picture: a built-in one by number, its own photo, or neither.
class Avatar {
  const Avatar({this.preset, this.photoUrl});

  /// Built-in picture 1-5.
  final int? preset;

  /// A photo's path on the API. Fetching it needs the same sign-in as any request.
  final String? photoUrl;

  static Avatar? fromJson(dynamic json) {
    if (json is! Map) {
      return null;
    }
    if (json['kind'] == 'preset') {
      return Avatar(preset: json['preset'] as int?);
    }
    if (json['kind'] == 'photo') {
      return Avatar(photoUrl: json['url'] as String?);
    }
    return null;
  }
}

/// The signed-in person's account.
class Account {
  const Account({
    required this.accountId,
    required this.role,
    this.email,
    this.displayName,
    this.avatar,
  });

  final String accountId;
  final String role;
  final String? email;
  final String? displayName;
  final Avatar? avatar;

  bool get isCaretaker => role == 'caretaker';

  factory Account.fromJson(Map<String, dynamic> json) {
    return Account(
      accountId: json['accountId'] as String,
      role: json['role'] as String,
      email: json['email'] as String?,
      displayName: json['displayName'] as String?,
      avatar: Avatar.fromJson(json['avatar']),
    );
  }
}

/// A Player the Caretaker is linked to.
class LinkedPlayer {
  const LinkedPlayer({
    required this.playerId,
    this.email,
    this.displayName,
    this.avatar,
    this.lastSeenAt,
    this.lastPlatform,
    this.lastGame,
  });

  final String playerId;
  final String? email;
  final String? displayName;
  final Avatar? avatar;
  final String? lastSeenAt;
  final String? lastPlatform;
  final String? lastGame;

  /// What to call this Player: their name, then their email.
  String get label {
    final String? name = displayName;
    if (name != null && name.isNotEmpty) {
      return name;
    }
    return email ?? 'Player';
  }

  factory LinkedPlayer.fromJson(Map<String, dynamic> json) {
    return LinkedPlayer(
      playerId: json['playerId'] as String,
      email: json['email'] as String?,
      displayName: json['displayName'] as String?,
      avatar: Avatar.fromJson(json['avatar']),
      lastSeenAt: json['lastSeenAt'] as String?,
      lastPlatform: json['lastPlatform'] as String?,
      lastGame: json['lastGame'] as String?,
    );
  }
}

/// The categories the API accepts, as it spells them and as the app shows them.
const Map<String, String> taskCategories = {
  'food_and_drink': 'Food and Drink',
  'personal_care': 'Personal Care',
  'other': 'Other',
};

/// A request from a Player, or a task a Caretaker set for them.
class CareTask {
  const CareTask({
    required this.taskId,
    required this.playerId,
    required this.category,
    required this.text,
    required this.isDone,
    required this.revision,
    required this.createdByMe,
    this.details,
    this.playerDisplayName,
  });

  final String taskId;
  final String playerId;
  final String category;
  final String text;
  final String? details;
  final bool isDone;

  /// Sent back with done, reopen and delete, so a late retry can't undo a newer change.
  final int revision;
  final bool createdByMe;
  final String? playerDisplayName;

  factory CareTask.fromJson(Map<String, dynamic> json) {
    return CareTask(
      taskId: json['taskId'] as String,
      playerId: json['playerId'] as String,
      category: json['category'] as String,
      text: json['text'] as String,
      details: json['details'] as String?,
      isDone: json['status'] == 'done',
      revision: json['revision'] as int,
      createdByMe: json['createdByMe'] as bool? ?? false,
      playerDisplayName: json['playerDisplayName'] as String?,
    );
  }
}
