class Actor {
  final String name;
  final String role;
  final String imageUrl;

  const Actor({
    required this.name,
    required this.role,
    this.imageUrl = '',
  });
}

class Movie {
  final String title;
  final String genre;
  final String posterUrl;
  final String backdropUrl;
  final String synopsis;
  final String duration;
  final String language;
  final String director;
  final String studio;
  final String trailerUrl;
  final double rating;
  final int releaseYear;
  final int reviewCount;
  final List<String> relatedTitles;
  final List<Actor> cast;

  const Movie({
    required this.title,
    required this.genre,
    required this.posterUrl,
    this.backdropUrl = '',
    this.synopsis = '',
    this.duration = '0 min',
    this.language = 'English',
    this.director = 'Unknown',
    this.studio = 'Unknown',
    this.trailerUrl = '',
    this.rating = 0.0,
    this.releaseYear = 2024,
    this.reviewCount = 0,
    this.relatedTitles = const [],
    this.cast = const [],
  });
}
