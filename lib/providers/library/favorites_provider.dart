import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:melody/models/song.dart';

class FavoritesNotifier extends Notifier<List<Song>> {
  static const String _storageKey = 'melody_favorite_songs';

  SharedPreferences? _preferences;
  Future<void>? _loadFuture;

  @override
  List<Song> build() {
    _loadFuture = _loadFavorites();

    return [];
  }

  // =========================================================
  // LOAD FAVORITES
  // =========================================================
  Future<void> _loadFavorites() async {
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

      final songs = decoded
          .map(
            (item) => Song.fromJson(
          Map<String, dynamic>.from(item as Map),
        ),
      )
          .toList();

      state = songs;
    } catch (_) {
      state = [];
    }
  }

  Future<void> _ensureLoaded() async {
    await (_loadFuture ??= _loadFavorites());
  }

  // =========================================================
  // SAVE FAVORITES
  // =========================================================
  Future<void> _saveFavorites() async {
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

  // =========================================================
  // CHECK FAVORITE
  // =========================================================
  bool isFavorite(String songId) {
    return state.any(
          (song) => song.id == songId,
    );
  }

  // =========================================================
  // ADD / REMOVE FAVORITE
  // =========================================================
  Future<void> toggleFavorite(Song song) async {
    await _ensureLoaded();

    final alreadyFavorite = isFavorite(song.id);

    if (alreadyFavorite) {
      state = state
          .where(
            (favoriteSong) =>
        favoriteSong.id != song.id,
      )
          .toList();
    } else {
      state = [
        ...state,
        song,
      ];
    }

    await _saveFavorites();
  }

  // =========================================================
  // REMOVE FAVORITE
  // =========================================================
  Future<void> removeFavorite(String songId) async {
    await _ensureLoaded();

    state = state
        .where(
          (song) => song.id != songId,
    )
        .toList();

    await _saveFavorites();
  }

  // =========================================================
  // CLEAR ALL FAVORITES
  // =========================================================
  Future<void> clearFavorites() async {
    await _ensureLoaded();

    state = [];

    await _saveFavorites();
  }
}

final favoritesProvider =
NotifierProvider<FavoritesNotifier, List<Song>>(
  FavoritesNotifier.new,
);