// movie_more_details_page.dart
import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../widgets/app_header.dart';
import '../widgets/common_widgets.dart';

class MovieMoreDetailsPage extends StatelessWidget {
  final Movie movie;
  const MovieMoreDetailsPage({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final bool isMobile = width < 600;
            final double horizontalPadding = isMobile ? 16 : 32;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppHeader(
                  horizontalPadding: horizontalPadding,
                  canPop: true,
                ),
                Container(height: 1, color: Colors.grey.shade300),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: 16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildPosterSection(isMobile),
                        const SizedBox(height: 24),
                        _buildTitleSection(),
                        const SizedBox(height: 20),
                        _buildInfoChips(),
                        const SizedBox(height: 24),
                        _buildSectionTitle('Sinopsis'),
                        const SizedBox(height: 8),
                        _buildSynopsis(),
                        const SizedBox(height: 24),
                        _buildSectionTitle('Detail Film'),
                        const SizedBox(height: 8),
                        _buildDetailTable(isMobile),
                        const SizedBox(height: 24),
                        _buildSectionTitle('Pemeran Utama'),
                        const SizedBox(height: 8),
                        _buildCastList(),
                        const SizedBox(height: 24),
                        _buildSectionTitle('Rating & Review'),
                        const SizedBox(height: 8),
                        _buildRatingSection(),
                        const SizedBox(height: 24),
                        PrimaryButton(
                          label: 'WATCH TRAILER',
                          onTap: () => _showTrailerSnack(context),
                        ),
                        const SizedBox(height: 12),
                        SecondaryButton(
                          label: 'BACK',
                          onTap: () => Navigator.pop(context),
                        ),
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

  Widget _buildPosterSection(bool isMobile) {
    return Hero(
      tag: 'poster_${movie.title}_more',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: AspectRatio(
          aspectRatio: isMobile ? 2 / 3 : 16 / 9,
          child: Container(
            color: const Color(0xFF333333),
            child: Image.network(
              isMobile ? movie.posterUrl : movie.backdropUrl,
              fit: BoxFit.cover,
              loadingBuilder: (c, child, p) {
                if (p == null) return child;
                return const Center(
                  child: SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white70,
                    ),
                  ),
                );
              },
              errorBuilder: (c, e, s) {
                return Center(
                  child: Text(
                    movie.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          movie.title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          movie.genre,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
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
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1A1A),
          ),
        ),
      ],
    );
  }

  Widget _buildSynopsis() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        movie.synopsis,
        style: TextStyle(
          fontSize: 14,
          height: 1.6,
          color: Colors.grey.shade800,
        ),
      ),
    );
  }

  Widget _buildDetailTable(bool isMobile) {
    final details = [
      ('Judul', movie.title),
      ('Genre', movie.genre),
      ('Tahun Rilis', movie.releaseYear.toString()),
      ('Durasi', movie.duration),
      ('Bahasa', movie.language),
      ('Rating', '${movie.rating}/10'),
      ('Sutradara', movie.director),
      ('Studio', movie.studio),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: details.map((d) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        d.$1,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        d.$2,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      if (d != details.last)
                        Divider(height: 12, color: Colors.grey.shade200),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 120,
                        child: Text(
                          d.$1,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          d.$2,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                      ),
                    ],
                  ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCastList() {
    final cast = movie.cast;
    if (cast.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            'Informasi pemeran belum tersedia',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade500,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 140,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: cast.length,
        separatorBuilder: (_, _) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final actor = cast[index];
          return SizedBox(
            width: 80,
            child: Column(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: Colors.grey.shade200,
                  backgroundImage: actor.imageUrl.isNotEmpty
                      ? NetworkImage(actor.imageUrl)
                      : null,
                  child: actor.imageUrl.isEmpty
                      ? Icon(Icons.person, size: 36, color: Colors.grey.shade400)
                      : null,
                ),
                const SizedBox(height: 8),
                Text(
                  actor.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  actor.role,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRatingSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Rating circle
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _ratingColor(movie.rating).withValues(alpha: 0.1),
              border: Border.all(
                color: _ratingColor(movie.rating),
                width: 3,
              ),
            ),
            child: Center(
              child: Text(
                movie.rating.toString(),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: _ratingColor(movie.rating),
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rating Pengguna',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 4),
                _buildStarRating(movie.rating),
                const SizedBox(height: 4),
                Text(
                  '${movie.reviewCount} ulasan',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStarRating(double rating) {
    final fullStars = rating ~/ 2;
    final halfStar = (rating % 2) >= 1;
    final emptyStars = 5 - fullStars - (halfStar ? 1 : 0);

    return Row(
      children: [
        ...List.generate(fullStars, (_) => const Icon(Icons.star, size: 18, color: Colors.amber)),
        if (halfStar) const Icon(Icons.star_half, size: 18, color: Colors.amber),
        ...List.generate(emptyStars, (_) => Icon(Icons.star_border, size: 18, color: Colors.grey.shade400)),
      ],
    );
  }

  Color _ratingColor(double rating) {
    if (rating >= 8) return Colors.green;
    if (rating >= 6) return Colors.amber.shade700;
    if (rating >= 4) return Colors.orange;
    return Colors.red;
  }

  void _showTrailerSnack(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Membuka trailer: ${movie.trailerUrl}'),
        backgroundColor: const Color(0xFF1A1A1A),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
