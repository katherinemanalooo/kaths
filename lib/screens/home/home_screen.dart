import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:melody/models/album.dart';
import 'package:melody/models/song.dart';
import 'package:melody/providers/library/recently_played_provider.dart';
import 'package:melody/providers/player/player_provider.dart';
import 'package:melody/widgets/cards/album_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({
    super.key,
  });

  // =========================================================
  // BRUNO MARS
  // =========================================================
  static const Album midnightDrive = Album(
    id: 'bruno-thats-what-i-like',
    title: 'That\'s What I Like',
    artist: 'Bruno Mars',
    imageUrl:
    'https://picsum.photos/seed/brunomars/600/600',
    songs: [
      Song(
        id: 'bruno-thats-what-i-like',
        title: 'That\'s What I Like',
        artist: 'Bruno Mars',
        audioUrl:
        'assets/audio/bruno_thats_what_i_like.mp3',
        artworkUrl:
        'https://picsum.photos/seed/brunomars/600/600',
      ),
    ],
  );

  // =========================================================
  // KEHLANI - UNFOLDED
  // =========================================================
  static const Album afterHours = Album(
    id: 'kehlani-unfolded',
    title: '(un)Folded',
    artist: 'Kehlani',
    imageUrl:
    'https://picsum.photos/seed/kehlaniunfolded/600/600',
    songs: [
      Song(
        id: 'kehlani-unfolded',
        title: '(un)Folded',
        artist: 'Kehlani',
        audioUrl:
        'assets/audio/kehlani_unfolded.mp3',
        artworkUrl:
        'https://picsum.photos/seed/kehlaniunfolded/600/600',
      ),
    ],
  );

  // =========================================================
  // KEHLANI - NIGHTS LIKE THIS
  // =========================================================
  static const Album golden = Album(
    id: 'kehlani-nights-like-this',
    title: 'Nights Like This',
    artist: 'Kehlani ft. Ty Dolla \$ign',
    imageUrl:
    'https://picsum.photos/seed/kehlaninights/600/600',
    songs: [
      Song(
        id: 'kehlani-nights-like-this',
        title: 'Nights Like This',
        artist: 'Kehlani ft. Ty Dolla \$ign',
        audioUrl:
        'assets/audio/kehlani_nights_like_this.mp3',
        artworkUrl:
        'https://picsum.photos/seed/kehlaninights/600/600',
      ),
    ],
  );

  @override
  Widget build(
      BuildContext context,
      WidgetRef ref,
      ) {
    final recentlyPlayed =
    ref.watch(
      recentlyPlayedProvider,
    );

    final playerNotifier =
    ref.read(
      playerProvider.notifier,
    );

    return SingleChildScrollView(
      padding:
      const EdgeInsets.fromLTRB(
        20,
        8,
        20,
        190,
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          // ===================================================
          // RECENTLY PLAYED
          // ===================================================
          const Text(
            'Recently Played',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight:
              FontWeight.w700,
            ),
          ),

          const SizedBox(
            height: 14,
          ),

          if (recentlyPlayed.isEmpty)
            Container(
              height: 105,
              width:
              double.infinity,
              padding:
              const EdgeInsets.symmetric(
                horizontal: 18,
              ),
              decoration:
              BoxDecoration(
                color: Colors.white
                    .withValues(
                  alpha: 0.05,
                ),
                borderRadius:
                BorderRadius.circular(
                  16,
                ),
              ),
              child:
              const Row(
                children: [
                  Icon(
                    CupertinoIcons.clock,
                    color:
                    Colors.white38,
                    size: 30,
                  ),
                  SizedBox(
                    width: 14,
                  ),
                  Expanded(
                    child: Text(
                      'Songs you play will appear here.',
                      style:
                      TextStyle(
                        color:
                        Colors.white54,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            SizedBox(
              height: 205,
              child:
              ListView.separated(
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

                  return _RecentlyPlayedCard(
                    song: song,
                    onTap: () {
                      playerNotifier
                          .playQueue(
                        recentlyPlayed,
                        startIndex:
                        index,
                      );
                    },
                  );
                },
              ),
            ),

          const SizedBox(
            height: 30,
          ),

          // ===================================================
          // FEATURED
          // ===================================================
          _buildAlbumSection(
            context,
            title:
            'Featured Music',
            albums: const [
              midnightDrive,
              afterHours,
              golden,
            ],
          ),

          const SizedBox(
            height: 30,
          ),

          // ===================================================
          // POPULAR
          // ===================================================
          _buildAlbumSection(
            context,
            title: 'Popular',
            albums: const [
              golden,
              midnightDrive,
              afterHours,
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================
  // ALBUM SECTION
  // =========================================================
  Widget _buildAlbumSection(
      BuildContext context, {
        required String title,
        required List<Album> albums,
      }) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style:
          const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight:
            FontWeight.w700,
          ),
        ),

        const SizedBox(
          height: 14,
        ),

        SizedBox(
          height: 205,
          child:
          ListView.separated(
            scrollDirection:
            Axis.horizontal,
            itemCount:
            albums.length,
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
              final album =
              albums[index];

              return AlbumCard(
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
        ),
      ],
    );
  }
}

// ===========================================================
// RECENTLY PLAYED CARD
// ===========================================================
class _RecentlyPlayedCard
    extends StatelessWidget {
  final Song song;
  final VoidCallback onTap;

  const _RecentlyPlayedCard({
    required this.song,
    required this.onTap,
  });

  @override
  Widget build(
      BuildContext context,
      ) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 150,
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius:
              BorderRadius.circular(
                16,
              ),
              child:
              song.artworkUrl !=
                  null &&
                  song.artworkUrl!
                      .isNotEmpty
                  ? Image.network(
                song.artworkUrl!,
                width: 150,
                height: 150,
                fit:
                BoxFit.cover,
                errorBuilder:
                    (
                    context,
                    error,
                    stackTrace,
                    ) {
                  return _placeholder();
                },
              )
                  : _placeholder(),
            ),

            const SizedBox(
              height: 8,
            ),

            Text(
              song.title,
              maxLines: 1,
              overflow:
              TextOverflow.ellipsis,
              style:
              const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight:
                FontWeight.w600,
              ),
            ),

            const SizedBox(
              height: 2,
            ),

            Text(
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
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: 150,
      height: 150,
      color:
      const Color(
        0xFF252527,
      ),
      alignment:
      Alignment.center,
      child:
      const Icon(
        CupertinoIcons.music_note_2,
        color:
        Colors.white38,
        size: 48,
      ),
    );
  }
}