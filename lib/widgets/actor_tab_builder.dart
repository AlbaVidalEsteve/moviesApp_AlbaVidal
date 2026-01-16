import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:movies/models/actor.dart';
import 'package:movies/screens/actor_details_screen.dart';

class ActorTabBuilder extends StatelessWidget {
  const ActorTabBuilder({
    required this.future,
    super.key,
  });
  final Future<List<Actor>?> future;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Actor>?>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return GridView.builder(
            padding: const EdgeInsets.symmetric(vertical: 10),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 15.0,
              mainAxisSpacing: 15.0,
              childAspectRatio: 0.6,
            ),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final actor = snapshot.data![index];
              return GestureDetector(
                onTap: () => Get.to(() => ActorDetailsScreen(actor: actor)),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    'https://image.tmdb.org/t/p/w500/${actor.profilePath}',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey[900],
                      child: const Icon(Icons.person, color: Colors.white),
                    ),
                  ),
                ),
              );
            },
          );
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}