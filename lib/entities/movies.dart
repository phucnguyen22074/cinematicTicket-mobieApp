import 'package:cinematicticket/entities/genres.dart'; // Import Genres
import 'package:cinematicticket/entities/actor.dart'; // Import Actor
import 'package:cinematicticket/entities/director.dart'; // Import Director
import 'package:intl/intl.dart';

class Movies {
  int? movieId;
  String? title;
  String? description;
  int? duration;
  DateTime? releaseDate;
  String? imageUrl;
  String? trailerUrl;
  bool? status;
  double? rating;
  String? photoUrl;
  String? trailer;
  List<Actor>? actors; // Thay List<String> bằng List<Actor>
  List<Director>? directors; // Thay List<String> bằng List<Director>
  List<Genres>? genres;
  List<String>? theaters;

  Movies({
    this.movieId,
    this.title,
    this.description,
    this.duration,
    this.releaseDate,
    this.imageUrl,
    this.trailerUrl,
    this.status,
    this.rating,
    this.photoUrl,
    this.trailer,
    this.actors,
    this.directors,
    this.genres,
    this.theaters,
  });

  // Định nghĩa dateFormat là static để sử dụng trong fromMap và toMap
  static final dateFormat = DateFormat("dd-MM-yyyy");

  factory Movies.fromMap(Map<String, dynamic> map) {
    return Movies(
      movieId: map['movieId'] as int?,
      title: map['title'] as String?,
      description: map['description'] as String?,
      duration: map['duration'] as int?,
      releaseDate: map['releaseDate'] != null
          ? dateFormat.parse(map['releaseDate'].toString())
          : null,
      imageUrl: map['imageUrl'] as String?,
      photoUrl: map['photoUrl'] as String?,
      trailer: map['trailer'] as String?,
      trailerUrl: map['trailerUrl'] as String?,
      status: map['status'] as bool?,
      rating: (map['rating'] as num?)?.toDouble(),
      actors: map['actors'] != null
          ? (map['actors'] as List).map((a) => Actor.fromMap(a)).toList()
          : [],
      directors: map['directors'] != null
          ? (map['directors'] as List).map((d) => Director.fromMap(d)).toList()
          : [],
      genres: map['genres'] != null
          ? (map['genres'] as List).map((g) => Genres.fromMap(g)).toList()
          : [],
      theaters: map['theaters'] != null ? List<String>.from(map['theaters']) : [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'movieId': movieId,
      'title': title,
      'description': description,
      'duration': duration,
      'releaseDate': releaseDate != null ? dateFormat.format(releaseDate!) : null,
      'imageUrl': imageUrl,
      'photoUrl': photoUrl,
      'trailer': trailer,
      'trailerUrl': trailerUrl,
      'status': status,
      'rating': rating,
      'actors': actors?.map((a) => a.toMap()).toList(),
      'directors': directors?.map((d) => d.toMap()).toList(),
      'genres': genres?.map((g) => g.toMap()).toList(),
      'theaters': theaters,
    };
  }
}