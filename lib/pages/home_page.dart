// home_page.dart
import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../data/nolan_movies.dart';
import 'movie_detail_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const _HomeContent();
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent();

  static const Color black = Color(0xFF1A1A1A);
  static const Color darkGray = Color(0xFF333333);
  static const Color mediumGray = Color(0xFF666666);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(builder: (context, constraints) {
        final mobile = constraints.maxWidth < 600;
        final pad = mobile ? 16.0 : 32.0;

        return SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // HEADER
            Padding(
              padding: EdgeInsets.fromLTRB(pad, 16, pad, 8),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('CINEFRAME', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: black)),
                Container(width: 36, height: 36, decoration: const BoxDecoration(color: darkGray, shape: BoxShape.circle),
                  child: const Icon(Icons.person, color: Colors.white, size: 20)),
              ]),
            ),

            // HERO BANNER
            Padding(
              padding: EdgeInsets.symmetric(horizontal: pad),
              child: Container(
                height: mobile ? 160 : 200, width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF1A1A1A), Color(0xFF444444)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 12, offset: const Offset(0, 4))],
                ),
                child: Stack(children: [
                  Positioned(right: -20, bottom: -20, child: Icon(Icons.movie_filter, size: 140, color: Colors.white.withValues(alpha: 0.08))),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Text('Selamat Datang di', style: TextStyle(color: Colors.white70, fontSize: 14)),
                      const SizedBox(height: 4),
                      const Text('CINEFRAME', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 2)),
                      const SizedBox(height: 8),
                      Text('Jelajahi film-film terbaik\nChristopher Nolan', style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13, height: 1.4)),
                    ]),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 24),

            // SECTION: Film Terbaru (Horizontal)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: pad),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Film Terbaru', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: black)),
                Text('Lihat semua', style: TextStyle(fontSize: 13, color: mediumGray, fontWeight: FontWeight.w500)),
              ]),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: mobile ? 200 : 240,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: pad),
                itemCount: nolanMovies.length,
                itemBuilder: (_, i) {
                  final m = nolanMovies[i];
                  return GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MovieDetailPage(movie: m))),
                    child: Container(
                      width: mobile ? 130 : 160, margin: const EdgeInsets.only(right: 14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(10),
                          child: Container(color: darkGray, child: Image.network(m.posterUrl, fit: BoxFit.cover)))),
                        const SizedBox(height: 8),
                        Text(m.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: black), maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        Text(m.genre, style: const TextStyle(fontSize: 11, color: mediumGray)),
                      ]),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // SECTION: Semua Film (Vertical)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: pad),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Semua Film', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: black)),
                Text('${nolanMovies.length} film', style: const TextStyle(fontSize: 13, color: mediumGray)),
              ]),
            ),
            const SizedBox(height: 12),
            ...List.generate(nolanMovies.length, (i) {
              final m = nolanMovies[i];
              return _MovieListItem(movie: m, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MovieDetailPage(movie: m))));
            }),
            const SizedBox(height: 24),
          ]),
        );
      }),
    );
  }
}

class _MovieListItem extends StatelessWidget {
  final Movie movie;
  final VoidCallback onTap;
  const _MovieListItem({required this.movie, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))]),
        child: Row(children: [
          ClipRRect(borderRadius: BorderRadius.circular(8),
            child: Container(width: 60, height: 80, color: const Color(0xFF333333),
              child: Image.network(movie.posterUrl, fit: BoxFit.cover,
                errorBuilder: (_, e, s) => Container(color: const Color(0xFF555555),
                  child: const Center(child: Icon(Icons.movie, color: Colors.white38, size: 28)))))),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(movie.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A)), maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(4)),
              child: Text(movie.genre, style: const TextStyle(fontSize: 11, color: Color(0xFF666666)))),
            const SizedBox(height: 4),
            Text(movie.releaseYear.toString(), style: const TextStyle(fontSize: 12, color: Color(0xFF666666))),
          ])),
          const Icon(Icons.chevron_right, color: Color(0xFFE0E0E0)),
        ]),
      ),
    );
  }
}
