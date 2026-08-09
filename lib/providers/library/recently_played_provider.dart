import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:melody/models/song.dart';

class RecentlyPlayedNotifier extends Notifier<List<Song>> {
  static const String _storageKey = 'melody_recently_played';
  static const int _maxItems = 12;

  SharedPreferences? _preferences;
  Future<void>? _loadFuture;

  @override
  List<Song> build() {
    _loadFuture = _loadRecentlyPlayed();
    return [];
  }

  Future<void> _loadRecentlyPlayed() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      _preferences = prefs;

      final storedData = prefs.getString(_storageKey);

      if (storedData == null || storedData.isEmpty) {
        return;
      }

      final decoded = jsonDecode(storedData);

      if (decoded is! List) {
        return;
      }

      state = decoded
          .map(
            (item) => Song.fromJson(
          Map<String, dynamic>.from(item as Map),
        ),
      )
          .toList();
    } catch (_) {
      state = [];
    }
  }

  Future<void> _ensureLoaded() async {
    await (_loadFuture ??= _loadRecentlyPlayed());
  }

  Future<void> _save() async {
    final prefs =
        _preferences ?? await SharedPreferences.getInstance();

    _preferences = prefs;

    final encoded = jsonEncode(
      state.map((song) => song.toJson()).toList(),
    );

    await prefs.setString(
      _storageKey,
      encoded,
    );
  }

  Future<void> addSong(Song song) async {
    await _ensureLoaded();

    // Remove old occurrence para walang duplicate.
    final updated = state
        .where(
          (item) => item.id != song.id,
    )
        .toList();

    // Newest song always goes first.
    updated.insert(0, song);

    // Keep only latest 12.
    state = updated.take(_maxItems).toList();

    await _save();
  }

  Future<void> removeSong(String songId) async {
    await _ensureLoaded();

    state = state
        .where(
          (song) => song.id != songId,
    )
        .toList();

    await _save();
  }

  Future<void> clearHistory() async {
    await _ensureLoaded();

    state = [];

    await _save();
  }
}

final recentlyPlayedProvider =
NotifierProvider<RecentlyPlayedNotifier, List<Song>>(
  RecentlyPlayedNotifier.new,
);