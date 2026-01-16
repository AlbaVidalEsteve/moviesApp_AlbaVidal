import 'package:fade_shimmer/fade_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:movies/api/api.dart';
import 'package:movies/api/api_service.dart';
import 'package:movies/controllers/actors_controller.dart';
import 'package:movies/models/actor.dart';
import 'package:movies/widgets/known_for.dart';

class ActorDetailsScreen extends StatelessWidget {
  const ActorDetailsScreen({super.key, required this.actor});
  final Actor actor;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: FutureBuilder<Actor?>(
          future: ApiService.getActorDetails(actor.id),
          builder: (context, snapshot) {
            final fullActor = snapshot.data ?? actor;

            return SingleChildScrollView(
              child: Column(
                children: [
                  _buildHeader(context, fullActor),
                  
                  const SizedBox(height: 25),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: DefaultTabController(
                      length: 3,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const TabBar(
                            indicatorWeight: 4,
                            indicatorSize: TabBarIndicatorSize.label,
                            indicatorColor: Color(0xFF3A3F47),
                            tabs: [
                              Tab(text: 'About'),
                              Tab(text: 'Biography'),
                              Tab(text: 'Known For'),
                            ],
                          ),
                          SizedBox(
                            height: 450, 
                            child: TabBarView(
                              children: [
                                _buildAboutTab(fullActor),
                                _buildBiographyTab(fullActor),
                                _buildKnownForTab(snapshot, fullActor),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Actor fullActor) {
    return SizedBox(
      height: 330,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                ),
                Obx(() {
                  final controller = Get.find<ActorsController>();
                  return IconButton(
                    onPressed: () => controller.addToWatchList(fullActor),
                    icon: Icon(
                      controller.isInWatchList(fullActor)
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: const Color.fromARGB(255, 244, 21, 99),
                      size: 30,
                    ),
                  );
                }),
              ],
            ),
          ),

          // 3. Foto de perfil (Poster)
          Positioned(
            top: 180,
            left: 30,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                'https://image.tmdb.org/t/p/w500/${fullActor.profilePath}',
                width: 110,
                height: 140,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 110, height: 140, color: Colors.grey[800],
                  child: const Icon(Icons.broken_image, color: Colors.white),
                ),
              ),
            ),
          ),

          // 4. Nombre y Popularidad
          Positioned(
            top: 255,
            left: 155,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: Get.width - 170,
                  child: Text(
                    fullActor.name,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.orange, size: 18),
                    const SizedBox(width: 5),
                    Text(
                      fullActor.popularity,
                      style: const TextStyle(color: Colors.orange),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Mantenemos los demás métodos igual que antes ---
  Widget _buildAboutTab(Actor fullActor) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _infoRow('Department', fullActor.knownForDepartment),
          _infoRow('Birthday', fullActor.birthday.isEmpty ? 'N/A' : fullActor.birthday),
          _infoRow('Place of Birth', fullActor.placeOfBirth.isEmpty ? 'N/A' : fullActor.placeOfBirth),
        ],
      ),
    );
  }

  Widget _buildBiographyTab(Actor fullActor) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          fullActor.biography.isEmpty ? 'No biography found.' : fullActor.biography,
          style: const TextStyle(fontSize: 15, height: 1.5, color: Colors.white70),
        ),
      ),
    );
  }

  Widget _buildKnownForTab(AsyncSnapshot<Actor?> snapshot, Actor fullActor) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }
    return KnownForGrid(movies: fullActor.knownFor);
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent)),
          Expanded(child: Text(value, style: const TextStyle(color: Colors.white))),
        ],
      ),
    );
  }
}