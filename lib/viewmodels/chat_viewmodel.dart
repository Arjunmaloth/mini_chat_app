import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/message.dart';
import '../services/api_service.dart';

class ChatViewModel extends ChangeNotifier {
  List<User> _users = [];
  final Map<int, List<Message>> _chatHistories = {};
  List<Message> _currentMessages = [];

  List<User> get users => _users;
  Map<int, List<Message>> get chatHistories => _chatHistories;
  List<Message> get currentMessages => _currentMessages;

  int? _activeUserId;
  int _userIdCounter = 1000;

  Future<void> loadUsersFromApi() async {
    _users = await ApiService.fetchUsers();
    notifyListeners();
  }

  void addUser(String name) {
    _userIdCounter++;

    final newUser = User(
      id: _userIdCounter,
      name: name,
    );

    _users = [..._users, newUser];
    notifyListeners();
  }

  void loadChatForUser(int userId) {
    _activeUserId = userId;
    _currentMessages = _chatHistories[userId] ?? [];
    notifyListeners();
  }

  void sendMessage(String content) {
    if (_activeUserId == null) return;

    final message = Message(
      id: DateTime.now().millisecondsSinceEpoch,
      content: content,
      isSender: true,
    );

    _currentMessages = [..._currentMessages, message];
    _chatHistories[_activeUserId!] = _currentMessages;
    notifyListeners();
  }

  Future<void> fetchReceiverMessage() async {
    if (_activeUserId == null) return;

    try {
      final messages = await ApiService.fetchReceiverMessages();
      if (messages.isNotEmpty) {
        messages.shuffle();
        final randomMsg = messages.first;

        _currentMessages = [..._currentMessages, randomMsg];
        _chatHistories[_activeUserId!] = _currentMessages;
        notifyListeners();
      }
    } catch (_) {}
  }
}
