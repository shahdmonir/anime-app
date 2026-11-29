
class Anime {
  final String id;
  final String name;
  final String desc;
  final String image;
  final String rating;
  final int episodeCount;

  const Anime({
    required this.id,
    required this.name,
    required this.desc,
    required this.image,
    required this.rating,
    required this.episodeCount,
  });

  factory Anime.fromJson(Map<String, dynamic> data) {
    final rawAttributes = data['attributes'];

    final Map<String, dynamic> attributes =
        rawAttributes is Map
            ? Map<String, dynamic>.from(rawAttributes)
            : {};

    final rawCoverImage = attributes['coverImage'];
    final rawPosterImage = attributes['posterImage'];

    final Map<String, dynamic> coverImage =
        rawCoverImage is Map
            ? Map<String, dynamic>.from(rawCoverImage)
            : {};

    final Map<String, dynamic> posterImage =
        rawPosterImage is Map
            ? Map<String, dynamic>.from(rawPosterImage)
            : {};

    final description =
        attributes['description']?.toString().trim() ?? '';

    final image =
        coverImage['original']?.toString() ??
        coverImage['large']?.toString() ??
        posterImage['medium']?.toString() ??
        '';

    final episodeCountValue = attributes['episodeCount'];

    return Anime(
      id: data['id']?.toString() ?? 'N/A',

      name: attributes['canonicalTitle']?.toString() ?? 'Unknown Anime',

      desc: description.isEmpty ? 'No description' : description,

      image: image.isEmpty ? '' : image,

      rating: attributes['averageRating']?.toString() ?? 'N/A',

      episodeCount: episodeCountValue is num
          ? episodeCountValue.toInt()
          : 0,
    );
  }
}
