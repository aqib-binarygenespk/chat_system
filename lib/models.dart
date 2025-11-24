import 'package:flutter/material.dart';

// ---------- Models ----------
class Friend {
  final int id;
  final String name;
  final String lastMessage;
  final int unread;
  Friend({
    required this.id,
    required this.name,
    this.lastMessage = '',
    this.unread = 0,
  });
}

class Message {
  final String id;
  final String from;
  final String text;
  final DateTime time;
  final Map<String, int> reactions = {};
  final Set<String> reactedByMe = {};
  String? repliedToId; // id of message being replied to
  String? repliedToText; // text snapshot of replied message
  String? repliedToFrom; // sender of replied message

  Message({
    required this.id,
    required this.from,
    required this.text,
    DateTime? time,
    this.repliedToId,
    this.repliedToText,
    this.repliedToFrom,
  }) : time = time ?? DateTime.now();

  void toggleReaction(String emoji) {
    if (reactedByMe.contains(emoji)) {
      reactedByMe.remove(emoji);
      reactions[emoji] = (reactions[emoji] ?? 1) - 1;
      if (reactions[emoji]! <= 0) reactions.remove(emoji);
    } else {
      reactedByMe.add(emoji);
      reactions[emoji] = (reactions[emoji] ?? 0) + 1;
    }
  }
}

class GroupChat {
  final String id;
  final String name;
  final List<String> members;
  final List<Message> messages;
  GroupChat({
    required this.id,
    required this.name,
    required this.members,
    List<Message>? messages,
  }) : messages = messages ?? [];
}

// Quick reactions and emoji set
const List<String> commonReactions = ['👍', '❤️', '😂', '😮', '😢'];
const List<String> fullEmojiSet = [
  '😀',
  '😁',
  '😂',
  '🤣',
  '😊',
  '😍',
  '😘',
  '😜',
  '🤩',
  '🤔',
  '🤷',
  '🙌',
  '🙏',
  '👍',
  '👎',
  '👏',
  '🔥',
  '🎉',
  '❤️',
  '😢',
  '😮',
  '😴',
  ''
];
