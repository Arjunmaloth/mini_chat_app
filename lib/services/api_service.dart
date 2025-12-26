import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/message.dart';

class ApiService {

  /// ---- GET USERS (For Users List Tab) ----
  static Future<List<User>> fetchUsers() async {
    final res =
    await http.get(Uri.parse("https://dummyjson.com/comments?limit=10"));

    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      final comments = data["comments"] as List;

      return comments.map((c) {
        return User(
          id: c["user"]["id"],
          name: c["user"]["fullName"],
        );
      }).toList();
    } else {
      throw Exception("Failed to load users");
    }
  }

  /// ---- GET RECEIVER MESSAGES (Already You Had) ----
  static Future<List<Message>> fetchReceiverMessages() async {
    final response =
    await http.get(Uri.parse('https://dummyjson.com/comments?limit=10'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final comments = data['comments'] as List<dynamic>;

      return comments.map((c) {
        return Message(
          id: c['id'],
          content: c['body'],
          isSender: false,
          senderName: c['user']['fullName'],
        );
      }).toList();
    } else {
      throw Exception('Failed to load messages');
    }
  }
}
