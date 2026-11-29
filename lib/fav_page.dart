
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myanime_1/anime.dart';
import 'package:myanime_1/anime_card.dart';
import 'package:myanime_1/anime_service.dart';
import 'package:myanime_1/api_exception.dart';
import 'package:myanime_1/favorite_service.dart';

class FavPage extends StatefulWidget {
  const FavPage({super.key});

  @override
  State<FavPage> createState() => _FavPageState();
}

class _FavPageState extends State<FavPage> {
  final FavoriteService _favoriteService = FavoriteService();

  List<Anime> favorites = [];

  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final ids = await _favoriteService.getFavoriteIds();

      if (!mounted) return;

      if (ids.isEmpty) {
        setState(() {
          favorites = [];
          isLoading = false;
        });
        return;
      }

      final result = await AnimeService.getFavorites(ids);

      if (!mounted) return;

      setState(() {
        favorites = result;
        isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.message;
        isLoading = false;
      });
    }
  }

  Future<void> _removeFavorite(Anime anime) async {
    try {
      await _favoriteService.removeFavorite(anime.id);

      if (!mounted) return;

      setState(() {
        favorites.removeWhere(
          (item) => item.id == anime.id,
        );
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  void _goHome() {
    Navigator.pop(context);

    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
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
              onTap: _goHome,
            ),
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Favourites'),
              onTap: () {
                Navigator.pop(context);
                _loadFavorites();
              },
            ),
          ],
        ),
      ),
      appBar: AppBar(
        title: const Text('Favourites'),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : errorMessage.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(errorMessage),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _loadFavorites,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : favorites.isEmpty
                  ? const Center(
                      child: Text('No favourites yet'),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(8),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                      ),
                      itemCount: favorites.length,
                      itemBuilder: (context, index) {
                        final anime = favorites[index];

                        return AnimeCard(
                          anime: anime,
                          isFavorite: true,
                          onFavoritePressed: () {
                            _removeFavorite(anime);
                          },
                        );
                      },
                    ),
    );
  }
}
