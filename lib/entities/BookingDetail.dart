class BookingDetail {
  int? bookingDetailId;
  int? seatId;
  int? showtimeId;
  double? price;
  String? seatNumber; // Thêm từ BookingHistoryDTO
  String? theaterName; // Thêm từ BookingHistoryDTO
  String? showDate; // Thêm từ BookingHistoryDTO
  String? startTime; // Thêm từ BookingHistoryDTO
  String? movieTitle; // Thêm trường movieTitle

  BookingDetail({
    this.bookingDetailId,
    this.seatId,
    this.showtimeId,
    this.price,
    this.seatNumber,
    this.theaterName,
    this.showDate,
    this.startTime,
    this.movieTitle,
  });

  // Tạo từ Map (ánh xạ từ JSON)
  BookingDetail.fromMap(Map<String, dynamic> map) {
    bookingDetailId = map["bookingDetailId"];
    seatId = map["seatId"];
    showtimeId = map["showtimeId"];
    price = map["price"]?.toDouble();
    seatNumber = map["seatNumber"];
    theaterName = map["theaterName"];
    showDate = map["showDate"];
    startTime = map["startTime"];
    movieTitle = map["movieTitle"]; // Ánh xạ movieTitle từ JSON
  }

  // Chuyển thành Map (để gửi JSON nếu cần)
  Map<String, dynamic> toMap() {
    return {
      "bookingDetailId": bookingDetailId,
      "seatId": seatId,
      "showtimeId": showtimeId,
      "price": price,
      "seatNumber": seatNumber,
      "theaterName": theaterName,
      "showDate": showDate,
      "startTime": startTime,
      "movieTitle": movieTitle,
    };
  }
}