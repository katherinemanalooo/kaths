import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:melody/models/album.dart';
import 'package:melody/models/song.dart';

import 'package:melody/providers/library/favorites_provider.dart';
import 'package:melody/providers/library/imported_music_provider.dart';
import 'package:melody/providers/library/playlists_provider.dart';
import 'package:melody/providers/library/recently_played_provider.dart';
import 'package:melody/providers/player/player_provider.dart';

import 'package:melody/screens/home/home_screen.dart';
import 'package:melody/widgets/media/song_artwork.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() =>
      _LibraryScreenState();
}

class _LibraryScreenState
    extends ConsumerState<LibraryScreen> {
  // =========================================================
  // SECTION KEYS
  // =========================================================
  final GlobalKey _playlistsKey = GlobalKey();
  final GlobalKey _favoritesKey = GlobalKey();
  final GlobalKey _importedKey = GlobalKey();
  final GlobalKey _artistsKey = GlobalKey();
  final GlobalKey _albumsKey = GlobalKey();
  final GlobalKey _songsKey = GlobalKey();

  // =========================================================
  // ALBUMS
  // =========================================================
  static const List<Album> _albums = [
    HomeScreen.midnightDrive,
    HomeScreen.afterHours,
    HomeScreen.golden,
  ];

  // =========================================================
  // ALL SONGS
  // =========================================================
  List<Song> get _allSongs {
    return _albums
        .expand(
          (album) => album.songs,
    )
        .toList();
  }

  // =========================================================
  // SCROLL TO SECTION
  // =========================================================
  Future<void> _scrollToSection(
      GlobalKey key,
      ) async {
    await Future<void>.delayed(
      const Duration(milliseconds: 20),
    );

    if (!mounted) {
      return;
    }

    BuildContext? targetContext =
        key.currentContext;

    if (targetContext == null) {
      await Future<void>.delayed(
        const Duration(milliseconds: 80),
      );

      if (!mounted) {
        return;
      }

      targetContext =
          key.currentContext;
    }

    if (targetContext == null ||
        !targetContext.mounted) {
      return;
    }

    await Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(
        milliseconds: 550,
      ),
      curve: Curves.easeInOutCubic,
      alignment: 0.04,
    );
  }

  // =========================================================
  // CREATE PLAYLIST DIALOG
  // =========================================================
  Future<void> _showCreatePlaylist(
      BuildContext context,
      PlaylistsNotifier notifier,
      ) async {
    final controller = TextEditingController();

    await showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) {
        return CupertinoAlertDialog(
          title: const Text(
            'New Playlist',
          ),
          content: Padding(
            padding: const EdgeInsets.only(
              top: 14,
            ),
            child: CupertinoTextField(
              controller: controller,
              autofocus: true,
              placeholder: 'Playlist Name',
              clearButtonMode:
              OverlayVisibilityMode.editing,
              textCapitalization:
              TextCapitalization.words,
            ),
          ),
          actions: [
            CupertinoDialogAction(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop();
              },
              child: const Text(
                'Cancel',
              ),
            ),
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () async {
                final name =
                controller.text.trim();

                if (name.isEmpty) {
                  return;
                }

                await notifier.createPlaylist(
                  name,
                );

                if (!dialogContext.mounted) {
                  return;
                }

                Navigator.of(
                  dialogContext,
                ).pop();
              },
              child: const Text(
                'Create',
              ),
            ),
          ],
        );
      },
    );

    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final favorites =
    ref.watch(favoritesProvider);

    final recentlyPlayed =
    ref.watch(recentlyPlayedProvider);

    final importedMusicState =
    ref.watch(importedMusicProvider);

    final importedMusicNotifier =
    ref.read(importedMusicProvider.notifier);

    final importedSongs =
        importedMusicState.songs;

    final playlists =
    ref.watch(playlistsProvider);

    final playlistsNotifier =
    ref.read(playlistsProvider.notifier);

    final playerState =
    ref.watch(playerProvider);

    final playerNotifier =
    ref.read(playerProvider.notifier);

    final allSongs = <Song>[
      ..._allSongs,
      ...importedSongs,
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        20,
        8,
        20,
        190,
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          // =====================================================
          // LIBRARY MENU
          // =====================================================
          _LibraryCategory(
            icon:
            CupertinoIcons.music_note_list,
            title: 'Playlists',
            onTap: () {
              _scrollToSection(
                _playlistsKey,
              );
            },
          ),

          _LibraryCategory(
            icon:
            CupertinoIcons.heart_fill,
            title: 'Favorite Songs',
            onTap: () {
              _scrollToSection(
                _favoritesKey,
              );
            },
          ),

          _LibraryCategory(
            icon:
            CupertinoIcons.square_arrow_down,
            title: 'Imported Music',
            onTap: () {
              _scrollToSection(
                _importedKey,
              );
            },
          ),

          _LibraryCategory(
            icon:
            CupertinoIcons.person_2_fill,
            title: 'Artists',
            onTap: () {
              _scrollToSection(
                _artistsKey,
              );
            },
          ),

          _LibraryCategory(
            icon:
            CupertinoIcons.music_albums_fill,
            title: 'Albums',
            onTap: () {
              _scrollToSection(
                _albumsKey,
              );
            },
          ),

          _LibraryCategory(
            icon:
            CupertinoIcons.music_note_2,
            title: 'Songs',
            onTap: () {
              _scrollToSection(
                _songsKey,
              );
            },
          ),

          const SizedBox(height: 28),

          // =====================================================
          // STATS
          // =====================================================
          Row(
            children: [
              Expanded(
                child: _LibraryStatCard(
                  icon:
                  CupertinoIcons.heart_fill,
                  title: 'Favorites',
                  value:
                  '${favorites.length}',
                  accentColor:
                  const Color(
                    0xFFFF2D55,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: _LibraryStatCard(
                  icon:
                  CupertinoIcons.clock_fill,
                  title: 'Recent',
                  value:
                  '${recentlyPlayed.length}',
                  accentColor:
                  Colors.white70,
                ),
              ),
            ],
          ),

          const SizedBox(height: 38),

          // =====================================================
          // PLAYLISTS
          // =====================================================
          Container(
            key: _playlistsKey,
            child: _SectionHeader(
              title: 'Playlists',
              icon:
              CupertinoIcons.music_note_list,
              iconColor: Colors.white70,
              trailing:
              '${playlists.length + 2}',
            ),
          ),

          const SizedBox(height: 14),

          // =====================================================
          // NEW PLAYLIST
          // =====================================================
          _NewPlaylistTile(
            onTap: () {
              _showCreatePlaylist(
                context,
                playlistsNotifier,
              );
            },
          ),

          const SizedBox(height: 10),

          // =====================================================
          // BUILT-IN: FAVORITES
          // =====================================================
          _PlaylistTile(
            title: 'Favorite Songs',
            subtitle:
            '${favorites.length} songs',
            icon:
            CupertinoIcons.heart_fill,
            backgroundColor:
            const Color(
              0xFFFF2D55,
            ),
            onTap: favorites.isEmpty
                ? null
                : () {
              playerNotifier.playQueue(
                favorites,
                startIndex: 0,
              );
            },
          ),

          const SizedBox(height: 10),

          // =====================================================
          // BUILT-IN: RECENTLY PLAYED
          // =====================================================
          _PlaylistTile(
            title: 'Recently Played',
            subtitle:
            '${recentlyPlayed.length} songs',
            icon:
            CupertinoIcons.clock_fill,
            backgroundColor:
            const Color(
              0xFF48484A,
            ),
            onTap: recentlyPlayed.isEmpty
                ? null
                : () {
              playerNotifier.playQueue(
                recentlyPlayed,
                startIndex: 0,
              );
            },
          ),

          // =====================================================
          // CUSTOM PLAYLISTS
          // =====================================================
          if (playlists.isNotEmpty) ...[
            const SizedBox(height: 18),

            ...playlists.map(
                  (playlist) {
                return Padding(
                  padding:
                  const EdgeInsets.only(
                    bottom: 10,
                  ),
                  child: _CustomPlaylistTile(
                    title: playlist.name,
                    songCount: playlist.songs.length,
                    onTap: () {
                      context.push(
                        '/playlist/${playlist.id}',
                      );
                    },
                  ),
                );
              },
            ),
          ],

          const SizedBox(height: 38),

          // =====================================================
          // FAVORITE SONGS
          // =====================================================
          Container(
            key: _favoritesKey,
            child: _SectionHeader(
              title: 'Favorite Songs',
              icon:
              CupertinoIcons.heart_fill,
              iconColor:
              const Color(
                0xFFFF2D55,
              ),
              trailing:
              '${favorites.length}',
            ),
          ),

          const SizedBox(height: 12),

          if (favorites.isEmpty)
            const _EmptyLibraryCard(
              icon:
              CupertinoIcons.heart,
              title:
              'No Favorites Yet',
              subtitle:
              'Songs you like will appear here.',
            )
          else
            ...List.generate(
              favorites.length,
                  (index) {
                final song =
                favorites[index];

                final isCurrent =
                    playerState
                        .currentSong
                        ?.id ==
                        song.id;

                return _SongTile(
                  song: song,
                  isCurrent:
                  isCurrent,
                  isPlaying:
                  isCurrent &&
                      playerState
                          .isPlaying,
                  onTap: () {
                    playerNotifier.playQueue(
                      favorites,
                      startIndex: index,
                    );
                  },
                );
              },
            ),

          const SizedBox(height: 38),

          // =====================================================
          // RECENTLY PLAYED
          // =====================================================
          _SectionHeader(
            title: 'Recently Played',
            icon:
            CupertinoIcons.clock,
            iconColor:
            Colors.white70,
            trailing:
            '${recentlyPlayed.length}',
          ),

          const SizedBox(height: 14),

          if (recentlyPlayed.isEmpty)
            const _EmptyLibraryCard(
              icon:
              CupertinoIcons.clock,
              title:
              'Nothing Played Yet',
              subtitle:
              'Songs you play will appear here.',
            )
          else
            SizedBox(
              height: 195,
              child: ListView.separated(
                scrollDirection:
                Axis.horizontal,
                itemCount:
                recentlyPlayed.length,
                separatorBuilder:
                    (
                    context,
                    index,
                    ) {
                  return const SizedBox(
                    width: 14,
                  );
                },
                itemBuilder:
                    (
                    context,
                    index,
                    ) {
                  final song =
                  recentlyPlayed[index];

                  final isCurrent =
                      playerState
                          .currentSong
                          ?.id ==
                          song.id;

                  return _RecentSongCard(
                    song: song,
                    isCurrent:
                    isCurrent,
                    isPlaying:
                    isCurrent &&
                        playerState
                            .isPlaying,
                    onTap: () {
                      playerNotifier.playQueue(
                        recentlyPlayed,
                        startIndex: index,
                      );
                    },
                  );
                },
              ),
            ),

          const SizedBox(height: 38),

          // =====================================================
          // IMPORTED MUSIC
          // =====================================================
          Container(
            key: _importedKey,
            child: Row(
              children: [
                const Expanded(
                  child: _SectionHeader(
                    title: 'Imported Music',
                    icon: CupertinoIcons.square_arrow_down,
                    iconColor: Color(0xFFFF2D55),
                  ),
                ),
                const SizedBox(width: 12),
                CupertinoButton(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  color: const Color(0xFFFF2D55),
                  borderRadius: BorderRadius.circular(18),
                  onPressed: importedMusicState.isLoading
                      ? null
                      : () async {
                    final count =
                    await importedMusicNotifier
                        .importMusic();

                    if (!context.mounted) {
                      return;
                    }

                    if (count > 0) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(
                        SnackBar(
                          content: Text(
                            count == 1
                                ? '1 song imported.'
                                : '$count songs imported.',
                          ),
                        ),
                      );
                    }
                  },
                  child: importedMusicState.isLoading
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CupertinoActivityIndicator(
                      color: Colors.white,
                    ),
                  )
                      : const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        CupertinoIcons.add,
                        color: Colors.white,
                        size: 17,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Import',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          if (importedMusicState.errorMessage != null) ...[
            Text(
              importedMusicState.errorMessage!,
              style: const TextStyle(
                color: Colors.redAccent,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
          ],

          if (importedMusicState.isLoading &&
              importedSongs.isEmpty)
            const _EmptyLibraryCard(
              icon: CupertinoIcons.music_note_list,
              title: 'Loading Imported Music',
              subtitle: 'Restoring songs saved in Melody.',
            )
          else if (importedSongs.isEmpty)
            const _EmptyLibraryCard(
              icon: CupertinoIcons.square_arrow_down,
              title: 'No Imported Music',
              subtitle:
              'Tap Import to choose MP3 files from your device.',
            )
          else
            ...List.generate(
              importedSongs.length,
                  (index) {
                final song =
                importedSongs[index];

                final isCurrent =
                    playerState.currentSong?.id ==
                        song.id;

                return _ImportedSongTile(
                  song: song,
                  isCurrent: isCurrent,
                  isPlaying: isCurrent &&
                      playerState.isPlaying,
                  onTap: () {
                    playerNotifier.playQueue(
                      importedSongs,
                      startIndex: index,
                    );
                  },
                  onRemove: () async {
                    if (isCurrent) {
                      await playerNotifier.stop();
                    }

                    await importedMusicNotifier
                        .removeSong(song);
                  },
                );
              },
            ),

          const SizedBox(height: 38),

          // =====================================================
          // ARTISTS
          // =====================================================
          Container(
            key: _artistsKey,
            child: _SectionHeader(
              title: 'Artists',
              icon:
              CupertinoIcons.person_2_fill,
              iconColor:
              Colors.white70,
              trailing:
              '${_albums.length}',
            ),
          ),

          const SizedBox(height: 14),

          ..._albums.map(
                (album) {
              return _ArtistTile(
                artist:
                album.artist,
                artworkUrl:
                album.imageUrl,
                songCount:
                album.songs.length,
                onTap: () {
                  playerNotifier.playQueue(
                    album.songs,
                    startIndex: 0,
                  );
                },
              );
            },
          ),

          const SizedBox(height: 38),

          // =====================================================
          // ALBUMS
          // =====================================================
          Container(
            key: _albumsKey,
            child: _SectionHeader(
              title: 'Albums',
              icon:
              CupertinoIcons
                  .music_albums_fill,
              iconColor:
              Colors.white70,
              trailing:
              '${_albums.length}',
            ),
          ),

          const SizedBox(height: 14),

          ..._albums.map(
                (album) {
              return _AlbumLibraryTile(
                album: album,
                onTap: () {
                  context.push(
                    '/album',
                    extra: album,
                  );
                },
              );
            },
          ),

          const SizedBox(height: 38),

          // =====================================================
          // SONGS
          // =====================================================
          Container(
            key: _songsKey,
            child: _SectionHeader(
              title: 'Songs',
              icon:
              CupertinoIcons.music_note_2,
              iconColor:
              Colors.white70,
              trailing:
              '${allSongs.length}',
            ),
          ),

          const SizedBox(height: 14),

          ...List.generate(
            allSongs.length,
                (index) {
              final song =
              allSongs[index];

              final isCurrent =
                  playerState
                      .currentSong
                      ?.id ==
                      song.id;

              return _SongTile(
                song: song,
                isCurrent:
                isCurrent,
                isPlaying:
                isCurrent &&
                    playerState
                        .isPlaying,
                onTap: () {
                  playerNotifier.playQueue(
                    allSongs,
                    startIndex: index,
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

// ===========================================================
// LIBRARY CATEGORY
// ===========================================================
class _LibraryCategory
    extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _LibraryCategory({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          contentPadding:
          EdgeInsets.zero,
          onTap: onTap,
          leading: SizedBox(
            width: 34,
            child: Icon(
              icon,
              color:
              const Color(
                0xFFFF2D55,
              ),
              size: 25,
            ),
          ),
          title: Text(
            title,
            style:
            const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight:
              FontWeight.w500,
            ),
          ),
          trailing:
          const Icon(
            CupertinoIcons
                .chevron_right,
            color:
            Colors.white30,
            size: 18,
          ),
        ),

        const Divider(
          height: 1,
          indent: 46,
          color:
          Colors.white12,
        ),
      ],
    );
  }
}

// ===========================================================
// NEW PLAYLIST TILE
// ===========================================================
class _NewPlaylistTile
    extends StatelessWidget {
  final VoidCallback onTap;

  const _NewPlaylistTile({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding:
      EdgeInsets.zero,
      onTap: onTap,
      leading: Container(
        width: 64,
        height: 64,
        alignment:
        Alignment.center,
        decoration:
        BoxDecoration(
          color:
          const Color(
            0xFF2C2C2E,
          ),
          borderRadius:
          BorderRadius.circular(
            12,
          ),
        ),
        child: const Icon(
          CupertinoIcons.add,
          color:
          Color(
            0xFFFF2D55,
          ),
          size: 30,
        ),
      ),
      title: const Text(
        'New Playlist',
        style: TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight:
          FontWeight.w600,
        ),
      ),
      subtitle: const Padding(
        padding:
        EdgeInsets.only(
          top: 4,
        ),
        child: Text(
          'Create your own playlist',
          style: TextStyle(
            color:
            Colors.white54,
            fontSize: 13,
          ),
        ),
      ),
      trailing:
      const Icon(
        CupertinoIcons
            .chevron_right,
        color:
        Colors.white30,
        size: 18,
      ),
    );
  }
}

// ===========================================================
// CUSTOM PLAYLIST TILE
// ===========================================================
class _CustomPlaylistTile
    extends StatelessWidget {
  final String title;
  final int songCount;
  final VoidCallback onTap;

  const _CustomPlaylistTile({
    required this.title,
    required this.songCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding:
      EdgeInsets.zero,
      onTap: onTap,
      leading: Container(
        width: 64,
        height: 64,
        alignment:
        Alignment.center,
        decoration:
        BoxDecoration(
          gradient:
          const LinearGradient(
            begin:
            Alignment.topLeft,
            end:
            Alignment.bottomRight,
            colors: [
              Color(
                0xFF5856D6,
              ),
              Color(
                0xFFAF52DE,
              ),
            ],
          ),
          borderRadius:
          BorderRadius.circular(
            12,
          ),
        ),
        child: const Icon(
          CupertinoIcons
              .music_note_2,
          color: Colors.white,
          size: 27,
        ),
      ),
      title: Text(
        title,
        maxLines: 1,
        overflow:
        TextOverflow.ellipsis,
        style:
        const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight:
          FontWeight.w600,
        ),
      ),
      subtitle: Padding(
        padding:
        const EdgeInsets.only(
          top: 4,
        ),
        child: Text(
          '$songCount ${songCount == 1 ? 'song' : 'songs'}',
          style:
          const TextStyle(
            color:
            Colors.white54,
            fontSize: 13,
          ),
        ),
      ),
      trailing: Icon(
        songCount > 0
            ? CupertinoIcons
            .play_circle_fill
            : CupertinoIcons
            .chevron_right,
        color:
        Colors.white38,
        size:
        songCount > 0
            ? 30
            : 18,
      ),
    );
  }
}

// ===========================================================
// STAT CARD
// ===========================================================
class _LibraryStatCard
    extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color accentColor;

  const _LibraryStatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 105,
      padding:
      const EdgeInsets.all(
        16,
      ),
      decoration:
      BoxDecoration(
        color:
        Colors.white.withValues(
          alpha: 0.05,
        ),
        borderRadius:
        BorderRadius.circular(
          18,
        ),
        border: Border.all(
          color:
          Colors.white.withValues(
            alpha: 0.06,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color:
                accentColor,
                size: 20,
              ),

              const Spacer(),

              Text(
                value,
                style:
                const TextStyle(
                  color:
                  Colors.white,
                  fontSize: 22,
                  fontWeight:
                  FontWeight.w700,
                ),
              ),
            ],
          ),

          const Spacer(),

          Text(
            title,
            style:
            const TextStyle(
              color:
              Colors.white70,
              fontSize: 14,
              fontWeight:
              FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ===========================================================
// SECTION HEADER
// ===========================================================
class _SectionHeader
    extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final String? trailing;

  const _SectionHeader({
    required this.title,
    required this.icon,
    required this.iconColor,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: iconColor,
          size: 21,
        ),

        const SizedBox(width: 9),

        Expanded(
          child: Text(
            title,
            style:
            const TextStyle(
              color:
              Colors.white,
              fontSize: 22,
              fontWeight:
              FontWeight.w700,
            ),
          ),
        ),

        if (trailing != null)
          Text(
            trailing!,
            style:
            const TextStyle(
              color:
              Colors.white38,
              fontSize: 14,
            ),
          ),
      ],
    );
  }
}

// ===========================================================
// PLAYLIST TILE
// ===========================================================
class _PlaylistTile
    extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color backgroundColor;
  final VoidCallback? onTap;

  const _PlaylistTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding:
      EdgeInsets.zero,
      leading: Container(
        width: 64,
        height: 64,
        alignment:
        Alignment.center,
        decoration:
        BoxDecoration(
          color:
          backgroundColor,
          borderRadius:
          BorderRadius.circular(
            12,
          ),
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 28,
        ),
      ),
      title: Text(
        title,
        style:
        const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight:
          FontWeight.w600,
        ),
      ),
      subtitle: Padding(
        padding:
        const EdgeInsets.only(
          top: 4,
        ),
        child: Text(
          subtitle,
          style:
          const TextStyle(
            color:
            Colors.white54,
            fontSize: 13,
          ),
        ),
      ),
      trailing:
      const Icon(
        CupertinoIcons
            .play_circle_fill,
        color:
        Colors.white54,
        size: 30,
      ),
    );
  }
}

