import 'dart:convert';
import 'package:movies/api/api.dart';
import 'package:movies/models/actor.dart';
import 'package:movies/models/movie.dart';
import 'package:http/http.dart' as http;
import 'package:movies/models/review.dart';

class ApiService {
  static Future<List<Movie>?> getTopRatedMovies() async {
    List<Movie> movies = [];
    try {
      http.Response response = await http.get(Uri.parse(
          '${Api.baseUrl}movie/top_rated?api_key=${Api.apiKey}&language=en-US&page=1'));
      var res = jsonDecode(response.body);
      res['results'].skip(6).take(5).forEach(
            (m) => movies.add(
              Movie.fromMap(m),
            ),
          );
      return movies;
    } catch (e) {
      return null;
    }
  }

  static Future<List<Movie>?> getCustomMovies(String url) async {
    List<Movie> movies = [];
    try {
      http.Response response =
          await http.get(Uri.parse('${Api.baseUrl}movie/$url'));
      var res = jsonDecode(response.body);
      res['results'].take(6).forEach(
            (m) => movies.add(
              Movie.fromMap(m),
            ),
          );
      return movies;
    } catch (e) {
      return null;
    }
  }

  static Future<List<Movie>?> getSearchedMovies(String query) async {
    List<Movie> movies = [];
    try {
      http.Response response = await http.get(Uri.parse(
        '${Api.baseUrl}search/movie?api_key=${Api.apiKey}&language=en-US&query=$query&page=1&include_adult=false'));
      var res = jsonDecode(response.body);
      res['results'].forEach(
        (m) => movies.add(
          Movie.fromMap(m),
        ),
      );
      return movies;
    } catch (e) {
      return null;
    }
  }

  static Future<List<Actor>?> getMovieCast(int movieId) async {
  try {
    final response = await http.get(Uri.parse(
        '${Api.baseUrl}movie/$movieId/credits?api_key=${Api.apiKey}&language=en-US'));
    if (response.statusCode == 200) {
      final List results = json.decode(response.body)['cast'];
      // Retornamos la lista de actores mapeada
      return results.map((e) => Actor.fromMap(e)).toList();
    }
  } catch (e) {
    print("Error cargando el cast: $e");
  }
  return null;
}

  static Future<List<Review>?> getMovieReviews(int movieId) async {
    List<Review> reviews = [];
    try {
      http.Response response = await http.get(Uri.parse(
          'https://api.themoviedb.org/3/movie/$movieId/reviews?api_key=${Api.apiKey}&language=en-US&page=1'));
      var res = jsonDecode(response.body);
      res['results'].forEach(
        (r) {
          reviews.add(
            Review(
                author: r['author'],
                comment: r['content'],
                rating: r['author_details']['rating']),
          );
        },
      );
      return reviews;
    } catch (e) {
      return null;
    }
  }

// Actors
  static Future<List<Actor>?> getTopActors() async {
    List<Actor> actors = [];
    try {
      final url =
          '${Api.baseUrl}person/popular?api_key=${Api.apiKey}&language=en-US&page=1';
      http.Response response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        var res = jsonDecode(response.body);
        // Es vital verificar que 'results' no sea nulo
        if (res['results'] != null) {
          res['results'].skip(6).take(5).forEach((m) {
            actors.add(Actor.fromMap(m));
          });
        }
        return actors;
      } else {
        print("Error de API: ${response.statusCode} - ${response.body}");
        return null;
      }
    } catch (e) {
      print(
          "Excepción en getPopularActors: $e");
      return null;
    }
  }

  static Future<List<Actor>?> getPopularActors() async {
    try {
      final response = await http.get(Uri.parse(
          '${Api.baseUrl}person/popular?api_key=${Api.apiKey}&language=en-US&page=1'));
      if (response.statusCode == 200) {
        final List results = json.decode(response.body)['results'];
        return results.map((e) => Actor.fromMap(e)).toList();
      }
    } catch (e) {
      print(e);
    }
    return null;
  }

  static Future<Actor?> getActorDetails(int actorId) async {
    try {
      final response = await http.get(Uri.parse(
          '${Api.baseUrl}person/$actorId?api_key=${Api.apiKey}&language=en-US&append_to_response=movie_credits'));
      
      if (response.statusCode == 200) {
        Map<String, dynamic> data = json.decode(response.body);
        if (data['movie_credits'] != null) {
          data['known_for'] = data['movie_credits']['cast'];
        }
        return Actor.fromMap(data);
      }
    } catch (e) {
      print(e);
    }
    return null;
  }
}
