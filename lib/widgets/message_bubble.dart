import 'package:flutter/material.dart';
import '../models/message.dart';
import '../models/user.dart';

class MessageBubble extends StatelessWidget {
  final Message message;
  final User user;

  const MessageBubble({super.key, required this.message, required this.user});

  @override
  Widget build(BuildContext context) {
    final bool isSender = message.isSender;

    /// Name Logic
    final String displayName =
    isSender ? user.name : (message.senderName ?? "Receiver");

    /// Avatar Initial
    final String avatarInitial =
    displayName.isNotEmpty ? displayName[0].toUpperCase() : "?";

    final Color bubbleColor = isSender ? Colors.blue : Colors.grey.shade300;
    final Color textColor = isSender ? Colors.white : Colors.black87;

    final radius = const Radius.circular(12);

    return Padding(
      padding: EdgeInsets.only(
        left: isSender ? 50 : 8,
        right: isSender ? 8 : 50,
        top: 6,
        bottom: 6,
      ),
      child: Column(
        crossAxisAlignment:
        isSender ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          /// RECEIVER NAME ABOVE BUBBLE (Only for Receiver)
          if (!isSender)
            Padding(
              padding: const EdgeInsets.only(left: 6, bottom: 2),
              child: Text(
                displayName,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),

          Row(
            mainAxisAlignment:
            isSender ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              /// Receiver Avatar
              if (!isSender)
                CircleAvatar(
                  backgroundColor: Colors.grey.shade700,
                  child: Text(
                    avatarInitial,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),

              const SizedBox(width: 8),

              /// Chat Bubble
              Flexible(
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                  decoration: BoxDecoration(
                    color: bubbleColor,
                    borderRadius: BorderRadius.only(
                      topLeft: radius,
                      topRight: radius,
                      bottomLeft: isSender ? radius : Radius.zero,
                      bottomRight: isSender ? Radius.zero : radius,
                    ),
                  ),
                  child: Text(
                    message.content,
                    style: TextStyle(color: textColor, fontSize: 15),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              /// Sender Avatar
              if (isSender)
                CircleAvatar(
                  backgroundColor: Colors.blue,
                  child: Text(
                    avatarInitial,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
