import 'dart:convert';
import 'package:movies/models/movie.dart';

class Actor {
  int id;
  String name;
  String profilePath;
  String originalName;
  String popularity;
  String knownForDepartment;
  String biography;      
  String birthday;       
  String placeOfBirth;   
  List<Movie> knownFor;

  Actor({
    required this.id,
    required this.name,
    required this.profilePath,
    required this.originalName,
    required this.popularity,
    required this.knownForDepartment,
    this.biography = '',
    this.birthday = '',
    this.placeOfBirth = '',
    required this.knownFor,
  });

  factory Actor.fromMap(Map<String, dynamic> map) {
    return Actor(
      id: map['id'] ?? 0,
      name: map['name'] ?? '',
      profilePath: map['profile_path'] ?? '',
      originalName: map['original_name'] ?? '',
      popularity: map['popularity']?.toString() ?? '0.0',
      knownForDepartment: map['known_for_department'] ?? '',
      biography: map['biography'] ?? '',
      birthday: map['birthday'] ?? '',
      placeOfBirth: map['place_of_birth'] ?? '',
      knownFor: map['known_for'] != null
          ? List<Movie>.from(
              map['known_for'].map((movieMap) => Movie.fromMap(movieMap)),
            )
          : [],
    );
  }

  factory Actor.fromJson(String source) => Actor.fromMap(json.decode(source));
}