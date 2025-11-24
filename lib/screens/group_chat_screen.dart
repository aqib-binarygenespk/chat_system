import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../models.dart';

class GroupChatScreen extends StatefulWidget {
  final GroupChat group;
  final void Function(Message) onSend;
  final void Function(String, Message) onUpdateMessage;

  GroupChatScreen({
    required this.group,
    required this.onSend,
    required this.onUpdateMessage,
  });

  @override
  _GroupChatScreenState createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  bool _isComposing = false;
  bool _isRecording = false;
  Message? _replyTarget;

  static const double inputBoxHeight = 50.0;
  static const double bottomExtraSpacing = 4.0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(
          () => setState(() => _isComposing = _controller.text.trim().isNotEmpty),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // ---------- audio / video call (placeholders) ----------

  void _startAudioCall() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Starting group audio call in ${widget.group.name} (placeholder)',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _startVideoCall() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Starting group video call in ${widget.group.name} (placeholder)',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  // ---------- reactions / emoji ----------

  Future<void> _showReactionDialog(Message m) async {
    final picked = await showDialog<String>(
      context: context,
      barrierColor: Colors.transparent,
      builder: (ctx) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
                      padding:
                      const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        e,
                        style: const TextStyle(fontSize: 28),
                      ),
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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(12),
          height: 260,
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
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
                  child: Text(e, style: const TextStyle(fontSize: 22)),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // ---------- recording ----------

  void _startRecording() {
    setState(() => _isRecording = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Recording started (placeholder)'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _stopRecording() {
    setState(() => _isRecording = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Recording stopped (placeholder)'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  // ---------- send message ----------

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
      widget.group.messages.add(msg);
      _controller.clear();
      _replyTarget = null;
      _isComposing = false;
    });
    Future.delayed(const Duration(milliseconds: 120), () {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent + 120);
      }
    });
  }

  // ---------- intro header (like Messenger group intro) ----------

  Widget _buildIntroHeader() {
    final initials = widget.group.name
        .split(' ')
        .where((p) => p.isNotEmpty)
        .map((p) => p[0])
        .take(2)
        .join();

    final membersText =
    widget.group.members.isEmpty ? '' : widget.group.members.join(', ');

    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 20),
      child: Column(
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: AppColors.success,
            child: Text(
              initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            widget.group.name,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          if (membersText.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              membersText,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.group, size: 20, color: Colors.grey[700]),
              const SizedBox(width: 6),
              Text(
                '${widget.group.members.length} members in this chat',
                style: TextStyle(fontSize: 13, color: Colors.grey[700]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------- reply preview ----------

  Widget _buildReplyPreview() {
    if (_replyTarget == null) return const SizedBox.shrink();
    final r = _replyTarget!;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              color: AppColors.success,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.from,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                const SizedBox(height: 4),
                Text(
                  r.text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            onPressed: () => setState(() => _replyTarget = null),
          ),
        ],
      ),
    );
  }

  // ---------- message tile ----------

  Widget _messageTile(Message m) {
    final isMe = m.from == 'You';

    final bubbleColor = isMe
        ? const Color(0xFF0084FF) // blue bubble for you
        : const Color(0xFFE4E6EB); // light grey bubble for others
    final textColor = isMe ? Colors.white : Colors.black87;

    return Dismissible(
      key: ValueKey(m.id),
      direction: DismissDirection.startToEnd,
      confirmDismiss: (_) async {
        setState(() => _replyTarget = m);
        return false;
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78,
          ),
          child: Column(
            crossAxisAlignment:
            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              // sender name for group (for others)
              if (!isMe)
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 2),
                  child: Text(
                    m.from,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              GestureDetector(
                onLongPress: () => _showReactionDialog(m),
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  decoration: BoxDecoration(
                    color: bubbleColor,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft:
                      Radius.circular(isMe ? 18 : 4), // tail-ish corner
                      bottomRight:
                      Radius.circular(isMe ? 4 : 18), // tail-ish corner
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (m.repliedToText != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(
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
                              const SizedBox(height: 2),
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
                  margin: const EdgeInsets.only(top: 4),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: m.reactions.entries.map((e) {
                        final emoji = e.key;
                        final count = e.value;
                        final reacted = m.reactedByMe.contains(emoji);
                        return Container(
                          margin: const EdgeInsets.only(right: 4),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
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
                              Text(emoji, style: const TextStyle(fontSize: 14)),
                              const SizedBox(width: 4),
                              Text(
                                '$count',
                                style: const TextStyle(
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
              const SizedBox(height: 2),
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

  Color _avatarColor() {
    // simple deterministic color for group avatar
    return AppColors.success;
  }

  // ---------- input bar ----------

  Widget _buildInputBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(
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
                // gallery placeholder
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
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F2F5),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        decoration: const InputDecoration(
                          hintText: 'Aa',
                          hintStyle: TextStyle(
                            color: Color(0xFF9CA3AF),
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
                      constraints: const BoxConstraints(),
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
            const SizedBox(width: 6),
            Container(
              height: 40,
              width: 40,
              decoration: const BoxDecoration(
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
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: _avatarColor(),
              child: Text(
                widget.group.name
                    .split(' ')
                    .where((p) => p.isNotEmpty)
                    .map((p) => p[0])
                    .take(2)
                    .join(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.group.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  '${widget.group.members.length} members',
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
            icon: const Icon(Icons.call_outlined),
            onPressed: _startAudioCall,
          ),
          IconButton(
            icon: const Icon(Icons.videocam_outlined),
            onPressed: _startVideoCall,
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: const Color(0xFFF5F5F7),
              child: ListView.builder(
                controller: _scroll,
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                itemCount: widget.group.messages.length + 1,
                itemBuilder: (ctx, i) {
                  if (i == 0) return _buildIntroHeader();
                  final m = widget.group.messages[i - 1];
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
