// movie_page.dart
import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../data/nolan_movies.dart';
import 'movie_detail_page.dart';

class MoviePage extends StatelessWidget {
  const MoviePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(builder: (context, constraints) {
        final mobile = constraints.maxWidth < 600;
        final desktop = constraints.maxWidth >= 900;
        final pad = mobile ? 16.0 : 32.0;
        final cols = desktop ? 4 : (mobile ? 2 : 3);

        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: pad, vertical: 12),
            child: const Text('CINEFRAME', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Color(0xFF1A1A1A))),
          ),
          Divider(height: 1, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: pad),
            child: Row(children: [
              ClipRRect(borderRadius: BorderRadius.circular(6),
                child: Container(width: 50, height: 50, color: const Color(0xFF333333),
                  child: Image.network('https://image.tmdb.org/t/p/w200/xuAIuYSmsUzKlUMBFGVZaWsY3DZ.jpg', fit: BoxFit.cover))),
              const SizedBox(width: 16),
              const Text('Christopher Nolan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Color(0xFF1A1A1A))),
            ]),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: pad),
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols, crossAxisSpacing: 16, mainAxisSpacing: 20, childAspectRatio: desktop ? 0.7 : 0.62),
                itemCount: nolanMovies.length,
                itemBuilder: (_, i) => MovieCard(
                  movie: nolanMovies[i],
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MovieDetailPage(movie: nolanMovies[i]))),
                ),
              ),
            ),
          ),
        ]);
      }),
    );
  }
}

class MovieCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback onTap;
  const MovieCard({super.key, required this.movie, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(
        child: ClipRRect(borderRadius: BorderRadius.circular(8),
          child: Container(
            decoration: BoxDecoration(color: const Color(0xFF333333),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 6, offset: const Offset(0, 3))]),
            child: Image.network(movie.posterUrl, fit: BoxFit.cover),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.grey.shade300, width: 1)),
        child: Center(child: Text(movie.genre, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF1A1A1A)))),
      ),
    ]),
  );
}
