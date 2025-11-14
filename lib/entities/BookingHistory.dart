import 'package:cinematicticket/entities/BookingDetail.dart';
import 'package:intl/intl.dart';

class BookingHistory {
  int? bookingId;
  DateTime? bookingDate;
  double? totalPrice;
  String? barcode;
  List<BookingDetail>? bookingDetails;

  BookingHistory({
    this.bookingId,
    this.bookingDate,
    this.totalPrice,
    this.barcode,
    this.bookingDetails,
  });

  var dateFormat = DateFormat("dd/MM/yyyy HH:mm:ss"); // Định dạng khớp với back-end

  factory BookingHistory.fromMap(Map<String, dynamic> map) {
    var dateFormat = DateFormat("dd/MM/yyyy HH:mm:ss");
    return BookingHistory(
      bookingId: map["bookingId"] as int?,
      bookingDate: map["bookingDate"] != null ? dateFormat.parse(map["bookingDate"].toString()) : null,
      totalPrice: (map["totalPrice"] as num?)?.toDouble(),
      barcode: map["barcode"] as String?,
      bookingDetails: map["bookingDetails"] != null
          ? (map["bookingDetails"] as List<dynamic>)
          .map((item) => BookingDetail.fromMap(item as Map<String, dynamic>))
          .toList()
          : [],
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      "bookingId": bookingId,
      "bookingDate": bookingDate != null ? dateFormat.format(bookingDate!) : null,
      "totalPrice": totalPrice,
      "barcode": barcode,
      "bookingDetails": bookingDetails?.map((detail) => detail.toMap()).toList(),
    };
  }
}