// ===========================================================
// ARTIST TILE
// ===========================================================
class _ArtistTile
    extends StatelessWidget {
  final String artist;
  final String artworkUrl;
  final int songCount;
  final VoidCallback onTap;

  const _ArtistTile({
    required this.artist,
    required this.artworkUrl,
    required this.songCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          contentPadding:
          const EdgeInsets.symmetric(
            vertical: 5,
          ),
          leading: ClipOval(
            child: Image.network(
              artworkUrl,
              width: 62,
              height: 62,
              fit:
              BoxFit.cover,
              errorBuilder:
                  (
                  context,
                  error,
                  stackTrace,
                  ) {
                return _artistPlaceholder();
              },
            ),
          ),
          title: Text(
            artist,
            style:
            const TextStyle(
              color:
              Colors.white,
              fontSize: 17,
              fontWeight:
              FontWeight.w600,
            ),
          ),
          subtitle: Text(
            '$songCount ${songCount == 1 ? 'song' : 'songs'}',
            style:
            const TextStyle(
              color:
              Colors.white54,
              fontSize: 13,
            ),
          ),
          trailing:
          const Icon(
            CupertinoIcons
                .play_circle_fill,
            color:
            Colors.white54,
            size: 28,
          ),
        ),

        const Divider(
          height: 1,
          indent: 76,
          color:
          Colors.white12,
        ),
      ],
    );
  }

  Widget _artistPlaceholder() {
    return Container(
      width: 62,
      height: 62,
      alignment:
      Alignment.center,
      color:
      const Color(
        0xFF2C2C2E,
      ),
      child:
      const Icon(
        CupertinoIcons
            .person_fill,
        color:
        Colors.white38,
      ),
    );
  }
}

