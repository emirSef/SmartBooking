import 'package:flutter/foundation.dart';

class ChatSession {
  const ChatSession({
    required this.id,
    required this.isActive,
    this.startedAt,
    this.messageCount = 0,
  });

  factory ChatSession.fromJson(Map<String, dynamic> json) {
    return ChatSession(
      id: _readString(json, const ['id', 'Id']),
      isActive: json['isActive'] == true || json['IsActive'] == true,
      startedAt: _parseDateTime(json['startedAt'] ?? json['StartedAt']),
      messageCount: _toInt(json['messageCount'] ?? json['MessageCount']),
    );
  }

  final String id;
  final bool isActive;
  final DateTime? startedAt;
  final int messageCount;
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.isFromUser,
    required this.content,
    required this.createdAt,
    this.isLocal = false,
    this.isPending = false,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: _readString(json, const ['id', 'Id'], fallback: _generateLocalId()),
      isFromUser: _parseIsFromUser(json),
      content: _readString(json, const ['content', 'Content', 'message', 'Message']),
      createdAt: _parseDateTime(json['createdAt'] ?? json['CreatedAt']) ?? DateTime.now(),
    );
  }

  factory ChatMessage.localGreeting() {
    return ChatMessage(
      id: 'local-greeting',
      isFromUser: false,
      content: ChatConstants.greetingText,
      createdAt: DateTime.now(),
      isLocal: true,
    );
  }

  factory ChatMessage.pendingUser(String content) {
    return ChatMessage(
      id: 'pending-${DateTime.now().microsecondsSinceEpoch}',
      isFromUser: true,
      content: content,
      createdAt: DateTime.now(),
      isPending: true,
    );
  }

  final String id;
  final bool isFromUser;
  final String content;
  final DateTime createdAt;
  final bool isLocal;
  final bool isPending;

  ChatMessage copyWith({
    String? id,
    bool? isFromUser,
    String? content,
    DateTime? createdAt,
    bool? isLocal,
    bool? isPending,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      isFromUser: isFromUser ?? this.isFromUser,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      isLocal: isLocal ?? this.isLocal,
      isPending: isPending ?? this.isPending,
    );
  }
}

class ChatConstants {
  ChatConstants._();

  static const greetingText =
      'Hi! I can help you choose a service, book an appointment, or answer questions about repairs.';
}

class SendMessageResult {
  const SendMessageResult({
    required this.userMessage,
    required this.assistantMessage,
  });

  final ChatMessage userMessage;
  final ChatMessage assistantMessage;
}

List<Map<String, dynamic>> extractChatSessionJsonMaps(Object? data) {
  if (data == null) {
    return const [];
  }

  if (data is List) {
    return data.whereType<Map>().map(Map<String, dynamic>.from).toList();
  }

  if (data is Map) {
    final map = Map<String, dynamic>.from(data);

    for (final key in const ['items', 'Items', 'data', 'Data']) {
      final value = map[key];
      if (value is List) {
        return value.whereType<Map>().map(Map<String, dynamic>.from).toList();
      }
    }

    final result = map['result'] ?? map['Result'];
    if (result != null) {
      return extractChatSessionJsonMaps(result);
    }
  }

  return const [];
}

List<Map<String, dynamic>> extractChatMessageJsonMaps(Object? data) {
  if (data == null) {
    return const [];
  }

  if (data is List) {
    return data.whereType<Map>().map(Map<String, dynamic>.from).toList();
  }

  if (data is Map) {
    final map = Map<String, dynamic>.from(data);

    for (final key in const [
      'items',
      'Items',
      'messages',
      'Messages',
      'data',
      'Data',
    ]) {
      final value = map[key];
      if (value is List) {
        return value.whereType<Map>().map(Map<String, dynamic>.from).toList();
      }
    }

    final userMessage = map['userMessage'] ?? map['UserMessage'];
    final assistantMessage = map['assistantMessage'] ?? map['AssistantMessage'];
    if (userMessage is Map && assistantMessage is Map) {
      return [
        Map<String, dynamic>.from(userMessage),
        Map<String, dynamic>.from(assistantMessage),
      ];
    }
  }

  return const [];
}

List<ChatSession> parseChatSessions(Object? data) {
  final maps = extractChatSessionJsonMaps(data);
  final sessions = <ChatSession>[];

  for (final json in maps) {
    try {
      final session = ChatSession.fromJson(json);
      if (session.id.isNotEmpty) {
        sessions.add(session);
      }
    } catch (error, stackTrace) {
      debugPrint('[ChatAPI] Skipped invalid session: $error');
      debugPrint('[ChatAPI] $stackTrace');
    }
  }

  return sessions;
}

List<ChatMessage> parseChatMessages(Object? data) {
  final maps = extractChatMessageJsonMaps(data);
  final messages = <ChatMessage>[];

  for (final json in maps) {
    try {
      final message = ChatMessage.fromJson(json);
      if (message.content.trim().isNotEmpty) {
        messages.add(message);
      }
    } catch (error, stackTrace) {
      debugPrint('[ChatAPI] Skipped invalid message: $error');
      debugPrint('[ChatAPI] $stackTrace');
    }
  }

  messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
  return messages;
}

SendMessageResult? parseSendMessageResponse(Object? data) {
  if (data is! Map) {
    return null;
  }

  final map = Map<String, dynamic>.from(data);
  final userJson = map['userMessage'] ?? map['UserMessage'];
  final assistantJson = map['assistantMessage'] ?? map['AssistantMessage'];

  if (userJson is! Map || assistantJson is! Map) {
    return null;
  }

  return SendMessageResult(
    userMessage: ChatMessage.fromJson(Map<String, dynamic>.from(userJson)),
    assistantMessage: ChatMessage.fromJson(Map<String, dynamic>.from(assistantJson)),
  );
}

String describeChatResponseShape(Object? data) {
  if (data == null) {
    return 'null';
  }
  if (data is List) {
    return 'List(length=${data.length})';
  }
  if (data is Map) {
    final keys = Map<String, dynamic>.from(data).keys.take(8).join(', ');
    return 'Map(keys=[$keys])';
  }
  return data.runtimeType.toString();
}

bool _parseIsFromUser(Map<String, dynamic> json) {
  final direct = json['isFromUser'] ?? json['IsFromUser'];
  if (direct is bool) {
    return direct;
  }

  final role = (json['role'] ?? json['Role'] ?? json['sender'] ?? json['Sender'])?.toString().toLowerCase();
  if (role != null) {
    if (role == 'user' || role == 'customer') {
      return true;
    }
    if (role == 'assistant' || role == 'system') {
      return false;
    }
  }

  return false;
}

String _readString(
  Map<String, dynamic> json,
  List<String> keys, {
  String fallback = '',
}) {
  for (final key in keys) {
    final value = json[key];
    if (value != null) {
      final text = value.toString().trim();
      if (text.isNotEmpty) {
        return text;
      }
    }
  }
  return fallback;
}

int _toInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.round();
  }
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

DateTime? _parseDateTime(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is DateTime) {
    return value;
  }
  return DateTime.tryParse(value.toString());
}

String _generateLocalId() {
  return 'local-${DateTime.now().microsecondsSinceEpoch}';
}
