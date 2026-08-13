import 'package:flutter/material.dart';
import '../models/models.dart';
import 'mock_data_service.dart';

class ChatSession {
  final String id;
  final String title;
  final List<ChatMessage> messages;
  final DateTime lastUpdated;

  ChatSession({
    required this.id,
    required this.title,
    required this.messages,
    required this.lastUpdated,
  });

  ChatSession copyWith({
    String? title,
    List<ChatMessage>? messages,
    DateTime? lastUpdated,
  }) {
    return ChatSession(
      id: id,
      title: title ?? this.title,
      messages: messages ?? this.messages,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

class ChatService {
  static final ChatService instance = ChatService._internal();

  /// Language is now used internally for detection only.
  /// The UI no longer exposes a manual language switcher.
  final ValueNotifier<AppLanguage> languageNotifier =
      ValueNotifier<AppLanguage>(AppLanguage.english);

  final ValueNotifier<List<ChatSession>> sessionsNotifier =
      ValueNotifier<List<ChatSession>>([]);
  final ValueNotifier<ChatSession?> activeSessionNotifier =
      ValueNotifier<ChatSession?>(null);

  ChatService._internal() {
    startNewSession();
  }

  void startNewSession() {
    final welcomeText = MockDataService.getWelcomeMessage();
    final newSession = ChatSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'New Chat',
      messages: [
        ChatMessage(
          id: 'welcome-${DateTime.now().millisecondsSinceEpoch}',
          text: welcomeText,
          isUser: false,
          timestamp: DateTime.now(),
        )
      ],
      lastUpdated: DateTime.now(),
    );

    sessionsNotifier.value = [newSession, ...sessionsNotifier.value];
    activeSessionNotifier.value = newSession;
  }

  void addMessageToActiveSession(String text, bool isUser) {
    final active = activeSessionNotifier.value;
    if (active == null) return;

    final newMessage = ChatMessage(
      id: '${DateTime.now().millisecondsSinceEpoch}${isUser ? '-user' : '-ai'}',
      text: text,
      isUser: isUser,
      timestamp: DateTime.now(),
    );

    final updatedMessages = List<ChatMessage>.from(active.messages)
      ..add(newMessage);

    // Auto-title from first user message
    String updatedTitle = active.title;
    if (isUser && active.messages.where((m) => m.isUser).isEmpty) {
      updatedTitle =
          text.length > 28 ? '${text.substring(0, 25)}...' : text;
    }

    final updatedSession = active.copyWith(
      title: updatedTitle,
      messages: updatedMessages,
      lastUpdated: DateTime.now(),
    );

    activeSessionNotifier.value = updatedSession;
    sessionsNotifier.value = sessionsNotifier.value
        .map((s) => s.id == active.id ? updatedSession : s)
        .toList();
  }

  void removeLastMessageFromActiveSession() {
    final active = activeSessionNotifier.value;
    if (active == null || active.messages.isEmpty) return;

    final updatedMessages = List<ChatMessage>.from(active.messages);
    if (updatedMessages.isNotEmpty && !updatedMessages.last.isUser) {
      updatedMessages.removeLast();
    }
    final updatedSession = active.copyWith(
      messages: updatedMessages,
      lastUpdated: DateTime.now(),
    );

    activeSessionNotifier.value = updatedSession;
    sessionsNotifier.value = sessionsNotifier.value
        .map((s) => s.id == active.id ? updatedSession : s)
        .toList();
  }

  void selectSession(String id) {
    ChatSession? session;
    for (final s in sessionsNotifier.value) {
      if (s.id == id) {
        session = s;
        break;
      }
    }
    if (session == null) return; // stale id, e.g. session already deleted elsewhere
    activeSessionNotifier.value = session;
  }

  void deleteSession(String id) {
    final filtered =
        sessionsNotifier.value.where((s) => s.id != id).toList();
    sessionsNotifier.value = filtered;

    if (activeSessionNotifier.value?.id == id) {
      if (filtered.isNotEmpty) {
        activeSessionNotifier.value = filtered.first;
      } else {
        startNewSession();
      }
    }
  }

  void clearAllSessions() {
    sessionsNotifier.value = [];
    startNewSession();
  }
}
