import 'package:fade_shimmer/fade_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:movies/api/api.dart';
import 'package:movies/controllers/actors_controller.dart';
import 'package:movies/controllers/bottom_navigator_controller.dart';
import 'package:movies/controllers/movies_controller.dart';
import 'package:movies/screens/details_screen.dart';
import 'package:movies/screens/actor_details_screen.dart'; // Asegúrate de importar esto
import 'package:movies/widgets/infos.dart';

class WatchList extends StatelessWidget {
  const WatchList({super.key});

  @override
  Widget build(BuildContext context) {
    final moviesController = Get.find<MoviesController>();
    final actorsController = Get.find<ActorsController>();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 24, right: 24, top: 34),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Get.find<BottomNavigatorController>().setIndex(0),
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                  ),
                  const Text(
                    'Watch list',
                    style: TextStyle(fontWeight: FontWeight.w400, fontSize: 24),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            const SizedBox(height: 20),
            
            Expanded(
              child: DefaultTabController(
                length: 2,
                child: Column(
                  children: [
                    const TabBar(
                      indicatorColor: Color(0xFF3A3F47),
                      tabs: [
                        Tab(text: 'Movies'),
                        Tab(text: 'Actors'),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          // VISTA DE PELÍCULAS
                          Obx(() => _buildMoviesList(moviesController)),
                          // VISTA DE ACTORES
                          Obx(() => _buildActorsList(actorsController)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget para la lista de películas favoritas
  Widget _buildMoviesList(MoviesController controller) {
    if (controller.watchListMovies.isEmpty) {
      return _emptyState('No movies in your watch list');
    }
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: controller.watchListMovies.length,
      itemBuilder: (context, index) {
        final movie = controller.watchListMovies[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: GestureDetector(
            onTap: () => Get.to(() => DetailsScreen(movie: movie)),
            child: Row(
              children: [
                _posterImage(movie.posterPath),
                const SizedBox(width: 15),
                Expanded(child: Infos(movie: movie)),
              ],
            ),
          ),
        );
      },
    );
  }

  // Widget para la lista de actores favoritos
  Widget _buildActorsList(ActorsController controller) {
    if (controller.watchListActors.isEmpty) {
      return _emptyState('No actors in your favorites');
    }
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: controller.watchListActors.length,
      itemBuilder: (context, index) {
        final actor = controller.watchListActors[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: GestureDetector(
            onTap: () => Get.to(() => ActorDetailsScreen(actor: actor)),
            child: Row(
              children: [
                _posterImage(actor.profilePath),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        actor.name,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Department: ${actor.knownForDepartment}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.orange, size: 16),
                          const SizedBox(width: 5),
                          Text(actor.popularity, style: const TextStyle(color: Colors.orange)),
                        ],
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Widget para imágenes con shimmer
  Widget _posterImage(String path) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.network(
        Api.imageBaseUrl + path,
        height: 120,
        width: 80,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          height: 120, width: 80, color: Colors.grey[900],
          child: const Icon(Icons.broken_image),
        ),
        loadingBuilder: (_, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const FadeShimmer(
            width: 80,
            height: 120,
            highlightColor: Color(0xff22272f),
            baseColor: Color(0xff20252d),
          );
        },
      ),
    );
  }

  // Estado vacío
  Widget _emptyState(String message) {
    return Center(
      child: Text(
        message,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w200),
      ),
    );
  }
}