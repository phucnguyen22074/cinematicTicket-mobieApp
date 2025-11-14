import 'package:intl/intl.dart';

class Genres {
  int? genreId;
  String? name;

  Genres({
    this.genreId,
    this.name,
  });


  Genres.fromMap(Map<String, dynamic> map) {
    genreId = map["movieId"];
    name = map["name"];
  }

  Map<String, dynamic> toMap() {
    return {
      "genreId": genreId,
      "name": name,
    };
  }
}