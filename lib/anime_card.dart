
import 'package:flutter/material.dart';
import 'package:myanime_1/anime.dart';

class AnimeCard extends StatelessWidget {
  final Anime anime;
  final bool isFavorite;
  final VoidCallback onFavoritePressed;

  const AnimeCard({
    super.key,
    required this.anime,
    required this.isFavorite,
    required this.onFavoritePressed,
  });

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    final imageWidth = width / 4;
    final imageHeight = height / 4;

    final rating = anime.rating.trim().isEmpty
        ? 'N/A'
        : anime.rating;

    final description = anime.desc.trim().isEmpty
        ? 'No description'
        : anime.desc;

    Widget imagePlaceholder() {
      return Container(
        width: imageWidth,
        height: imageHeight,
        color: Colors.grey.shade300,
        child: const Icon(
          Icons.image_not_supported,
          size: 40,
          color: Colors.grey,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Theme.of(context).colorScheme.onPrimary,
        border: Border.all(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              anime.image.trim().isEmpty
                  ? imagePlaceholder()
                  : Image.network(
                      anime.image,
                      fit: BoxFit.cover,
                      width: imageWidth,
                      height: imageHeight,
                      webHtmlElementStrategy:
                          WebHtmlElementStrategy.prefer,
                      errorBuilder: (context, error, stackTrace) {
                        return imagePlaceholder();
                      },
                    ),

              Positioned(
                top: 5,
                left: 5,
                child: IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.all(3),
                  ),
                  onPressed: onFavoritePressed,
                  icon: Icon(
                    isFavorite
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: isFavorite
                        ? Colors.red
                        : Colors.grey,
                  ),
                ),
              ),

              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    color: Colors.red,
                  ),
                  child: Text(
                    rating,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),

          Text(
            anime.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),

          Text(
            description,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
