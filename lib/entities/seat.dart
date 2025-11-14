class Seat {
  int? seatId;
  int? screensId;
  String? seatNumber;
  double? price;
  int? status;

  Seat({
    this.seatId,
    this.screensId,
    this.seatNumber,
    this.price,
    this.status,
  });

  Seat.fromMap(Map<String, dynamic> map) {
    seatId = map["seatId"];
    screensId = map["screensId"];
    seatNumber = map["seatNumber"];
    price = map["price"]?.toDouble();
    status = map["status"];
  }

  Map<String, dynamic> toMap() {
    return {
      "seatId": seatId,
      "screensId": screensId,
      "seatNumber": seatNumber,
      "price": price,
      "status": status,
    };
  }
}