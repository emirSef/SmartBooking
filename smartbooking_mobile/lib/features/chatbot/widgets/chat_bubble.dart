import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/chat_models.dart';

class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.message,
  });

  final ChatMessage message;

  static const double _assistantMaxWidthFactor = 0.78;
  static const double _userMaxWidthFactor = 0.75;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isFromUser;
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;

    final backgroundColor = isUser ? AppTheme.primaryBlue : Colors.white;
    final textColor = isUser ? Colors.white : AppTheme.textPrimary;
    final maxWidth = screenWidth * (isUser ? _userMaxWidthFactor : _assistantMaxWidthFactor);

    final borderRadius = BorderRadius.only(
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
      bottomLeft: Radius.circular(isUser ? 18 : 6),
      bottomRight: Radius.circular(isUser ? 6 : 18),
    );

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: borderRadius,
            border: isUser
                ? null
                : Border.all(
                    color: AppTheme.borderLight.withValues(alpha: 0.85),
                  ),
            boxShadow: isUser
                ? [
                    BoxShadow(
                      color: AppTheme.primaryBlue.withValues(alpha: 0.22),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withValues(alpha: 0.03),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isUser ? 15 : 16,
              vertical: isUser ? 11 : 12,
            ),
            child: Text(
              message.content,
              softWrap: true,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: textColor,
                height: isUser ? 1.45 : 1.5,
                fontSize: 15,
                letterSpacing: isUser ? 0.1 : 0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ChatTypingIndicator extends StatelessWidget {
  const ChatTypingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.sizeOf(context).width * 0.78;

    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppTheme.borderLight.withValues(alpha: 0.85),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.03),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
      ),
    );
  }
}
