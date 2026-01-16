import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fade_shimmer/fade_shimmer.dart';
import 'package:movies/models/movie.dart';
import 'package:movies/screens/details_screen.dart';

class KnownForGrid extends StatelessWidget {
  final List<Movie> movies;

  const KnownForGrid({super.key, required this.movies});

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) {
      return const Center(child: Text('No movies found'));
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: 12.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10.0,
        mainAxisSpacing: 10.0,
        childAspectRatio: 0.6,
      ),
      itemCount: movies.length,
      itemBuilder: (context, index) {
        final movie = movies[index];
        return GestureDetector(
          onTap: () => Get.to(DetailsScreen(movie: movie)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              'https://image.tmdb.org/t/p/w500/${movie.posterPath}',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: Colors.grey[900],
                child: const Icon(Icons.broken_image, color: Colors.white),
              ),
              loadingBuilder: (_, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return FadeShimmer(
                  width: 180,
                  height: 250,
                  highlightColor: const Color(0xff22272f),
                  baseColor: const Color(0xff20252d),
                );
              },
            ),
          ),
        );
      },
    );
  }
}