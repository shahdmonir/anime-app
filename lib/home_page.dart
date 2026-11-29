
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myanime_1/anime.dart';
import 'package:myanime_1/anime_card.dart';
import 'package:myanime_1/anime_service.dart';
import 'package:myanime_1/api_exception.dart';
import 'package:myanime_1/auth_service.dart';
import 'package:myanime_1/favorite_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  final AuthService _authService = AuthService();
  final FavoriteService _favoriteService = FavoriteService();

  final List<Anime> animes = [];
  final Set<String> favoriteIds = {};

  List<Anime> searchResults = [];

  int offset = 0;

  bool isLoading = false;
  bool hasMore = true;
  bool isSearching = false;
  bool isSearchLoading = false;

  String value = 'No data loading';
  String searchError = '';

  @override
  void initState() {
    super.initState();

    debugPrint('Home: initState');

    _getData();
    _loadFavoriteIds();

    _scrollController.addListener(() {
      if (!_scrollController.hasClients) return;

      if (_scrollController.position.pixels + 200 >=
          _scrollController.position.maxScrollExtent) {
        if (!isSearching) {
          _getData();
        }
      }
    });
  }

  Future<void> _loadFavoriteIds() async {
    try {
      final ids = await _favoriteService.getFavoriteIds();

      if (!mounted) return;

      setState(() {
        favoriteIds
          ..clear()
          ..addAll(ids);
      });
    } catch (e) {
      debugPrint('Favorites error: $e');
    }
  }

  Future<void> _toggleFavorite(Anime anime) async {
    try {
      await _favoriteService.toggleFavorite(anime.id);

      if (!mounted) return;

      setState(() {
        if (favoriteIds.contains(anime.id)) {
          favoriteIds.remove(anime.id);
        } else {
          favoriteIds.add(anime.id);
        }
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _logout() async {
    await _authService.logout();

    if (!mounted) return;

    context.go('/login');
  }

  Future<void> _getData() async {
    if (isLoading || !hasMore || isSearching) return;

    setState(() {
      isLoading = true;
      value = 'Loading ...';
    });

    try {
      final page = await AnimeService.getPageData(
        offset: offset,
      );

      if (!mounted) return;

      setState(() {
        animes.addAll(page.animes);
        offset += page.animes.length;
        hasMore = page.hasNext;
        value = 'Data Loaded';
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      if (animes.isEmpty) {
        setState(() {
          value = e.message;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _searchAnime(String query) async {
    final searchText = query.trim();

    if (searchText.isEmpty) {
      _clearSearch();
      return;
    }

    setState(() {
      isSearching = true;
      isSearchLoading = true;
      searchError = '';
      searchResults = [];
    });

    try {
      final results = await AnimeService.searchAllAnime(
        searchText,
      );

      if (!mounted) return;

      setState(() {
        searchResults = results;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        searchError = e.message;
      });
    } finally {
      if (mounted) {
        setState(() {
          isSearchLoading = false;
        });
      }
    }
  }

  void _clearSearch() {
    _searchController.clear();

    setState(() {
      isSearching = false;
      isSearchLoading = false;
      searchResults = [];
      searchError = '';
    });
  }

  Future<void> _refreshData() async {
    if (isLoading) return;

    setState(() {
      animes.clear();
      offset = 0;
      hasMore = true;
      value = 'Refreshing ...';
    });

    await _getData();
  }

  Widget _buildGrid(List<Anime> items) {
    return GridView.builder(
      controller: isSearching ? null : _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(8),
      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
      ),
      itemCount: items.length +
          (!isSearching && isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == items.length) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final anime = items[index];

        return AnimeCard(
          anime: anime,
          isFavorite: favoriteIds.contains(anime.id),
          onFavoritePressed: () => _toggleFavorite(anime),
        );
      },
    );
  }

  Widget _buildSearchBody() {
    if (isSearchLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (searchError.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(searchError),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => _searchAnime(
                _searchController.text,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (searchResults.isEmpty) {
      return Center(
        child: Text(
          'No results for "${_searchController.text.trim()}"',
          textAlign: TextAlign.center,
        ),
      );
    }

    return _buildGrid(searchResults);
  }

  Widget _buildHomeBody() {
    if (animes.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(value, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            if (isLoading)
              const CircularProgressIndicator()
            else
              ElevatedButton(
                onPressed: _getData,
                child: const Text('Retry'),
              ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: _buildGrid(animes),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              child: Center(
                child: Text(
                  'Anime App',
                  style: TextStyle(fontSize: 22),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context);
                context.go('/home');
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Favourites'),
              onTap: () async {
                Navigator.pop(context);

                await context.push('/fav');

                if (!mounted) return;

                await _loadFavoriteIds();
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: _logout,
            ),
          ],
        ),
      ),
      appBar: AppBar(
        title: const Text('Anime Home'),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: _searchAnime,
              decoration: InputDecoration(
                hintText: 'Search anime...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: _clearSearch,
                  icon: const Icon(Icons.clear),
                ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: isSearching
                ? _buildSearchBody()
                : _buildHomeBody(),
          ),
        ],
      ),
    );
  }
}
