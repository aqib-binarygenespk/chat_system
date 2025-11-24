import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../app_colors.dart';
import '../models.dart';
import 'chat_thread_screen.dart';
import 'group_chat_screen.dart';

class ChatDashboard extends StatefulWidget {
  @override
  _ChatDashboardState createState() => _ChatDashboardState();
}

class _ChatDashboardState extends State<ChatDashboard> {
  int _selectedIndex = 0; // 0: Friends, 1: Groups
  String _searchQuery = '';

  final List<Friend> _friends = [
    Friend(id: 1, name: 'Martin Randolph', lastMessage: "You: What's man! • 9:40 AM", unread: 0),
    Friend(id: 2, name: 'Andrew Parker', lastMessage: 'You: Ok, thanks! • 9:25 AM', unread: 1),
    Friend(id: 3, name: 'Karen Castillo', lastMessage: 'You: OK, See you in To... • Fri', unread: 0),
    Friend(id: 4, name: 'Maisy Humphrey', lastMessage: 'Have a good day, Maisy! • Fri', unread: 0),
  ];

  late List<Message> _threadMessages;
  late List<GroupChat> _groups;

  @override
  void initState() {
    super.initState();
    _threadMessages = [
      Message(
        id: 'm1',
        from: 'Martin',
        text: 'Yo! What’s man!',
        time: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      Message(
        id: 'm2',
        from: 'You',
        text: 'All good, working on a new chat UI.',
        time: DateTime.now().subtract(const Duration(hours: 1, minutes: 50)),
      ),
    ];

    _groups = [
      GroupChat(
        id: 'g1',
        name: 'Project Team',
        members: ['Ali', 'Sara', 'Bilal', 'Maya'],
        messages: [
          Message(
            id: 'gm1',
            from: 'Ali',
            text: 'Draft ready for review.',
            time: DateTime.now().subtract(const Duration(days: 1)),
          ),
        ],
      ),
      GroupChat(
        id: 'g2',
        name: 'Weekend Squad',
        members: ['Sara', 'Bilal'],
        messages: [
          Message(
            id: 'gm3',
            from: 'Bilal',
            text: 'Movie at 8?',
            time: DateTime.now().subtract(const Duration(hours: 5)),
          ),
        ],
      ),
    ];
  }

  // ----- Helpers for actions -----
  void _showActionSnack(String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(label), duration: const Duration(milliseconds: 800)),
    );
  }

  void _startFriendAudio(Friend friend) =>
      _showActionSnack('Audio call with ${friend.name} (placeholder)');

  void _startFriendVideo(Friend friend) =>
      _showActionSnack('Video call with ${friend.name} (placeholder)');

  void _openFriendProfile(Friend friend) =>
      _showActionSnack('Open profile of ${friend.name} (placeholder)');

  void _pinChat(Friend friend) =>
      _showActionSnack('Pinned ${friend.name} (placeholder)');

  void _muteChat(Friend friend) =>
      _showActionSnack('Muted ${friend.name} (placeholder)');

  void _deleteChat(Friend friend) =>
      _showActionSnack('Deleted ${friend.name} chat (placeholder)');

  void _startGroupAudio(GroupChat group) =>
      _showActionSnack('Group audio call in ${group.name} (placeholder)');

  void _startGroupVideo(GroupChat group) =>
      _showActionSnack('Group video call in ${group.name} (placeholder)');

  void _openGroupInfo(GroupChat group) =>
      _showActionSnack('Open group info for ${group.name} (placeholder)');

  void _pinGroup(GroupChat group) =>
      _showActionSnack('Pinned ${group.name} (placeholder)');

  void _muteGroup(GroupChat group) =>
      _showActionSnack('Muted ${group.name} (placeholder)');

  void _deleteGroup(GroupChat group) =>
      _showActionSnack('Deleted ${group.name} (placeholder)');

  // ----- Navigation -----
  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  void _openThread(Friend friend) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatThreadScreen(
          friend: friend,
          messages: _threadMessages,
          onSend: (Message msg) {
            setState(() => _threadMessages.add(msg));
          },
          onUpdateMessage: (String id, Message updated) {
            setState(() {
              final i = _threadMessages.indexWhere((m) => m.id == id);
              if (i >= 0) _threadMessages[i] = updated;
            });
          },
        ),
      ),
    );
  }

  void _openGroup(GroupChat group) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GroupChatScreen(
          group: group,
          onSend: (Message msg) {
            setState(() => group.messages.add(msg));
          },
          onUpdateMessage: (String id, Message updated) {
            setState(() {
              final i = group.messages.indexWhere((m) => m.id == id);
              if (i >= 0) group.messages[i] = updated;
            });
          },
        ),
      ),
    );
  }

  // ----- Search bar -----
  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: AppColors.muted, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search',
                border: InputBorder.none,
                isDense: true,
              ),
              style: const TextStyle(fontSize: 15),
              onChanged: (value) {
                setState(() => _searchQuery = value.toLowerCase());
              },
            ),
          )
        ],
      ),
    );
  }

  // ----- Friends list -----
  Widget _buildFriendsScreen() {
    final query = _searchQuery;
    final filteredFriends = _friends.where((f) {
      if (query.isEmpty) return true;
      return f.name.toLowerCase().contains(query) ||
          f.lastMessage.toLowerCase().contains(query);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            'Chats',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
        ),
        _buildSearchBar(),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            itemCount: filteredFriends.length,
            separatorBuilder: (_, __) => const SizedBox(height: 4),
            itemBuilder: (context, index) {
              final f = filteredFriends[index];
              return Slidable(
                key: ValueKey('friend_${f.id}'),
                groupTag: 'friends',
                startActionPane: ActionPane(
                  motion: const DrawerMotion(),
                  extentRatio: 0.55,
                  children: [
                    SlidableAction(
                      onPressed: (_) => _startFriendAudio(f),
                      backgroundColor: Colors.black87,
                      foregroundColor: Colors.white,
                      icon: Icons.call,
                    ),
                    SlidableAction(
                      onPressed: (_) => _startFriendVideo(f),
                      backgroundColor: Colors.black54,
                      foregroundColor: Colors.white,
                      icon: Icons.videocam,
                    ),
                    SlidableAction(
                      onPressed: (_) => _openFriendProfile(f),
                      backgroundColor: Colors.grey.shade800,
                      foregroundColor: Colors.white,
                      icon: Icons.info_outline,
                    ),
                  ],
                ),
                endActionPane: ActionPane(
                  motion: const DrawerMotion(),
                  extentRatio: 0.6,
                  children: [
                    SlidableAction(
                      onPressed: (_) => _pinChat(f),
                      backgroundColor: Colors.grey.shade800,
                      foregroundColor: Colors.white,
                      icon: Icons.push_pin_outlined,
                    ),
                    SlidableAction(
                      onPressed: (_) => _muteChat(f),
                      backgroundColor: Colors.grey.shade700,
                      foregroundColor: Colors.white,
                      icon: Icons.notifications_off_outlined,
                    ),
                    SlidableAction(
                      onPressed: (_) => _deleteChat(f),
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      icon: Icons.delete,
                    ),
                  ],
                ),
                child: Material(
                  elevation: 0,
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: () => _openThread(f),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: _avatarColor(f.id),
                            child: Text(
                              f.name
                                  .split(' ')
                                  .map((p) => p.isNotEmpty ? p[0] : '')
                                  .take(2)
                                  .join(),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        f.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    if (f.unread > 0)
                                      Container(
                                        width: 20,
                                        height: 20,
                                        decoration: const BoxDecoration(
                                          color: Colors.blue,
                                          shape: BoxShape.circle,
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          '${f.unread}',
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  f.lastMessage,
                                  style: const TextStyle(
                                      color: AppColors.muted, fontSize: 13),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.more_horiz,
                              color: AppColors.muted, size: 18),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ----- Groups list -----
  Widget _buildGroupsScreen() {
    final query = _searchQuery;
    final filteredGroups = _groups.where((g) {
      if (query.isEmpty) return true;
      final membersSubtitle = g.members.join(', ');
      return g.name.toLowerCase().contains(query) ||
          membersSubtitle.toLowerCase().contains(query);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            'Groups',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
        ),
        _buildSearchBar(),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            itemCount: filteredGroups.length,
            separatorBuilder: (_, __) => const SizedBox(height: 4),
            itemBuilder: (context, index) {
              final g = filteredGroups[index];
              final membersSubtitle = g.members.join(', ');
              return Slidable(
                key: ValueKey('group_${g.id}'),
                groupTag: 'groups',
                startActionPane: ActionPane(
                  motion: const DrawerMotion(),
                  extentRatio: 0.55,
                  children: [
                    SlidableAction(
                      onPressed: (_) => _startGroupAudio(g),
                      backgroundColor: Colors.black87,
                      foregroundColor: Colors.white,
                      icon: Icons.call,
                    ),
                    SlidableAction(
                      onPressed: (_) => _startGroupVideo(g),
                      backgroundColor: Colors.black54,
                      foregroundColor: Colors.white,
                      icon: Icons.videocam,
                    ),
                    SlidableAction(
                      onPressed: (_) => _openGroupInfo(g),
                      backgroundColor: Colors.grey.shade800,
                      foregroundColor: Colors.white,
                      icon: Icons.info_outline,
                    ),
                  ],
                ),
                endActionPane: ActionPane(
                  motion: const DrawerMotion(),
                  extentRatio: 0.6,
                  children: [
                    SlidableAction(
                      onPressed: (_) => _pinGroup(g),
                      backgroundColor: Colors.grey.shade800,
                      foregroundColor: Colors.white,
                      icon: Icons.push_pin_outlined,
                    ),
                    SlidableAction(
                      onPressed: (_) => _muteGroup(g),
                      backgroundColor: Colors.grey.shade700,
                      foregroundColor: Colors.white,
                      icon: Icons.notifications_off_outlined,
                    ),
                    SlidableAction(
                      onPressed: (_) => _deleteGroup(g),
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      icon: Icons.delete,
                    ),
                  ],
                ),
                child: Material(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: () => _openGroup(g),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: _avatarColor(index + 10),
                            child: Text(
                              g.name
                                  .split(' ')
                                  .map((p) => p.isNotEmpty ? p[0] : '')
                                  .take(2)
                                  .join(),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  g.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  membersSubtitle,
                                  style: const TextStyle(
                                      color: AppColors.muted, fontSize: 13),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.more_horiz,
                              color: AppColors.muted, size: 18),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Color _avatarColor(int seed) {
    final palette = [
      const Color(0xFFEF4444),
      const Color(0xFFFB923C),
      const Color(0xFFF59E0B),
      const Color(0xFF10B981),
      const Color(0xFF06B6D4),
      const Color(0xFF6366F1)
    ];
    return palette[seed % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> _screens = [
      _buildFriendsScreen(),
      _buildGroupsScreen(),
    ];

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(92),
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryLight],
            ),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 12,
                  offset: const Offset(0, 4))
            ],
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    child: const Icon(Icons.person, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Welcome back,',
                            style:
                            TextStyle(color: Colors.white70, fontSize: 13)),
                        SizedBox(height: 4),
                        Text('Ali',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: Icon(Icons.notifications_none,
                        color: Colors.white.withOpacity(0.9)),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.06), blurRadius: 8)
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.muted,
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.chat_bubble_outline), label: 'Chats'),
            BottomNavigationBarItem(
                icon: Icon(Icons.group), label: 'Groups'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor:
        _selectedIndex == 0 ? AppColors.primary : AppColors.success,
        onPressed: () {
          // still your existing create chat / group logic
        },
        child: Icon(_selectedIndex == 0 ? Icons.add_comment : Icons.group_add),
      ),
    );
  }
}
