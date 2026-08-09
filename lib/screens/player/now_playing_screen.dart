import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:melody/models/song.dart';
import 'package:melody/providers/library/favorites_provider.dart';
import 'package:melody/providers/library/playlists_provider.dart';
import 'package:melody/providers/player/player_provider.dart';
import 'package:melody/widgets/media/song_artwork.dart';

class NowPlayingScreen extends ConsumerWidget {
  const NowPlayingScreen({super.key});

  String _formatDuration(Duration duration) {
    final safeDuration =
    duration.isNegative ? Duration.zero : duration;

    final minutes = safeDuration.inMinutes;
    final seconds = safeDuration.inSeconds.remainder(60);

    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(playerProvider);
    final playerNotifier = ref.read(playerProvider.notifier);

    final favorites = ref.watch(favoritesProvider);
    final favoritesNotifier =
    ref.read(favoritesProvider.notifier);

    final song = playerState.currentSong;

    // =========================================================
    // NOTHING PLAYING
    // =========================================================
    if (song == null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(
                    CupertinoIcons.chevron_down,
                    color: Colors.white,
                  ),
                ),
              ),
              const Expanded(
                child: Center(
                  child: Text(
                    'Nothing Playing',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // =========================================================
    // FAVORITE STATUS
    // =========================================================
    final isFavorite = favorites.any(
          (favoriteSong) => favoriteSong.id == song.id,
    );

    // =========================================================
    // SAFE DURATION
    // =========================================================
    final durationMs =
    playerState.duration.inMilliseconds <= 0
        ? 1
        : playerState.duration.inMilliseconds;

    final positionMs =
    playerState.position.inMilliseconds.clamp(
      0,
      durationMs,
    );

    Duration remainingDuration =
        playerState.duration - playerState.position;

    if (remainingDuration.isNegative) {
      remainingDuration = Duration.zero;
    }

    final hasLyrics =
        song.lyrics != null &&
            song.lyrics!.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // =====================================================
          // BACKGROUND ARTWORK
          // =====================================================
          Positioned.fill(
            child: SongArtwork(
              source: song.artworkUrl,
              fit: BoxFit.cover,
              fallback: const ColoredBox(
                color: Colors.black,
              ),
            ),
          ),

          // =====================================================
          // BLUR + DARK OVERLAY
          // =====================================================
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: 45,
                sigmaY: 45,
              ),
              child: Container(
                color: Colors.black.withValues(
                  alpha: 0.58,
                ),
              ),
            ),
          ),

