import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:movies/api/api.dart';
import 'package:movies/api/api_service.dart';
import 'package:movies/controllers/actors_controller.dart';
import 'package:movies/controllers/movies_controller.dart';
import 'package:movies/controllers/search_controller.dart';
import 'package:movies/controllers/bottom_navigator_controller.dart';
import 'package:movies/widgets/search_box.dart';
import 'package:movies/widgets/tab_builder.dart';
import 'package:movies/widgets/actor_tab_builder.dart';
import 'package:movies/widgets/top_rated_actor.dart';
import 'package:movies/widgets/top_rated_item.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final MoviesController controller = Get.put(MoviesController());
  final ActorsController actorsController = Get.put(ActorsController());
  final SearchController1 searchController = Get.put(SearchController1());

  final RxInt selectedView = 1.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
        ),
        child: Container(
          color: const Color(0xFF1E242C),
          child: Column(
            children: [
              const SizedBox(height: 80),

              // Opción MOVIES
              _buildDrawerItem(
                icon: Icons.movie_outlined,
                label: 'Movies',
                index: 1,
              ),

              const Divider(
                  color: Colors.white10, height: 1, indent: 20, endIndent: 20),

              // Opción ACTORS
              _buildDrawerItem(
                icon: Icons.person_outline,
                label: 'Actors',
                index: 0,
              ),
            ],
          ),
        ),
      ),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, size: 30, color: Colors.white),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'What do you want to watch?',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 24),
                ),
              ),
              const SizedBox(height: 24),
              SearchBox(onSumbit: () {
                if (searchController.searchController.text.isNotEmpty) {
                  searchController.search();
                  Get.find<BottomNavigatorController>().setIndex(1); 
                }
                FocusManager.instance.primaryFocus?.unfocus();
              }),
              const SizedBox(height: 34),
              Obx(() => SizedBox(
                    height: 850,
                    child: selectedView.value == 0
                        ? _buildActorsView()
                        : _buildMoviesView(),
                  )),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildDrawerItem(
      {required IconData icon, required String label, required int index}) {
    return Obx(() {
      bool isSelected = selectedView.value == index;  
      return ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
        leading: Icon(
          icon,
          color: isSelected ? Colors.blueAccent : Colors.white,
          size: 28,
        ),
        title: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w400,
            letterSpacing: 1.2,
          ),
        ),
        selected: isSelected,
        onTap: () {
          selectedView.value = index;
          Get.back();
        },
      );
    });
  }

  // Vista de Actores
  Widget _buildActorsView() {
    return Column(
      key: const ValueKey('ActorsView'),
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: Text("Top Rated Actors",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 15),
        Obx(() => actorsController.isLoading.value
            ? const CircularProgressIndicator()
            : SizedBox(
                height: 250,
                child: ListView.separated(
                  itemCount: actorsController.mainPopularActors.length,
                  scrollDirection: Axis.horizontal,
                  separatorBuilder: (_, __) => const SizedBox(width: 24),
                  itemBuilder: (_, index) => TopRatedActor(
                    actor: actorsController.mainPopularActors[index],
                    index: index + 1,
                  ),
                ),
              )),
        const SizedBox(height: 30),
        const Align(
          alignment: Alignment.centerLeft,
          child: Text("Popular Actors",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 15),
        Expanded(child: ActorTabBuilder(future: ApiService.getPopularActors())),
      ],
    );
  }

  // Vista de Películas
  Widget _buildMoviesView() {
    return Column(
      key: const ValueKey('MoviesView'),
      children: [
        Obx(() => controller.isLoading.value
            ? const CircularProgressIndicator()
            : SizedBox(
                height: 250,
                child: ListView.separated(
                  itemCount: controller.mainTopRatedMovies.length,
                  scrollDirection: Axis.horizontal,
                  separatorBuilder: (_, __) => const SizedBox(width: 24),
                  itemBuilder: (_, index) => TopRatedItem(
                      movie: controller.mainTopRatedMovies[index],
                      index: index + 1),
                ),
              )),
        const SizedBox(height: 20),
        Expanded(
          child: DefaultTabController(
            length: 4,
            child: Column(
              children: [
                const TabBar(
                  isScrollable: true,
                  labelStyle: TextStyle(fontSize: 11.0),
                  tabs: [
                    Tab(text: 'Now playing'),
                    Tab(text: 'Upcoming'),
                    Tab(text: 'Top rated'),
                    Tab(text: 'Popular'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      TabBuilder(
                          future: ApiService.getCustomMovies(
                              'now_playing?api_key=${Api.apiKey}&language=en-US&page=1')),
                      TabBuilder(
                          future: ApiService.getCustomMovies(
                              'upcoming?api_key=${Api.apiKey}&language=en-US&page=1')),
                      TabBuilder(
                          future: ApiService.getCustomMovies(
                              'top_rated?api_key=${Api.apiKey}&language=en-US&page=1')),
                      TabBuilder(
                          future: ApiService.getCustomMovies(
                              'popular?api_key=${Api.apiKey}&language=en-US&page=1')),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
