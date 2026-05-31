import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../data/chat_repository.dart';
import '../models/chat_models.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(ref.watch(apiClientProvider));
});

class ChatState {
  const ChatState({
    this.sessionId,
    this.messages = const [],
    this.isLoadingSession = false,
    this.isSending = false,
    this.isStartingNewChat = false,
    this.errorMessage,
  });

  final String? sessionId;
  final List<ChatMessage> messages;
  final bool isLoadingSession;
  final bool isSending;
  final bool isStartingNewChat;
  final String? errorMessage;

  bool get canSend =>
      sessionId != null && !isLoadingSession && !isSending && !isStartingNewChat;

  ChatState copyWith({
    String? sessionId,
    List<ChatMessage>? messages,
    bool? isLoadingSession,
    bool? isSending,
    bool? isStartingNewChat,
    String? errorMessage,
    bool clearError = false,
    bool clearSession = false,
  }) {
    return ChatState(
      sessionId: clearSession ? null : (sessionId ?? this.sessionId),
      messages: messages ?? this.messages,
      isLoadingSession: isLoadingSession ?? this.isLoadingSession,
      isSending: isSending ?? this.isSending,
      isStartingNewChat: isStartingNewChat ?? this.isStartingNewChat,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  ChatNotifier(this._repository) : super(const ChatState());

  final ChatRepository _repository;

  Future<void> initializeSession() async {
    if (state.isLoadingSession) {
      return;
    }

    state = state.copyWith(isLoadingSession: true, clearError: true);

    try {
      final activeSession = await _repository.getLatestActiveSession();

      if (activeSession != null) {
        final messages = await _repository.getMessages(activeSession.id);
        state = state.copyWith(
          sessionId: activeSession.id,
          messages: _withGreetingIfEmpty(messages),
          isLoadingSession: false,
        );
        return;
      }

      await _createFreshSession();
    } on ApiException catch (error) {
      state = state.copyWith(
        isLoadingSession: false,
        errorMessage: error.message,
      );
    } catch (error) {
      state = state.copyWith(
        isLoadingSession: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> startNewChat() async {
    if (state.isStartingNewChat || state.isLoadingSession) {
      return;
    }

    state = state.copyWith(isStartingNewChat: true, clearError: true);

    try {
      final currentSessionId = state.sessionId;
      if (currentSessionId != null) {
        await _repository.closeSession(currentSessionId);
      }

      await _createFreshSession(isStartingNewChat: true);
    } on ApiException catch (error) {
      state = state.copyWith(
        isStartingNewChat: false,
        errorMessage: error.message,
      );
    } catch (error) {
      state = state.copyWith(
        isStartingNewChat: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || !state.canSend) {
      return;
    }

    final sessionId = state.sessionId!;
    final pendingMessage = ChatMessage.pendingUser(trimmed);

    state = state.copyWith(
      isSending: true,
      clearError: true,
      messages: [...state.messages, pendingMessage],
    );

    try {
      final result = await _repository.sendMessage(sessionId, trimmed);

      final withoutPending = state.messages.where((message) => !message.isPending).toList();
      final updatedMessages = [
        ...withoutPending,
        result.userMessage,
        result.assistantMessage,
      ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));

      state = state.copyWith(
        messages: updatedMessages,
        isSending: false,
      );
    } on ApiException catch (error) {
      final withoutPending = state.messages.where((message) => !message.isPending).toList();
      state = state.copyWith(
        messages: withoutPending,
        isSending: false,
        errorMessage: error.message,
      );
    } catch (error) {
      final withoutPending = state.messages.where((message) => !message.isPending).toList();
      state = state.copyWith(
        messages: withoutPending,
        isSending: false,
        errorMessage: error.toString(),
      );
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  Future<void> _createFreshSession({bool isStartingNewChat = false}) async {
    final session = await _repository.createSession();

    state = state.copyWith(
      sessionId: session.id,
      messages: [ChatMessage.localGreeting()],
      isLoadingSession: false,
      isStartingNewChat: false,
    );
  }

  List<ChatMessage> _withGreetingIfEmpty(List<ChatMessage> messages) {
    if (messages.isEmpty) {
      return [ChatMessage.localGreeting()];
    }
    return messages;
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier(ref.watch(chatRepositoryProvider));
});
