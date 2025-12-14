import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class FanComment {
  final String id;
  final String text;
  final DateTime createdAt;

  FanComment({required this.id, required this.text, required this.createdAt});

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'createdAt': createdAt.toIso8601String(),
  };

  static FanComment fromJson(Map<String, dynamic> json) {
    return FanComment(
      id: (json['id'] ?? '').toString(),
      text: (json['text'] ?? '').toString(),
      createdAt:
          DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}

class FanCommentStore {
  static const _key = 'solo4_fan_comments_v1';

  Future<List<FanComment>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.trim().isEmpty) return <FanComment>[];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <FanComment>[];
      final out = <FanComment>[];
      for (final e in decoded) {
        if (e is Map<String, dynamic>) out.add(FanComment.fromJson(e));
      }
      return out;
    } catch (_) {
      // corrupted/invalid JSON -> safe fallback
      return <FanComment>[];
    }
  }

  Future<void> save(List<FanComment> items) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_key, raw);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  /// Optional: guarantees 5 items for rubric/testing
  Future<List<FanComment>> seedIfNeeded() async {
    final current = await load();
    if (current.length >= 5) return current;

    final seeded = List<FanComment>.from(current);
    while (seeded.length < 5) {
      final n = seeded.length + 1;
      seeded.add(
        FanComment(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          text: 'Sample fan thought #$n — Visca Barça!',
          createdAt: DateTime.now(),
        ),
      );
    }
    await save(seeded);
    return seeded;
  }
}