// ===========================================================
// EMPTY CARD
// ===========================================================
class _EmptyLibraryCard
    extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyLibraryCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width:
      double.infinity,
      padding:
      const EdgeInsets.all(
        20,
      ),
      decoration:
      BoxDecoration(
        color:
        Colors.white.withValues(
          alpha: 0.04,
        ),
        borderRadius:
        BorderRadius.circular(
          16,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color:
            Colors.white30,
            size: 30,
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style:
                  const TextStyle(
                    color:
                    Colors.white,
                    fontSize: 15,
                    fontWeight:
                    FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  subtitle,
                  style:
                  const TextStyle(
                    color:
                    Colors.white54,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ===========================================================
// SONG TILE
// ===========================================================
class _SongTile
    extends StatelessWidget {
  final Song song;
  final bool isCurrent;
  final bool isPlaying;
  final VoidCallback onTap;

  const _SongTile({
    required this.song,
    required this.isCurrent,
    required this.isPlaying,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          contentPadding:
          EdgeInsets.zero,
          leading: ClipRRect(
            borderRadius:
            BorderRadius.circular(
              9,
            ),
            child: SongArtwork(
              source: song.artworkUrl,
              width: 54,
              height: 54,
              fit: BoxFit.cover,
              fallback: _songPlaceholder(
                54,
              ),
            ),
          ),
          title: Text(
            song.title,
            maxLines: 1,
            overflow:
            TextOverflow.ellipsis,
            style: TextStyle(
              color:
              isCurrent
                  ? const Color(
                0xFFFF2D55,
              )
                  : Colors.white,
              fontSize: 16,
              fontWeight:
              isCurrent
                  ? FontWeight.w600
                  : FontWeight.normal,
            ),
          ),
          subtitle: Text(
            song.artist,
            maxLines: 1,
            overflow:
            TextOverflow.ellipsis,
            style:
            const TextStyle(
              color:
              Colors.white54,
              fontSize: 13,
            ),
          ),
          trailing:
          isPlaying
              ? const Icon(
            CupertinoIcons
                .waveform,
            color: Color(
              0xFFFF2D55,
            ),
            size: 21,
          )
              : const Icon(
            CupertinoIcons.chevron_right,
            color: Colors.white38,
            size: 18,
          ),
        ),

        const Divider(
          height: 1,
          indent: 66,
          color:
          Colors.white12,
        ),
      ],
    );
  }
}

// ===========================================================
// IMPORTED SONG TILE
// ===========================================================
class _ImportedSongTile extends StatelessWidget {
  final Song song;
  final bool isCurrent;
  final bool isPlaying;
  final VoidCallback onTap;
  final Future<void> Function() onRemove;

  const _ImportedSongTile({
    required this.song,
    required this.isCurrent,
    required this.isPlaying,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          contentPadding: EdgeInsets.zero,
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: SongArtwork(
              source: song.artworkUrl,
              width: 54,
              height: 54,
              fit: BoxFit.cover,
              fallback: Container(
                width: 54,
                height: 54,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF5E5CE6),
                      Color(0xFFAF52DE),
                    ],
                  ),
                ),
                child: const Icon(
                  CupertinoIcons.music_note_2,
                  color: Colors.white,
                  size: 23,
                ),
              ),
            ),
          ),
          title: Text(
            song.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isCurrent
                  ? const Color(0xFFFF2D55)
                  : Colors.white,
              fontSize: 16,
              fontWeight: isCurrent
                  ? FontWeight.w600
                  : FontWeight.normal,
            ),
          ),
          subtitle: Text(
            song.artist,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 13,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isPlaying)
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Icon(
                    CupertinoIcons.waveform,
                    color: Color(0xFFFF2D55),
                    size: 21,
                  ),
                ),
              CupertinoButton(
                padding: const EdgeInsets.all(6),
                minimumSize: const Size(32, 32),
                onPressed: () async {
                  final shouldRemove =
                  await showCupertinoDialog<bool>(
                    context: context,
                    builder: (dialogContext) {
                      return CupertinoAlertDialog(
                        title: const Text(
                          'Remove Song?',
                        ),
                        content: Text(
                          'Remove "${song.title}" from Melody?',
                        ),
                        actions: [
                          CupertinoDialogAction(
                            onPressed: () {
                              Navigator.of(dialogContext)
                                  .pop(false);
                            },
                            child: const Text('Cancel'),
                          ),
                          CupertinoDialogAction(
                            isDestructiveAction: true,
                            onPressed: () {
                              Navigator.of(dialogContext)
                                  .pop(true);
                            },
                            child: const Text('Remove'),
                          ),
                        ],
                      );
                    },
                  );

                  if (shouldRemove != true) {
                    return;
                  }

                  await onRemove();
                },
                child: const Icon(
                  CupertinoIcons.ellipsis,
                  color: Colors.white54,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
        const Divider(
          height: 1,
          indent: 66,
          color: Colors.white12,
        ),
      ],
    );
  }
}

