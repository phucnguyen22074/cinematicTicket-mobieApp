import 'package:cinematicticket/entities/showtime.dart';

class Screen {
  int? screenId;
  String? name;
  int? totalSeats;
  int? theaterId;
  List<Showtime>? showtimes;

  Screen({
    this.screenId,
    this.name,
    this.totalSeats,
    this.theaterId,
    this.showtimes,
  });

  Screen.fromMap(Map<String, dynamic> map) {
    screenId = map["screenId"];
    name = map["name"];
    totalSeats = map["totalSeats"];
    theaterId = map["theaterId"];
    showtimes = map["showtimes"] != null
        ? (map["showtimes"] as List<dynamic>)
        .map((showtime) => Showtime.fromMap(showtime))
        .toList()
        : [];
  }

  Map<String, dynamic> toMap() {
    return {
      "screenId": screenId,
      "name": name,
      "totalSeats": totalSeats,
      "theaterId": theaterId,
      "showtimes": showtimes?.map((showtime) => showtime.toMap()).toList(),
    };
  }
}
