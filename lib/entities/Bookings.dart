import 'package:cinematicticket/entities/BookingDetails.dart';
import 'package:intl/intl.dart';

class Bookings {
  int? bookingId;
  int? userId;
  DateTime? bookingDate;
  double? totalPrice;
  String? barcode;
  List<BookingDetails>? bookingDetails;

  Bookings({
    this.bookingId,
    this.userId,
    this.bookingDate,
    this.totalPrice,
    this.barcode,
    this.bookingDetails,
  });

  // Định dạng ngày giờ cho bookingDate
  var dateTimeFormat = DateFormat("dd/MM/yyyy HH:mm:ss");

  // Tạo từ Map (ánh xạ từ JSON)
  Bookings.fromMap(Map<String, dynamic> map) {
    bookingId = map["bookingId"];
    userId = map["userId"];
    bookingDate = map["bookingDate"] != null
        ? dateTimeFormat.parse(map["bookingDate"])
        : null;
    totalPrice = map["totalPrice"]?.toDouble();
    barcode = map["barcode"];
    bookingDetails = map["bookingDetails"] != null
        ? (map["bookingDetails"] as List)
        .map((detail) => BookingDetails.fromMap(detail))
        .toList()
        : [];
  }

  // Chuyển thành Map (để gửi JSON nếu cần)
  Map<String, dynamic> toMap() {
    return {
      "bookingId": bookingId,
      "userId": userId,
      "bookingDate": bookingDate != null ? dateTimeFormat.format(bookingDate!) : null,
      "totalPrice": totalPrice,
      "barcode": barcode,
      "bookingDetails": bookingDetails?.map((detail) => detail.toMap()).toList(),
    };
  }
}