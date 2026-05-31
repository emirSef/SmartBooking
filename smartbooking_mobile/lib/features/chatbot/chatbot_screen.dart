import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_ui.dart';
import 'providers/chat_provider.dart';
import 'widgets/chat_bubble.dart';
import 'widgets/chat_input_bar.dart';

class ChatbotScreen extends ConsumerStatefulWidget {
  const ChatbotScreen({super.key});

  @override
  ConsumerState<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends ConsumerState<ChatbotScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(chatProvider.notifier).initializeSession());
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool instant = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) {
        return;
      }

      const target = 0.0;
      if (instant) {
        _scrollController.jumpTo(target);
        return;
      }

      _scrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  bool _isFreshGreetingChat(ChatState next, ChatState? previous) {
    if (next.messages.length != 1) {
      return false;
    }

    final onlyMessage = next.messages.first;
    if (!onlyMessage.isLocal || onlyMessage.isFromUser) {
      return false;
    }

    return previous == null ||
        previous.messages.length != 1 ||
        previous.sessionId != next.sessionId;
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text;
    if (text.trim().isEmpty) {
      return;
    }

    _messageController.clear();
    await ref.read(chatProvider.notifier).sendMessage(text);
    _scrollToBottom();
  }

  Future<void> _startNewChat() async {
    await ref.read(chatProvider.notifier).startNewChat();
    _scrollToBottom(instant: true);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ChatState>(chatProvider, (previous, next) {
      if (_isFreshGreetingChat(next, previous)) {
        _scrollToBottom(instant: true);
      } else if (next.messages.length != (previous?.messages.length ?? 0) ||
          next.isSending != (previous?.isSending ?? false)) {
        _scrollToBottom();
      }

      if (next.errorMessage != null && next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            behavior: SnackBarBehavior.floating,
          ),
        );
        ref.read(chatProvider.notifier).clearError();
      }
    });

    final state = ref.watch(chatProvider);

    return Scaffold(
      backgroundColor: AppTheme.surface,
      resizeToAvoidBottomInset: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SafeArea(
            bottom: false,
            child: _ChatHeader(
              onNewChat: state.isLoadingSession || state.isStartingNewChat ? null : _startNewChat,
            ),
          ),
          Expanded(
            child: _ChatBody(
              state: state,
              scrollController: _scrollController,
              onRetry: () => ref.read(chatProvider.notifier).initializeSession(),
            ),
          ),
          ChatInputBar(
            controller: _messageController,
            enabled: state.canSend,
            isSending: state.isSending,
            onSend: _sendMessage,
          ),
        ],
      ),
    );
  }
}

class _ChatHeader extends StatelessWidget {
  const _ChatHeader({
    required this.onNewChat,
  });

  final VoidCallback? onNewChat;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 16, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Assistant',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Ask about services, bookings, repairs or payments.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                        height: 1.35,
                      ),
                ),
              ],
            ),
          ),
          if (onNewChat != null) ...[
            const SizedBox(width: 12),
            _NewChatButton(onPressed: onNewChat!),
          ],
        ],
      ),
    );
  }
}

class _NewChatButton extends StatelessWidget {
  const _NewChatButton({
    required this.onPressed,
  });

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.controlRadius),
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryBlue.withValues(alpha: 0.1),
                AppTheme.accentPurple.withValues(alpha: 0.1),
              ],
            ),
            border: Border.all(
              color: AppTheme.primaryBlue.withValues(alpha: 0.18),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => AppTheme.brandGradient.createShader(bounds),
                  child: const Icon(
                    Icons.add_comment_outlined,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 6),
                ShaderMask(
                  shaderCallback: (bounds) => AppTheme.brandGradient.createShader(bounds),
                  child: Text(
                    'New Chat',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatBody extends StatelessWidget {
  const _ChatBody({
    required this.state,
    required this.scrollController,
    required this.onRetry,
  });

  final ChatState state;
  final ScrollController scrollController;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (state.isLoadingSession && state.messages.isEmpty) {
      return const AppLoadingState();
    }

    if (state.errorMessage != null && state.sessionId == null) {
      return AppErrorState(message: state.errorMessage!, onRetry: onRetry);
    }

    final itemCount = state.messages.length + (state.isSending ? 1 : 0);

    return ListView.builder(
      controller: scrollController,
      reverse: true,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (state.isSending && index == 0) {
          return const Padding(
            padding: EdgeInsets.only(top: 14),
            child: ChatTypingIndicator(),
          );
        }

        final messageIndex = state.messages.length - 1 - (state.isSending ? index - 1 : index);

        return Padding(
          padding: const EdgeInsets.only(top: 14),
          child: ChatBubble(message: state.messages[messageIndex]),
        );
      },
    );
  }
}
