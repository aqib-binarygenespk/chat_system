// lib/screens/chat_thread_screen.dart
import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../models.dart';

class ChatThreadScreen extends StatefulWidget {
  final Friend friend;
  final List<Message> messages;
  final void Function(Message) onSend;
  final void Function(String, Message) onUpdateMessage;

  ChatThreadScreen({
    required this.friend,
    required this.messages,
    required this.onSend,
    required this.onUpdateMessage,
  });

  @override
  _ChatThreadScreenState createState() => _ChatThreadScreenState();
}

class _ChatThreadScreenState extends State<ChatThreadScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  bool _isComposing = false;
  bool _isRecording = false;

  // reply target
  Message? _replyTarget;

  static const double inputBoxHeight = 50.0;
  static const double bottomExtraSpacing = 4.0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() {
        _isComposing = _controller.text.trim().isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // --- Audio / Video call placeholders ---
  void _startAudioCall() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Starting audio call with ${widget.friend.name} (placeholder)',
        ),
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _startVideoCall() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Starting video call with ${widget.friend.name} (placeholder)',
        ),
        duration: Duration(seconds: 1),
      ),
    );
  }

  // Reaction popup
  Future<void> _showReactionDialog(Message m) async {
    final picked = await showDialog<String>(
      context: context,
      barrierColor: Colors.transparent,
      builder: (ctx) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.85),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: commonReactions
                    .map(
                      (e) => InkWell(
                    onTap: () => Navigator.of(ctx).pop(e),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Text(e, style: TextStyle(fontSize: 28)),
                    ),
                  ),
                )
                    .toList(),
              ),
            ),
          ),
        );
      },
    );

    if (picked != null) {
      setState(() {
        m.toggleReaction(picked);
        widget.onUpdateMessage(m.id, m);
      });
    }
  }

  void _showEmojiPicker() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Container(
          padding: EdgeInsets.all(12),
          height: 260,
          child: GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 8,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
            ),
            itemCount: fullEmojiSet.length,
            itemBuilder: (c, i) {
              final e = fullEmojiSet[i];
              return InkWell(
                onTap: () {
                  _controller.text = _controller.text + e;
                  _controller.selection = TextSelection.fromPosition(
                    TextPosition(offset: _controller.text.length),
                  );
                  Navigator.pop(c);
                },
                child: Center(
                  child: Text(e, style: TextStyle(fontSize: 22)),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _startRecording() {
    setState(() => _isRecording = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Recording started (placeholder)'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _stopRecording() {
    setState(() => _isRecording = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Recording saved (placeholder)'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final msg = Message(
      id: id,
      from: 'You',
      text: text,
      repliedToId: _replyTarget?.id,
      repliedToText: _replyTarget?.text,
      repliedToFrom: _replyTarget?.from,
    );
    widget.onSend(msg);
    setState(() {
      widget.messages.add(msg);
      _controller.clear();
      _replyTarget = null;
      _isComposing = false;
    });
    Future.delayed(Duration(milliseconds: 120), () {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent + 120);
      }
    });
  }

  // when a message is swiped right, set reply target and don't dismiss
  Future<bool> _handleSwipeToReply(String id) async {
    final m = widget.messages.firstWhere(
          (x) => x.id == id,
      orElse: () => Message(id: '0', from: '', text: ''),
    );
    if (m.id == '0') return false;
    setState(() {
      _replyTarget = m;
    });
    return false; // keep the item
  }

  // cancel reply
  void _cancelReply() {
    setState(() => _replyTarget = null);
  }

  // --------- UI BUILDERS ----------

  Widget _buildIntroHeader() {
    final initials = widget.friend.name
        .split(' ')
        .where((p) => p.isNotEmpty)
        .map((p) => p[0])
        .take(2)
        .join();
    final avatarColor = _avatarColor(widget.friend.id);

    return Padding(
      padding: const EdgeInsets.only(top: 12.0, bottom: 24.0),
      child: Column(
        children: [
          SizedBox(height: 4),
          CircleAvatar(
            radius: 36,
            backgroundColor: avatarColor,
            child: Text(
              initials,
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(height: 12),
          Text(
            widget.friend.name,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'You\'re friends on Messenger',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.waving_hand_rounded, color: Colors.amber, size: 24),
              SizedBox(width: 6),
              Text(
                'Say hi to your new friend.',
                style: TextStyle(fontSize: 13, color: Colors.grey[700]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReplyPreview() {
    if (_replyTarget == null) return SizedBox.shrink();
    final r = _replyTarget!;
    return Container(
      margin: EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 32,
            margin: EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.from,
                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                SizedBox(height: 4),
                Text(
                  r.text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.close, size: 18),
            onPressed: _cancelReply,
          ),
        ],
      ),
    );
  }

  Widget _messageTile(Message m) {
    final isMe = m.from == 'You';
    final bubbleColor = isMe
        ? Color(0xFF0084FF) // Messenger blue
        : Color(0xFFE4E6EB); // light grey
    final textColor = isMe ? Colors.white : Colors.black87;

    return Dismissible(
      key: ValueKey(m.id),
      direction: DismissDirection.startToEnd, // swipe right to reply
      confirmDismiss: (_) => _handleSwipeToReply(m.id),
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 4),
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78,
          ),
          child: Column(
            crossAxisAlignment:
            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onLongPress: () => _showReactionDialog(m),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  decoration: BoxDecoration(
                    color: bubbleColor,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(18),
                      topRight: Radius.circular(18),
                      bottomLeft:
                      Radius.circular(isMe ? 18 : 4), // little tail feel
                      bottomRight:
                      Radius.circular(isMe ? 4 : 18), // little tail feel
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (m.repliedToText != null)
                        Container(
                          margin: EdgeInsets.only(bottom: 6),
                          padding: EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: isMe
                                ? Colors.white.withOpacity(0.14)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.repliedToFrom ?? '',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isMe
                                      ? Colors.white70
                                      : AppColors.muted,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                m.repliedToText ?? '',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isMe
                                      ? Colors.white
                                      : Colors.grey[800],
                                ),
                              ),
                            ],
                          ),
                        ),
                      Text(
                        m.text,
                        style: TextStyle(fontSize: 15, color: textColor),
                      ),
                    ],
                  ),
                ),
              ),
              if (m.reactions.isNotEmpty)
                Container(
                  margin: EdgeInsets.only(top: 4),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: m.reactions.entries.map((e) {
                        final emoji = e.key;
                        final count = e.value;
                        final reacted = m.reactedByMe.contains(emoji);
                        return Container(
                          margin: EdgeInsets.only(right: 4),
                          padding:
                          EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: reacted
                                ? Colors.blue.withOpacity(0.08)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.grey.withOpacity(0.4),
                              width: 0.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(emoji, style: TextStyle(fontSize: 14)),
                              SizedBox(width: 4),
                              Text(
                                '$count',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              SizedBox(height: 2),
              Text(
                _formatTime(m.time),
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- helpers ----------

  String _formatTime(DateTime t) {
    final now = DateTime.now();
    if (now.difference(t).inDays == 0) {
      final h = t.hour.toString().padLeft(2, '0');
      final m = t.minute.toString().padLeft(2, '0');
      return '$h:$m';
    }
    final month = t.month.toString().padLeft(2, '0');
    final day = t.day.toString().padLeft(2, '0');
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$month/$day $h:$m';
  }

  Color _avatarColor(int id) {
    final palette = [
      Color(0xFFEF4444),
      Color(0xFFFB923C),
      Color(0xFFF59E0B),
      Color(0xFF10B981),
      Color(0xFF06B6D4),
      Color(0xFF6366F1),
    ];
    return palette[id % palette.length];
  }

  // ---------- input bar ----------

  Widget _buildInputBar() {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 8,
          right: 8,
          top: 4,
          bottom: bottomExtraSpacing,
        ),
        child: Row(
          children: [
            IconButton(
              icon: Icon(Icons.camera_alt_outlined, color: Colors.grey[700]),
              onPressed: () {
                // camera placeholder
              },
            ),
            IconButton(
              icon: Icon(Icons.photo_outlined, color: Colors.grey[700]),
              onPressed: () {
                // gallery placeholder (you can hook image picker here)
              },
            ),
            IconButton(
              icon: Icon(Icons.mic_none_outlined, color: Colors.grey[700]),
              onPressed: () {
                if (_isRecording) {
                  _stopRecording();
                } else {
                  _startRecording();
                }
              },
            ),
            Expanded(
              child: Container(
                height: inputBoxHeight,
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Color(0xFFF0F2F5),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        decoration: InputDecoration(
                          hintText: 'Aa',
                          hintStyle: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 15,
                          ),
                          border: InputBorder.none,
                          isCollapsed: true,
                        ),
                        maxLines: null,
                      ),
                    ),
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints(),
                      icon: Icon(
                        Icons.emoji_emotions_outlined,
                        color: Colors.grey[700],
                        size: 22,
                      ),
                      onPressed: _showEmojiPicker,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 6),
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: Color(0xFF0084FF),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: Icon(
                  _isComposing ? Icons.send_rounded : Icons.thumb_up_alt,
                  color: Colors.white,
                  size: 22,
                ),
                onPressed: () {
                  if (_isComposing) {
                    _sendMessage();
                  } else {
                    // like placeholder
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- build ----------

  @override
  Widget build(BuildContext context) {
    final initials = widget.friend.name
        .split(' ')
        .where((p) => p.isNotEmpty)
        .map((p) => p[0])
        .take(2)
        .join();

    return Scaffold(
      backgroundColor: Color(0xFFF5F5F7),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: _avatarColor(widget.friend.id),
              child: Text(
                initials,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.friend.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  'Messenger',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.call_outlined),
            onPressed: _startAudioCall,
          ),
          IconButton(
            icon: Icon(Icons.videocam_outlined),
            onPressed: _startVideoCall,
          ),
          IconButton(
            icon: Icon(Icons.info_outline),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: Color(0xFFF5F5F7),
              child: ListView.builder(
                controller: _scroll,
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                itemCount: widget.messages.length + 1,
                itemBuilder: (ctx, index) {
                  if (index == 0) return _buildIntroHeader();
                  final m = widget.messages[index - 1];
                  return _messageTile(m);
                },
              ),
            ),
          ),
          if (_replyTarget != null) _buildReplyPreview(),
          _buildInputBar(),
        ],
      ),
    );
  }
}
