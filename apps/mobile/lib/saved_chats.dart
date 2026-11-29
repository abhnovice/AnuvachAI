import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'reporting.dart';

class SavedChat {
  SavedChat({
    String? id,
    List<Json>? messages,
    this.customTitle,
    this.suggestedTitle,
  })
    : id = id ?? const Uuid().v4(),
      messages = messages ?? [];

  final String id;
  final List<Json> messages;

  String? customTitle;
  String? suggestedTitle;
  bool deleted = false;

  String? get title {
    final named = customTitle ?? suggestedTitle;
    if (named != null) return named;
    for (final turn in messages) {
      if (turn['speaker'] != 'employee') continue;
      final text = (turn['text'] as String).trim().replaceAll(RegExp(r'\s+'), ' ');
      if (text.isEmpty) continue;
      final characters = text.runes.take(65).toList();
      return characters.length > 64
          ? '${String.fromCharCodes(characters.take(64)).trimRight()}…'
          : text;
    }
    return null;
  }

  Json toJson() => {
    'id': id,
    'messages': messages,
    'title': customTitle,
    'suggestedTitle': suggestedTitle,
  };
}

class SavedChats {
  SavedChats(this.prefs, String account) : key = 'check_chats_v2:$account' {
    final legacyKey = 'check_chats_v1:$account';
    if (prefs.containsKey(legacyKey)) unawaited(prefs.remove(legacyKey));
    final raw = prefs.getString(key);
    if (raw == null) return;
    try {
      final saved = jsonDecode(raw) as Json;
      for (final item in saved['chats'] as List) {
        chats.add(
          SavedChat(
            id: item['id'] as String,
            customTitle: item['title'] as String?,
            suggestedTitle: item['suggestedTitle'] as String?,
            messages: (item['messages'] as List).cast<Json>(),
          ),
        );
      }
      final selected = chats.indexWhere((chat) => chat.id == saved['active']);
      if (selected != -1) active = chats[selected];
      chats.removeWhere((chat) => chat.messages.isEmpty);
    } catch (_) {
      chats.clear();
      active = SavedChat();
    }
  }

  final SharedPreferences prefs;
  final String key;
  final chats = <SavedChat>[];
  SavedChat active = SavedChat();
  Future<void> _writes = Future.value();

  void delete(SavedChat chat) {
    chat.deleted = true;
    chats.remove(chat);
    if (active == chat) active = SavedChat();
  }

  Future<void> save([SavedChat? changed]) {
    if (changed?.deleted == true) return _writes;
    if (changed != null && changed.messages.isNotEmpty) {
      chats.remove(changed);
      chats.insert(0, changed);
    }
    final snapshot = jsonEncode({
      'active': active.id,
      'chats': [
        if (active.messages.isEmpty) active.toJson(),
        ...chats
            .where((chat) => chat.messages.isNotEmpty)
            .map((chat) => chat.toJson()),
      ],
    });
    _writes = _writes.catchError((_) {}).then((_) async {
      if (!await prefs.setString(key, snapshot)) {
        throw StateError('Chat could not be saved on this device.');
      }
    });
    return _writes;
  }
}
