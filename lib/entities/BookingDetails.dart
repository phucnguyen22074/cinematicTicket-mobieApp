class BookingDetails {
  int? bookingDetailId;
  int? seatId;
  int? showtimeId;
  double? price;

  BookingDetails({
    this.bookingDetailId,
    this.seatId,
    this.showtimeId,
    this.price,
  });

  // Tạo từ Map (ánh xạ từ JSON)
  BookingDetails.fromMap(Map<String, dynamic> map) {
    bookingDetailId = map["bookingDetailId"];
    seatId = map["seatId"];
    showtimeId = map["showtimeId"];
    price = map["price"]?.toDouble();
  }

  // Chuyển thành Map (để gửi JSON nếu cần)
  Map<String, dynamic> toMap() {
    return {
      "bookingDetailId": bookingDetailId,
      "seatId": seatId,
      "showtimeId": showtimeId,
      "price": price,
    };
  }
}