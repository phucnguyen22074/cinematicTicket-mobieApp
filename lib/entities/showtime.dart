import 'package:intl/intl.dart';

class Showtime {
  int? showtimeId;
  DateTime? showDate;
  DateTime? startTime;
  DateTime? endTime;

  Showtime({
    this.showtimeId,
    this.showDate,
    this.startTime,
    this.endTime,
  });

  static final DateFormat dateFormat = DateFormat("dd/MM/yyyy");
  static final DateFormat timeFormat = DateFormat("HH:mm");

  Showtime.fromMap(Map<String, dynamic> map) {
    showtimeId = map["showtimeId"];
    try {
      showDate = map["showDate"] != null
          ? dateFormat.parse(map["showDate"].toString())
          : null;
    } catch (e) {
      showDate = null;
    }

    try {
      startTime = map["startTime"] != null
          ? timeFormat.parse(map["startTime"].toString())
          : null;
    } catch (e) {
      startTime = null;
    }

    try {
      endTime = map["endTime"] != null
          ? timeFormat.parse(map["endTime"].toString())
          : null;
    } catch (e) {
      endTime = null;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      "showtimeId": showtimeId,
      "showDate": showDate != null ? dateFormat.format(showDate!) : null,
      "startTime": startTime != null ? timeFormat.format(startTime!) : null,
      "endTime": endTime != null ? timeFormat.format(endTime!) : null,
    };
  }
}
