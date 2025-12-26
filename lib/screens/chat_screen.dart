import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../models/message.dart';
import '../viewmodels/chat_viewmodel.dart';

class ChatScreen extends StatefulWidget {
  final User user;
  const ChatScreen({super.key, required this.user});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  void _sendMessage() {
    final vm = context.read<ChatViewModel>();
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    vm.sendMessage(text);
    _controller.clear();
    vm.fetchReceiverMessage();

    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 60,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chatVM = context.watch<ChatViewModel>();
    final messages = chatVM.currentMessages;

    return Scaffold(
      appBar: AppBar(title: Text(widget.user.name)),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: messages.length,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              itemBuilder: (_, index) {
                final msg = messages[index];
                return MessageBubble(message: msg, user: widget.user);
              },
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Type a message',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    minLines: 1,
                    maxLines: 4,
                  ),
                ),
                IconButton(icon: const Icon(Icons.send), onPressed: _sendMessage),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MessageBubble extends StatelessWidget {
  final Message message;
  final User user;

  const MessageBubble({super.key, required this.message, required this.user});

  @override
  Widget build(BuildContext context) {
    final isSender = message.isSender;
    final avatarInitial = isSender ? user.initial : 'R';
    final bgColor = isSender ? Colors.blue : Colors.grey.shade300;
    final textColor = isSender ? Colors.white : Colors.black87;
    final radius = Radius.circular(12);

    return Padding(
      padding: EdgeInsets.only(
        left: isSender ? 50 : 8,
        right: isSender ? 8 : 50,
        top: 4,
        bottom: 4,
      ),
      child: Row(
        mainAxisAlignment: isSender ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (!isSender) CircleAvatar(backgroundColor: Colors.grey, child: Text(avatarInitial)),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.only(
                  topLeft: radius,
                  topRight: radius,
                  bottomLeft: isSender ? radius : Radius.zero,
                  bottomRight: isSender ? Radius.zero : radius,
                ),
              ),
              child: Text(message.content, style: TextStyle(color: textColor)),
            ),
          ),
          const SizedBox(width: 8),
          if (isSender) CircleAvatar(backgroundColor: Colors.blue, child: Text(avatarInitial, style: const TextStyle(color: Colors.white))),
        ],
      ),
    );
  }
}
