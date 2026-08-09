import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:melody/providers/app/theme_provider.dart';
import 'package:melody/providers/library/favorites_provider.dart';
import 'package:melody/providers/library/recently_played_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    final favorites =
    ref.watch(favoritesProvider);

    final recentlyPlayed =
    ref.watch(recentlyPlayedProvider);

    final isDark =
        themeMode == ThemeMode.dark;

    return Scaffold(
      backgroundColor: isDark
          ? Colors.black
          : const Color(0xFFF2F2F7),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // =================================================
            // APP BAR
            // =================================================
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  8,
                  5,
                  20,
                  0,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      icon: Icon(
                        CupertinoIcons.chevron_left,
                        color: isDark
                            ? Colors.white
                            : Colors.black,
                        size: 27,
                      ),
                    ),

                    Expanded(
                      child: Text(
                        'Profile',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isDark
                              ? Colors.white
                              : Colors.black,
                          fontSize: 17,
                          fontWeight:
                          FontWeight.w600,
                        ),
                      ),
                    ),

                    const SizedBox(
                      width: 48,
                    ),
                  ],
                ),
              ),
            ),

            // =================================================
            // PROFILE
            // =================================================
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  24,
                  20,
                  0,
                ),
                child: Column(
                  children: [
                    Container(
                      width: 104,
                      height: 104,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF62558C),
                            Color(0xFF33284F),
                          ],
                        ),
                      ),
                      child: const Text(
                        'KM',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight:
                          FontWeight.w700,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    Text(
                      'Katherine',
                      style: TextStyle(
                        color: isDark
                            ? Colors.white
                            : Colors.black,
                        fontSize: 25,
                        fontWeight:
                        FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      'Melody Listener',
                      style: TextStyle(
                        color: isDark
                            ? Colors.white54
                            : Colors.black54,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 26),

                    // =========================================
                    // STATS
                    // =========================================
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            title: 'Favorites',
                            value:
                            '${favorites.length}',
                            icon:
                            CupertinoIcons.heart_fill,
                            iconColor:
                            const Color(
                              0xFFFF2D55,
                            ),
                            isDark: isDark,
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: _StatCard(
                            title: 'Recently Played',
                            value:
                            '${recentlyPlayed.length}',
                            icon:
                            CupertinoIcons.clock_fill,
                            iconColor:
                            const Color(
                              0xFF8E8E93,
                            ),
                            isDark: isDark,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // =================================================
            // SETTINGS
            // =================================================
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                20,
                34,
                20,
                40,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate(
                  [
                    _SectionTitle(
                      title: 'Appearance',
                      isDark: isDark,
                    ),

                    const SizedBox(height: 10),

                    _SettingsCard(
                      isDark: isDark,
                      children: [
                        _SettingsTile(
                          icon:
                          isDark
                              ? CupertinoIcons
                              .moon_fill
                              : CupertinoIcons
                              .sun_max_fill,
                          iconBackground:
                          const Color(
                            0xFF5856D6,
                          ),
                          title: 'Dark Mode',
                          isDark: isDark,
                          trailing:
                          CupertinoSwitch(
                            value: isDark,
                            activeTrackColor:
                            const Color(
                              0xFFFF2D55,
                            ),
                            onChanged: (value) {
                              ref
                                  .read(
                                themeProvider
                                    .notifier,
                              )
                                  .setTheme(
                                value
                                    ? ThemeMode.dark
                                    : ThemeMode.light,
                              );
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    _SectionTitle(
                      title: 'Playback',
                      isDark: isDark,
                    ),

                    const SizedBox(height: 10),

                    _SettingsCard(
                      isDark: isDark,
                      children: [
                        _SettingsTile(
                          icon:
                          CupertinoIcons
                              .speaker_2_fill,
                          iconBackground:
                          const Color(
                            0xFF007AFF,
                          ),
                          title:
                          'Audio Quality',
                          subtitle:
                          'Standard',
                          isDark: isDark,
                          trailing:
                          Icon(
                            CupertinoIcons
                                .chevron_right,
                            color: isDark
                                ? Colors.white24
                                : Colors.black26,
                            size: 18,
                          ),
                          onTap: () {
                            _showAudioQuality(
                              context,
                              isDark,
                            );
                          },
                        ),

                        _SettingsDivider(
                          isDark: isDark,
                        ),

                        _SettingsTile(
                          icon:
                          CupertinoIcons
                              .waveform,
                          iconBackground:
                          const Color(
                            0xFF34C759,
                          ),
                          title:
                          'Sound Check',
                          subtitle:
                          'Normalize volume',
                          isDark: isDark,
                          trailing:
                          CupertinoSwitch(
                            value: false,
                            activeTrackColor:
                            const Color(
                              0xFFFF2D55,
                            ),
                            onChanged: (value) {
                              // UI setting muna.
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    _SectionTitle(
                      title: 'Melody',
                      isDark: isDark,
                    ),

                    const SizedBox(height: 10),

                    _SettingsCard(
                      isDark: isDark,
                      children: [
                        _SettingsTile(
                          icon:
                          CupertinoIcons
                              .info_circle_fill,
                          iconBackground:
                          const Color(
                            0xFF8E8E93,
                          ),
                          title:
                          'About Melody',
                          subtitle:
                          'Version 1.0.0',
                          isDark: isDark,
                          trailing:
                          Icon(
                            CupertinoIcons
                                .chevron_right,
                            color: isDark
                                ? Colors.white24
                                : Colors.black26,
                            size: 18,
                          ),
                          onTap: () {
                            _showAbout(
                              context,
                              isDark,
                            );
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    Center(
                      child: Text(
                        'Melody',
                        style: TextStyle(
                          color: isDark
                              ? Colors.white24
                              : Colors.black26,
                          fontSize: 13,
                          fontWeight:
                          FontWeight.w500,
                        ),
                      ),
                    ),

                    const SizedBox(height: 5),

                    Center(
                      child: Text(
                        'Music is better with Melody.',
                        style: TextStyle(
                          color: isDark
                              ? Colors.white24
                              : Colors.black26,
                          fontSize: 11,
                        ),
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
  }

  // =========================================================
  // AUDIO QUALITY SHEET
  // =========================================================
  void _showAudioQuality(
      BuildContext context,
      bool isDark,
      ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark
          ? const Color(0xFF1C1C1E)
          : Colors.white,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              5,
              20,
              30,
            ),
            child: Column(
              mainAxisSize:
              MainAxisSize.min,
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  'Audio Quality',
                  style: TextStyle(
                    color: isDark
                        ? Colors.white
                        : Colors.black,
                    fontSize: 22,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 18),

                _QualityOption(
                  title: 'Low',
                  subtitle:
                  'Uses less data',
                  selected: false,
                  isDark: isDark,
                ),

                _QualityOption(
                  title: 'Standard',
                  subtitle:
                  'Balanced quality and data',
                  selected: true,
                  isDark: isDark,
                ),

                _QualityOption(
                  title: 'High',
                  subtitle:
                  'Best available quality',
                  selected: false,
                  isDark: isDark,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // =========================================================
  // ABOUT
  // =========================================================
  void _showAbout(
      BuildContext context,
      bool isDark,
      ) {
    showCupertinoDialog(
      context: context,
      builder: (context) {
        return CupertinoAlertDialog(
          title: const Text(
            'Melody',
          ),
          content: const Padding(
            padding: EdgeInsets.only(
              top: 8,
            ),
            child: Text(
              'A music player and streaming application.\n\nVersion 1.0.0',
            ),
          ),
          actions: [
            CupertinoDialogAction(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text(
                'OK',
              ),
            ),
          ],
        );
      },
    );
  }
}

// ===========================================================
// STAT CARD
// ===========================================================
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color iconColor;
  final bool isDark;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(
          alpha: 0.05,
        )
            : Colors.white,
        borderRadius:
        BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(
            alpha: 0.05,
          )
              : Colors.black.withValues(
            alpha: 0.04,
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
                color: iconColor,
                size: 20,
              ),

              const Spacer(),

              Text(
                value,
                style: TextStyle(
                  color: isDark
                      ? Colors.white
                      : Colors.black,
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
            maxLines: 1,
            overflow:
            TextOverflow.ellipsis,
            style: TextStyle(
              color: isDark
                  ? Colors.white60
                  : Colors.black54,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// ===========================================================
// SECTION TITLE
// ===========================================================
class _SectionTitle extends StatelessWidget {
  final String title;
  final bool isDark;

  const _SectionTitle({
    required this.title,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        color: isDark
            ? Colors.white38
            : Colors.black45,
        fontSize: 12,
        fontWeight:
        FontWeight.w600,
        letterSpacing: 0.7,
      ),
    );
  }
}

// ===========================================================
// SETTINGS CARD
// ===========================================================
class _SettingsCard extends StatelessWidget {
  final bool isDark;
  final List<Widget> children;

  const _SettingsCard({
    required this.isDark,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1C1C1E)
            : Colors.white,
        borderRadius:
        BorderRadius.circular(16),
      ),
      child: Column(
        children: children,
      ),
    );
  }
}

// ===========================================================
// SETTINGS TILE
// ===========================================================
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconBackground;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool isDark;

  const _SettingsTile({
    required this.icon,
    required this.iconBackground,
    required this.title,
    required this.isDark,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding:
      const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 3,
      ),
      leading: Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: iconBackground,
          borderRadius:
          BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 19,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDark
              ? Colors.white
              : Colors.black,
          fontSize: 16,
          fontWeight:
          FontWeight.w500,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
        subtitle!,
        style: TextStyle(
          color: isDark
              ? Colors.white38
              : Colors.black45,
          fontSize: 12,
        ),
      ),
      trailing: trailing,
    );
  }
}

// ===========================================================
// DIVIDER
// ===========================================================
class _SettingsDivider
    extends StatelessWidget {
  final bool isDark;

  const _SettingsDivider({
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 62,
      color: isDark
          ? Colors.white12
          : Colors.black12,
    );
  }
}

// ===========================================================
// QUALITY OPTION
// ===========================================================
class _QualityOption
    extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final bool isDark;

  const _QualityOption({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        title,
        style: TextStyle(
          color: isDark
              ? Colors.white
              : Colors.black,
          fontSize: 16,
          fontWeight:
          FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: isDark
              ? Colors.white54
              : Colors.black54,
          fontSize: 13,
        ),
      ),
      trailing: selected
          ? const Icon(
        CupertinoIcons
            .check_mark_circled_solid,
        color: Color(
          0xFFFF2D55,
        ),
        size: 22,
      )
          : null,
    );
  }
}