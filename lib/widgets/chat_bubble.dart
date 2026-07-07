import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../theme/app_theme.dart';

/// A single chat bubble, styled differently for user vs. assistant
/// messages, with a tappable card style when [message.type] references a
/// guide/procedure.
class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback? onTapReference;

  const ChatBubble({super.key, required this.message, this.onTapReference});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final isReference = message.type == ChatMessageType.procedure ||
        message.type == ChatMessageType.guide;

    final bubbleColor = isUser
        ? AppTheme.primaryBlue
        : (isReference ? Colors.white : Colors.grey.shade200);
    final textColor = isUser ? Colors.white : Colors.black87;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        child: Material(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 18),
          ),
          elevation: isReference ? 2 : 0,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: isReference ? onTapReference : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: isReference
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.medical_information_rounded, color: AppTheme.primaryBlue),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            message.text,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    )
                  : Text(message.text, style: TextStyle(color: textColor, fontSize: 15.5)),
            ),
          ),
        ),
      ),
    );
  }
}
