import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'note.g.dart';

@HiveType(typeId: 0)
enum NoteCategory {
  @HiveField(0)
  idea,
  @HiveField(1)
  code,
  @HiveField(2)
  note,
  @HiveField(3)
  link,
}

@HiveType(typeId: 1)
class Note extends HiveObject {
  @HiveField(0)
  late String id;
  @HiveField(1)
  late String title;
  @HiveField(2)
  late String content;
  @HiveField(3)
  late NoteCategory category;
  @HiveField(4)
  late DateTime createdAt;
  @HiveField(5)
  late DateTime updatedAt;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.createdAt,
    required this.updatedAt,
  });

  String get categoryEmoji {
    switch (category) {
      case NoteCategory.idea: return '💡';
      case NoteCategory.code: return '💻';
      case NoteCategory.note: return '📝';
      case NoteCategory.link: return '🔗';
    }
  }

  String get categoryName {
    switch (category) {
      case NoteCategory.idea: return 'Fikir';
      case NoteCategory.code: return 'Kod';
      case NoteCategory.note: return 'Not';
      case NoteCategory.link: return 'Link';
    }
  }

  Color get categoryColor {
    switch (category) {
      case NoteCategory.idea: return const Color(0xFFFFB347);
      case NoteCategory.code: return const Color(0xFF6C63FF);
      case NoteCategory.note: return const Color(0xFF4CAF50);
      case NoteCategory.link: return const Color(0xFF2196F3);
    }
  }
}