// ===========================================================
// RECENT SONG CARD
// ===========================================================
class _RecentSongCard
    extends StatelessWidget {
  final Song song;
  final bool isCurrent;
  final bool isPlaying;
  final VoidCallback onTap;

  const _RecentSongCard({
    required this.song,
    required this.isCurrent,
    required this.isPlaying,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 145,
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                  BorderRadius.circular(
                    15,
                  ),
                  child: SongArtwork(
                    source: song.artworkUrl,
                    width: 145,
                    height: 145,
                    fit: BoxFit.cover,
                    fallback: _songPlaceholder(
                      145,
                    ),
                  ),
                ),

                if (isCurrent)
                  Positioned.fill(
                    child: Container(
                      decoration:
                      BoxDecoration(
                        borderRadius:
                        BorderRadius.circular(
                          15,
                        ),
                        color:
                        Colors.black.withValues(
                          alpha: 0.25,
                        ),
                      ),
                      alignment:
                      Alignment.center,
                      child: Icon(
                        isPlaying
                            ? CupertinoIcons
                            .waveform
                            : CupertinoIcons
                            .play_fill,
                        color:
                        Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 8),

            Text(
              song.title,
              maxLines: 1,
              overflow:
              TextOverflow.ellipsis,
              style:
              const TextStyle(
                color:
                Colors.white,
                fontSize: 14,
                fontWeight:
                FontWeight.w600,
              ),
            ),

            const SizedBox(height: 2),

            Text(
              song.artist,
              maxLines: 1,
              overflow:
              TextOverflow.ellipsis,
              style:
              const TextStyle(
                color:
                Colors.white54,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===========================================================
// ALBUM TILE
// ===========================================================
class _AlbumLibraryTile
    extends StatelessWidget {
  final Album album;
  final VoidCallback onTap;

  const _AlbumLibraryTile({
    required this.album,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          contentPadding:
          const EdgeInsets.symmetric(
            vertical: 5,
          ),
          leading: ClipRRect(
            borderRadius:
            BorderRadius.circular(
              10,
            ),
            child: Image.network(
              album.imageUrl,
              width: 62,
              height: 62,
              fit:
              BoxFit.cover,
              errorBuilder:
                  (
                  context,
                  error,
                  stackTrace,
                  ) {
                return _songPlaceholder(
                  62,
                );
              },
            ),
          ),
          title: Text(
            album.title,
            maxLines: 1,
            overflow:
            TextOverflow.ellipsis,
            style:
            const TextStyle(
              color:
              Colors.white,
              fontSize: 16,
              fontWeight:
              FontWeight.w600,
            ),
          ),
          subtitle: Text(
            '${album.artist} • ${album.songs.length} songs',
            style:
            const TextStyle(
              color:
              Colors.white54,
              fontSize: 13,
            ),
          ),
          trailing:
          const Icon(
            CupertinoIcons
                .chevron_right,
            color:
            Colors.white30,
            size: 18,
          ),
        ),

        const Divider(
          height: 1,
          indent: 76,
          color:
          Colors.white12,
        ),
      ],
    );
  }
}

// ===========================================================
// PLACEHOLDER
// ===========================================================
Widget _songPlaceholder(
    double size,
    ) {
  return Container(
    width: size,
    height: size,
    alignment:
    Alignment.center,
    color:
    const Color(
      0xFF2C2C2E,
    ),
    child: Icon(
      CupertinoIcons.music_note_2,
      color:
      Colors.white38,
      size:
      size > 100
          ? 42
          : 22,
    ),
  );
}
