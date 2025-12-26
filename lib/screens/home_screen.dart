import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../models/message.dart';
import '../viewmodels/chat_viewmodel.dart';
import 'chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _usersScrollController = ScrollController();
  final ScrollController _chatHistoryScrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 2, vsync: this);

    /// LOAD USERS FROM API
    Future.microtask(() {
      Provider.of<ChatViewModel>(context, listen: false).loadUsersFromApi();
    });

    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _usersScrollController.dispose();
    _chatHistoryScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chatVM = Provider.of<ChatViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Container(
          height: 38,
          width: 270,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(25),
          ),
          child: TabBar(
            controller: _tabController,
            indicator: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(25),
            ),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.black,
            indicatorPadding: const EdgeInsets.all(0),
            tabs: const [
              Tab(text: "Users"),
              Tab(text: "Chat History"),
            ],
          ),
        ),
      ),

      body: TabBarView(
        controller: _tabController,
        children: [
          UsersTab(
            users: chatVM.users,
            scrollController: _usersScrollController,
            onUserTap: (user) {
              chatVM.loadChatForUser(user.id);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ChatScreen(user: user)),
              );
            },
          ),
          ChatHistoryTab(
            chatHistories: chatVM.chatHistories,
            users: chatVM.users,
            scrollController: _chatHistoryScrollController,
            onChatTap: (user) {
              chatVM.loadChatForUser(user.id);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ChatScreen(user: user)),
              );
            },
          ),
        ],
      ),

      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton(
        backgroundColor: Colors.blue,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        onPressed: () {
          final name = "User ${chatVM.users.length + 1}";
          chatVM.addUser(name);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("User added: $name")),
          );
        },
        child: const Icon(Icons.add),
      )
          : null,
    );
  }
}

//  USERS TAB
class UsersTab extends StatefulWidget {
  final List<User> users;
  final ScrollController scrollController;
  final Function(User) onUserTap;

  const UsersTab({
    super.key,
    required this.users,
    required this.scrollController,
    required this.onUserTap,
  });

  @override
  State<UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends State<UsersTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return ListView.builder(
      key: const PageStorageKey("users_list"),
      controller: widget.scrollController,
      itemCount: widget.users.length,
      itemBuilder: (_, index) {
        final user = widget.users[index];

        return GestureDetector(
          onTap: () => widget.onUserTap(user),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            constraints: const BoxConstraints(minHeight: 72),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade200,
                  blurRadius: 6,
                  spreadRadius: 2,
                )
              ],
            ),
            child: Row(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.purple,
                      child: Text(
                        user.initial,
                        style: const TextStyle(
                            fontSize: 18, color: Colors.white),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 11,
                        height: 11,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                          border:
                          Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Online",
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// CHAT HISTORY TAB
class ChatHistoryTab extends StatefulWidget {
  final Map<int, List<Message>> chatHistories;
  final List<User> users;
  final ScrollController scrollController;
  final Function(User) onChatTap;

  const ChatHistoryTab({
    super.key,
    required this.chatHistories,
    required this.users,
    required this.scrollController,
    required this.onChatTap,
  });

  @override
  State<ChatHistoryTab> createState() => _ChatHistoryTabState();
}

class _ChatHistoryTabState extends State<ChatHistoryTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  String formatTime(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.inMinutes < 1) return "Just now";
    if (diff.inMinutes < 60) return "${diff.inMinutes} min ago";
    if (diff.inHours < 24) return "${diff.inHours} hr ago";
    return "${diff.inDays} days ago";
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final entries = widget.chatHistories.entries.toList();

    return ListView.builder(
      key: const PageStorageKey("chat_history_list"),
      controller: widget.scrollController,
      itemCount: entries.length,
      itemBuilder: (_, index) {
        final entry = entries[index];

        final user = widget.users.firstWhere(
              (u) => u.id == entry.key,
          orElse: () => User(id: 0, name: "Unknown"),
        );

        final lastMessage =
        entry.value.isNotEmpty ? entry.value.last : null;
        if (lastMessage == null) return const SizedBox.shrink();

        return ListTile(
          leading: CircleAvatar(child: Text(user.initial)),
          title: Text(user.name),
          subtitle: Text(
            lastMessage.content,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Text(formatTime(lastMessage.timestamp)),
          onTap: () => widget.onChatTap(user),
        );
      },
    );
  }
}