          // =====================================================
          // CONTENT
          // =====================================================
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                24,
                8,
                24,
                20,
              ),
              child: Column(
                children: [
                  // =================================================
                  // TOP BAR
                  // =================================================
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(
                          CupertinoIcons.chevron_down,
                          color: Colors.white,
                          size: 27,
                        ),
                      ),

                      const Spacer(),

                      const Text(
                        'Now Playing',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const Spacer(),

                      IconButton(
                        onPressed: () {
                          _showSongMenu(
                            context,
                            ref,
                            song,
                          );
                        },
                        icon: const Icon(
                          CupertinoIcons.ellipsis_circle,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // =================================================
                  // ALBUM ARTWORK
                  // =================================================
                  Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                          constraints:
                          const BoxConstraints(
                            maxWidth: 340,
                            maxHeight: 340,
                          ),
                          decoration: BoxDecoration(
                            borderRadius:
                            BorderRadius.circular(
                              24,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color:
                                Colors.black.withValues(
                                  alpha: 0.35,
                                ),
                                blurRadius: 35,
                                offset:
                                const Offset(0, 18),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius:
                            BorderRadius.circular(
                              24,
                            ),
                            child: SongArtwork(
                              source: song.artworkUrl,
                              fit: BoxFit.cover,
                              fallback: _artworkPlaceholder(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 26),

                  // =================================================
                  // SONG TITLE + ARTIST + FAVORITE
                  // =================================================
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              song.title,
                              maxLines: 1,
                              overflow:
                              TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight:
                                FontWeight.w700,
                                letterSpacing: -0.5,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              song.artist,
                              maxLines: 1,
                              overflow:
                              TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white60,
                                fontSize: 17,
                                fontWeight:
                                FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Favorite
                      IconButton(
                        onPressed: () {
                          favoritesNotifier
                              .toggleFavorite(song);
                        },
                        icon: Icon(
                          isFavorite
                              ? CupertinoIcons.heart_fill
                              : CupertinoIcons.heart,
                          color: isFavorite
                              ? const Color(0xFFFF2D55)
                              : Colors.white,
                          size: 27,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  // =================================================
                  // SEEK BAR
                  // =================================================
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 4,
                      activeTrackColor: Colors.white,
                      inactiveTrackColor:
                      Colors.white24,
                      thumbColor: Colors.white,
                      overlayColor: Colors.white12,
                      thumbShape:
                      const RoundSliderThumbShape(
                        enabledThumbRadius: 6,
                      ),
                      overlayShape:
                      const RoundSliderOverlayShape(
                        overlayRadius: 14,
                      ),
                    ),
                    child: Slider(
                      min: 0,
                      max: durationMs.toDouble(),
                      value: positionMs.toDouble(),
                      onChanged: (value) {
                        playerNotifier.seek(
                          Duration(
                            milliseconds:
                            value.toInt(),
                          ),
                        );
                      },
                    ),
                  ),

                  // =================================================
                  // TIME
                  // =================================================
                  Padding(
                    padding:
                    const EdgeInsets.symmetric(
                      horizontal: 4,
                    ),
                    child: Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatDuration(
                            playerState.position,
                          ),
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                          ),
                        ),

                        Text(
                          '-${_formatDuration(
                            remainingDuration,
                          )}',
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // =================================================
                  // PLAYER CONTROLS
                  // =================================================
                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceEvenly,
                    children: [
                      // Shuffle
                      IconButton(
                        onPressed: () {
                          playerNotifier.toggleShuffle();
                        },
                        icon: Icon(
                          CupertinoIcons.shuffle,
                          color:
                          playerState.isShuffleEnabled
                              ? const Color(
                            0xFFFF2D55,
                          )
                              : Colors.white70,
                          size: 23,
                        ),
                      ),

                      // Previous
                      IconButton(
                        onPressed:
                        playerState.isLoading
                            ? null
                            : () {
                          playerNotifier
                              .previous();
                        },
                        icon: Icon(
                          CupertinoIcons
                              .backward_end_fill,
                          color:
                          playerState.isLoading
                              ? Colors.white30
                              : Colors.white,
                          size: 38,
                        ),
                      ),

                      // Play / Pause
                      SizedBox(
                        width: 74,
                        height: 74,
                        child:
                        playerState.isLoading
                            ? const Padding(
                          padding:
                          EdgeInsets.all(
                            22,
                          ),
                          child:
                          CircularProgressIndicator(
                            strokeWidth: 3,
                            color:
                            Colors.white,
                          ),
                        )
                            : IconButton(
                          onPressed: () {
                            playerNotifier
                                .togglePlayPause();
                          },
                          icon: Icon(
                            playerState
                                .isPlaying
                                ? CupertinoIcons
                                .pause_fill
                                : CupertinoIcons
                                .play_fill,
                            color:
                            Colors.white,
                            size: 48,
                          ),
                        ),
                      ),

                      // Next
                      IconButton(
                        onPressed:
                        playerState.isLoading
                            ? null
                            : () {
                          playerNotifier
                              .next();
                        },
                        icon: Icon(
                          CupertinoIcons
                              .forward_end_fill,
                          color:
                          playerState.isLoading
                              ? Colors.white30
                              : Colors.white,
                          size: 38,
                        ),
                      ),

                      // Repeat
                      IconButton(
                        onPressed: () {
                          playerNotifier.toggleRepeat();
                        },
                        icon: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Icon(
                              CupertinoIcons.repeat,
                              color:
                              playerState.repeatMode ==
                                  PlayerRepeatMode
                                      .off
                                  ? Colors.white70
                                  : const Color(
                                0xFFFF2D55,
                              ),
                              size: 23,
                            ),

                            if (playerState.repeatMode ==
                                PlayerRepeatMode.one)
                              const Positioned(
                                right: -4,
                                top: -6,
                                child: Text(
                                  '1',
                                  style: TextStyle(
                                    color: Color(
                                      0xFFFF2D55,
                                    ),
                                    fontSize: 10,
                                    fontWeight:
                                    FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // =================================================
                  // LOWER CONTROLS
                  // =================================================
                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    children: [
                      // =================================================
                      // LYRICS
                      // =================================================
                      IconButton(
                        onPressed: () {
                          _showLyrics(
                            context,
                            song.title,
                            song.artist,
                            song.lyrics,
                          );
                        },
                        icon: Icon(
                          CupertinoIcons.quote_bubble,
                          color: hasLyrics
                              ? Colors.white
                              : Colors.white38,
                          size: 24,
                        ),
                      ),

                      // Queue
                      IconButton(
                        onPressed: () {
                          _showQueue(
                            context,
                            ref,
                          );
                        },
                        icon: const Icon(
                          CupertinoIcons.list_bullet,
                          color: Colors.white70,
                          size: 25,
                        ),
                      ),
                    ],
                  ),

                  // =================================================
                  // PLAYBACK ERROR
                  // =================================================
                  if (playerState.errorMessage != null) ...[
                    const SizedBox(height: 5),

                    Text(
                      playerState.errorMessage!,
                      maxLines: 1,
                      overflow:
                      TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================
  // ARTWORK PLACEHOLDER
  // ===========================================================
  Widget _artworkPlaceholder() {
    return Container(
      color: const Color(0xFF2C2C2E),
      alignment: Alignment.center,
      child: const Icon(
        CupertinoIcons.music_note_2,
        color: Colors.white38,
        size: 90,
      ),
    );
  }

  // ===========================================================
  // SONG MENU
  // ===========================================================
  void _showSongMenu(
      BuildContext context,
      WidgetRef ref,
      Song song,
      ) {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (popupContext) {
        return CupertinoActionSheet(
          title: Text(song.title),
          message: Text(song.artist),
          actions: [
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.of(popupContext).pop();

                _showAddToPlaylist(
                  context,
                  ref,
                  song,
                );
              },
              child: const Text(
                'Add to Playlist',
              ),
            ),
          ],
          cancelButton: CupertinoActionSheetAction(
            onPressed: () {
              Navigator.of(popupContext).pop();
            },
            child: const Text(
              'Cancel',
            ),
          ),
        );
      },
    );
  }

  // ===========================================================
  // ADD CURRENT SONG TO PLAYLIST
  // ===========================================================
  void _showAddToPlaylist(
      BuildContext context,
      WidgetRef ref,
      Song song,
      ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1C1C1E),
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Consumer(
          builder: (
              consumerContext,
              ref,
              child,
              ) {
            final playlists = ref.watch(
              playlistsProvider,
            );

            final playlistsNotifier = ref.read(
              playlistsProvider.notifier,
            );

            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight:
                  MediaQuery.of(consumerContext).size.height *
                      0.72,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        4,
                        20,
                        14,
                      ),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Add to Playlist',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight:
                              FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            song.title,
                            maxLines: 1,
                            overflow:
                            TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(
                      height: 1,
                      color: Colors.white12,
                    ),
                    ListTile(
                      contentPadding:
                      const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 4,
                      ),
                      onTap: () {
                        Navigator.of(sheetContext).pop();

                        _showCreatePlaylistForSong(
                          context,
                          ref,
                          song,
                        );
                      },
                      leading: Container(
                        width: 52,
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFF2C2C2E,
                          ),
                          borderRadius:
                          BorderRadius.circular(
                            10,
                          ),
                        ),
                        child: const Icon(
                          CupertinoIcons.add,
                          color: Color(
                            0xFFFF2D55,
                          ),
                          size: 25,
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
                      subtitle: const Text(
                        'Create a new playlist',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 13,
                        ),
                      ),
                      trailing: const Icon(
                        CupertinoIcons.chevron_right,
                        color: Colors.white30,
                        size: 18,
                      ),
                    ),
                    const Divider(
                      height: 1,
                      indent: 84,
                      color: Colors.white12,
                    ),
                    if (playlists.isEmpty)
                      const Flexible(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: 40,
                            horizontal: 20,
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize:
                              MainAxisSize.min,
                              children: [
                                Icon(
                                  CupertinoIcons
                                      .music_note_list,
                                  color: Colors.white24,
                                  size: 42,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'No Playlists Yet',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight:
                                    FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 5),
                                Text(
                                  'Create a playlist to save this song.',
                                  textAlign:
                                  TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white54,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          padding:
                          const EdgeInsets.only(
                            bottom: 25,
                          ),
                          itemCount: playlists.length,
                          separatorBuilder: (
                              context,
                              index,
                              ) {
                            return const Divider(
                              height: 1,
                              indent: 84,
                              color: Colors.white12,
                            );
                          },
                          itemBuilder: (
                              context,
                              index,
                              ) {
                            final playlist =
                            playlists[index];

                            final alreadyAdded =
                            playlist.songs.any(
                                  (item) =>
                              item.id == song.id,
                            );

                            return ListTile(
                              contentPadding:
                              const EdgeInsets
                                  .symmetric(
                                horizontal: 20,
                                vertical: 4,
                              ),
                              onTap: alreadyAdded
                                  ? null
                                  : () async {
                                await playlistsNotifier
                                    .addSong(
                                  playlist.id,
                                  song,
                                );

                                if (!sheetContext
                                    .mounted) {
                                  return;
                                }

                                Navigator.of(
                                  sheetContext,
                                ).pop();
                              },
                              leading: Container(
                                width: 52,
                                height: 52,
                                alignment:
                                Alignment.center,
                                decoration:
                                BoxDecoration(
                                  gradient:
                                  const LinearGradient(
                                    begin: Alignment
                                        .topLeft,
                                    end: Alignment
                                        .bottomRight,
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
                                    10,
                                  ),
                                ),
                                child: const Icon(
                                  CupertinoIcons
                                      .music_note_2,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),
                              title: Text(
                                playlist.name,
                                maxLines: 1,
                                overflow:
                                TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: alreadyAdded
                                      ? Colors.white38
                                      : Colors.white,
                                  fontSize: 16,
                                  fontWeight:
                                  FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                alreadyAdded
                                    ? 'Already added'
                                    : '${playlist.songs.length} ${playlist.songs.length == 1 ? 'song' : 'songs'}',
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 13,
                                ),
                              ),
                              trailing: Icon(
                                alreadyAdded
                                    ? CupertinoIcons
                                    .check_mark_circled_solid
                                    : CupertinoIcons
                                    .add_circled,
                                color: alreadyAdded
                                    ? const Color(
                                  0xFFFF2D55,
                                )
                                    : Colors.white54,
                                size: 25,
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ===========================================================
  // CREATE PLAYLIST AND ADD CURRENT SONG
  // ===========================================================
  void _showCreatePlaylistForSong(
      BuildContext context,
      WidgetRef ref,
      Song song,
      ) {
    final controller = TextEditingController();

    showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) {
        return CupertinoAlertDialog(
          title: const Text(
            'New Playlist',
          ),
          content: Padding(
            padding: const EdgeInsets.only(
              top: 12,
            ),
            child: CupertinoTextField(
              controller: controller,
              autofocus: true,
              placeholder: 'Playlist Name',
              textCapitalization:
              TextCapitalization.words,
              clearButtonMode:
              OverlayVisibilityMode.editing,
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

                final notifier = ref.read(
                  playlistsProvider.notifier,
                );

                await notifier.createPlaylist(
                  name,
                );

                final updated = ref.read(
                  playlistsProvider,
                );

                if (updated.isNotEmpty) {
                  final createdPlaylist =
                      updated.last;

                  await notifier.addSong(
                    createdPlaylist.id,
                    song,
                  );
                }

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
    ).whenComplete(
      controller.dispose,
    );
  }

  // ===========================================================
  // LYRICS
  // ===========================================================
  void _showLyrics(
      BuildContext context,
      String title,
      String artist,
      String? lyrics,
      ) {
    final hasLyrics =
        lyrics != null && lyrics.trim().isNotEmpty;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1C1C1E),
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: SizedBox(
            height:
            MediaQuery.of(context).size.height *
                0.78,
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    24,
                    2,
                    24,
                    18,
                  ),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Lyrics',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        title,
                        maxLines: 1,
                        overflow:
                        TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight:
                          FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 3),

                      Text(
                        artist,
                        maxLines: 1,
                        overflow:
                        TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),

                const Divider(
                  height: 1,
                  color: Colors.white12,
                ),

                // Lyrics content
                Expanded(
                  child: hasLyrics
                      ? SingleChildScrollView(
                    padding:
                    const EdgeInsets.fromLTRB(
                      24,
                      26,
                      24,
                      60,
                    ),
                    child: Text(
                      lyrics,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        height: 1.65,
                        fontWeight:
                        FontWeight.w600,
                        letterSpacing: -0.2,
                      ),
                    ),
                  )
                      : const Center(
                    child: Column(
                      mainAxisSize:
                      MainAxisSize.min,
                      children: [
                        Icon(
                          CupertinoIcons
                              .quote_bubble,
                          color:
                          Colors.white24,
                          size: 52,
                        ),

                        SizedBox(height: 16),

                        Text(
                          'Lyrics Not Available',
                          style: TextStyle(
                            color:
                            Colors.white,
                            fontSize: 19,
                            fontWeight:
                            FontWeight.w600,
                          ),
                        ),

                        SizedBox(height: 7),

                        Text(
                          'No lyrics were added for this song.',
                          textAlign:
                          TextAlign.center,
                          style: TextStyle(
                            color:
                            Colors.white54,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ===========================================================
  // QUEUE
  // ===========================================================
  void _showQueue(
      BuildContext context,
      WidgetRef ref,
      ) {
    showModalBottomSheet(
      context: context,
      backgroundColor:
      const Color(0xFF1C1C1E),
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        return Consumer(
          builder: (
              context,
              ref,
              child,
              ) {
            final state =
            ref.watch(playerProvider);

            final notifier =
            ref.read(
              playerProvider.notifier,
            );

            if (state.queue.isEmpty) {
              return const SafeArea(
                child: SizedBox(
                  height: 230,
                  child: Center(
                    child: Text(
                      'Queue is empty',
                      style: TextStyle(
                        color:
                        Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              );
            }

            return SafeArea(
              child: SizedBox(
                height:
                MediaQuery.of(context)
                    .size
                    .height *
                    0.55,
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding:
                      EdgeInsets.fromLTRB(
                        20,
                        5,
                        20,
                        14,
                      ),
                      child: Text(
                        'Up Next',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                    ),

                    Expanded(
                      child:
                      ListView.separated(
                        itemCount:
                        state.queue.length,

                        separatorBuilder:
                            (context, index) {
                          return const Divider(
                            height: 1,
                            indent: 65,
                            color:
                            Colors.white12,
                          );
                        },

                        itemBuilder:
                            (context, index) {
                          final queueSong =
                          state.queue[index];

                          final isCurrent =
                              index ==
                                  state.currentIndex;

                          return ListTile(
                            contentPadding:
                            const EdgeInsets
                                .symmetric(
                              horizontal: 20,
                            ),

                            leading: SizedBox(
                              width: 28,
                              child: Center(
                                child:
                                isCurrent
                                    ? const Icon(
                                  CupertinoIcons
                                      .waveform,
                                  color:
                                  Color(
                                    0xFFFF2D55,
                                  ),
                                  size:
                                  21,
                                )
                                    : Text(
                                  '${index + 1}',
                                  style:
                                  const TextStyle(
                                    color:
                                    Colors.white54,
                                  ),
                                ),
                              ),
                            ),

                            title: Text(
                              queueSong.title,
                              maxLines: 1,
                              overflow:
                              TextOverflow
                                  .ellipsis,
                              style: TextStyle(
                                color:
                                isCurrent
                                    ? const Color(
                                  0xFFFF2D55,
                                )
                                    : Colors
                                    .white,
                                fontWeight:
                                isCurrent
                                    ? FontWeight
                                    .w600
                                    : FontWeight
                                    .normal,
                              ),
                            ),

                            subtitle: Text(
                              queueSong.artist,
                              maxLines: 1,
                              overflow:
                              TextOverflow
                                  .ellipsis,
                              style:
                              const TextStyle(
                                color:
                                Colors.white54,
                              ),
                            ),

                            trailing:
                            isCurrent
                                ? const Icon(
                              CupertinoIcons
                                  .speaker_2_fill,
                              color: Color(
                                0xFFFF2D55,
                              ),
                              size: 18,
                            )
                                : null,

                            onTap: () {
                              notifier.playQueue(
                                state.queue,
                                startIndex:
                                index,
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}