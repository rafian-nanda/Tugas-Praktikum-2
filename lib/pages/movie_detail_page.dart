import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../widgets/app_header.dart';
import '../widgets/common_widgets.dart';
import 'movie_more_details_page.dart';

class MovieDetailPage extends StatelessWidget {
  final Movie movie;
  const MovieDetailPage({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final pad = constraints.maxWidth < 600 ? 16.0 : 32.0;
            return Column(
              children: [
                AppHeader(horizontalPadding: pad, canPop: true),
                Container(height: 1, color: Colors.grey.shade300),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: pad, vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildBackdrop(constraints.maxWidth < 600),
                        const SizedBox(height: 24),
                        Text(movie.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A))),
                        const SizedBox(height: 4),
                        Text(movie.genre, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                        const SizedBox(height: 16),
                        _buildInfoChips(),
                        const SizedBox(height: 20),
                        _sectionTitle('Sinopsis'),
                        const SizedBox(height: 8),
                        _buildSynopsis(),
                        const SizedBox(height: 20),
                        _sectionTitle('Judul Terkait'),
                        const SizedBox(height: 8),
                        ...movie.relatedTitles.map((t) => RelatedTitleRow(title: t)),
                        const SizedBox(height: 24),
                        PrimaryButton(label: 'WATCH TRAILER', onTap: () => _showTrailerSnack(context)),
                        const SizedBox(height: 12),
                        SecondaryButton(label: 'MORE DETAILS', onTap: () => _navigateToMoreDetails(context)),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBackdrop(bool isMobile) {
    return Hero(
      tag: 'poster_${movie.title}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: AspectRatio(
          aspectRatio: isMobile ? 2 / 3 : 16 / 9,
          child: Container(
            color: const Color(0xFF333333),
            child: Image.network(
              isMobile ? movie.posterUrl : movie.backdropUrl,
              fit: BoxFit.cover,
              loadingBuilder: (c, child, p) => p == null ? child : const Center(child: SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white70))),
              errorBuilder: (c, e, s) => Center(child: Text(movie.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChips() {
    return Wrap(
      spacing: 8, runSpacing: 8,
      children: [
        _chip(Icons.star, movie.rating.toString(), Colors.amber.shade700),
        _chip(Icons.access_time, movie.duration, Colors.blue.shade600),
        _chip(Icons.calendar_today, movie.releaseYear.toString(), Colors.teal.shade600),
        _chip(Icons.language, movie.language, Colors.deepPurple.shade400),
      ],
    );
  }

  Widget _chip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [Icon(icon, size: 16, color: color), const SizedBox(width: 6), Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color))],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Row(
      children: [
        Container(width: 4, height: 20, decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 10),
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A))),
      ],
    );
  }

  Widget _buildSynopsis() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))]),
      child: Text(movie.synopsis, style: TextStyle(fontSize: 14, height: 1.6, color: Colors.grey.shade800)),
    );
  }

  void _showTrailerSnack(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Membuka trailer: ${movie.trailerUrl}'), backgroundColor: const Color(0xFF1A1A1A), duration: const Duration(seconds: 2)));
  }

  void _navigateToMoreDetails(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => MovieMoreDetailsPage(movie: movie)));
  }
}
