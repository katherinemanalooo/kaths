import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import 'package:melody/screens/home/home_screen.dart';
import 'package:melody/screens/library/library_screen.dart';
import 'package:melody/screens/radio/radio_screen.dart';
import 'package:melody/screens/search/search_screen.dart';

import 'package:melody/widgets/appbar/glass_appbar.dart';
import 'package:melody/widgets/navigation/glass_bottom_navigation.dart';
import 'package:melody/widgets/player/mini_player.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
  });

  @override
  State<MainShell> createState() =>
      _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selectedIndex = 0;

  // =========================================================
  // SEARCH
  // =========================================================
  final TextEditingController _searchController =
  TextEditingController();

  String _searchQuery = '';

  final List<String> titles = const [
    'Home',
    'Radio',
    'Library',
    'Search',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // =========================================================
  // SELECT TAB
  // =========================================================
  void _selectTab(int index) {
    if (index == selectedIndex) {
      return;
    }

    // Kapag aalis sa Search,
    // clear muna ang search text.
    if (selectedIndex == 3 && index != 3) {
      _searchController.clear();
      _searchQuery = '';

      FocusManager.instance.primaryFocus
          ?.unfocus();
    }

    setState(() {
      selectedIndex = index;
    });
  }

  // =========================================================
  // SEARCH CHANGED
  // =========================================================
  void _onSearchChanged(String value) {
    if (_searchQuery == value) {
      return;
    }

    setState(() {
      _searchQuery = value;
    });
  }

  // =========================================================
  // USE RECENT SEARCH
  // =========================================================
  void _useRecentSearch(
      String value,
      ) {
    final cleanValue = value.trim();

    if (cleanValue.isEmpty) {
      return;
    }

    _searchController.value =
        TextEditingValue(
          text: cleanValue,
          selection:
          TextSelection.collapsed(
            offset: cleanValue.length,
          ),
        );

    setState(() {
      _searchQuery = cleanValue;
      selectedIndex = 3;
    });
  }

  // =========================================================
  // CLOSE SEARCH
  // =========================================================
  void _closeSearch() {
    _searchController.clear();

    FocusManager.instance.primaryFocus
        ?.unfocus();

    setState(() {
      _searchQuery = '';
      selectedIndex = 0;
    });
  }

  @override
  Widget build(
      BuildContext context,
      ) {
    final List<Widget> pages = [
      const HomeScreen(),
      const RadioScreen(),
      const LibraryScreen(),

      // =====================================================
      // SEARCH SCREEN
      // =====================================================
      SearchScreen(
        query: _searchQuery,
        onRecentSearchSelected:
        _useRecentSearch,
      ),
    ];

    return GlassScaffold(
      edgeFade: false,
      extendBody: true,

      // =======================================================
      // BACKGROUND
      // =======================================================
      background: Container(
        decoration:
        const BoxDecoration(
          gradient:
          LinearGradient(
            begin:
            Alignment.topCenter,
            end:
            Alignment.bottomCenter,
            colors: [
              Color(
                0xFF090709,
              ),
              Color(
                0xFF000000,
              ),
            ],
          ),
        ),
      ),

      // =======================================================
      // CONTENT
      // =======================================================
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            MelodyGlassAppBar(
              title:
              titles[selectedIndex],
              onProfileTap: () {
                context.push(
                  '/profile',
                );
              },
            ),

            Expanded(
              child:
              IndexedStack(
                index:
                selectedIndex,
                children:
                pages,
              ),
            ),
          ],
        ),
      ),

      // =======================================================
      // MINI PLAYER + BOTTOM NAVIGATION
      // =======================================================
      bottomBar: Column(
        mainAxisSize:
        MainAxisSize.min,
        children: [
          const MiniPlayer(),

          GlassBottomNavigation(
            currentIndex:
            selectedIndex,

            onTap:
            _selectTab,

            searchController:
            _searchController,

            onSearchChanged:
            _onSearchChanged,

            onSearchClosed:
            _closeSearch,
          ),
        ],
      ),
    );
  }
}