import 'dart:convert';
import 'dart:io';
import 'package:cinematicticket/apis/base_url.dart';
import 'package:cinematicticket/entities/BookingHistory.dart';
import 'package:cinematicticket/entities/Bookings.dart';
import 'package:cinematicticket/entities/genres.dart';
import 'package:cinematicticket/entities/movies.dart';
import 'package:cinematicticket/entities/seat.dart';
import 'package:cinematicticket/entities/theater.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class MoviesApi {

  Future<dynamic> _getApiResponse(String endpoint, {Map<String, String>? queryParams, String? token}) async {
    try {
      final uri = Uri.parse(BaseUrl.url + endpoint).replace(queryParameters: queryParams);
      var response = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token', // Thêm header Authorization nếu có token
        },
      );
      print("API Response for $endpoint: ${response.body}");
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is List) {
          return decoded;
        } else if (decoded is Map) {
          return decoded;
        }
        return null;
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } on SocketException {
      throw Exception("No Internet connection");
    } on FormatException {
      throw Exception("Invalid response format");
    } catch (ex) {
      throw Exception("Unexpected error: $ex");
    }
  }

  Future<List<Theater>> getShowtimesByBrandMovieAndDate(String brand, int movieId, DateTime showDate, String token) async {
    String formattedDate = DateFormat("yyyy-MM-dd").format(showDate);
    var data = await _getApiResponse(
      "movieDTO/showtimes/$movieId/brand",
      queryParams: {
        'brand': brand,
        'showDate': formattedDate,
      },
      token: token,
    );
    if (data == null || (data as List).isEmpty) {
      return [];
    }
    return (data as List).map<Theater>((d) => Theater.fromMap(d)).toList();
  }

  Future<List<String>> getAllBrands(String token) async {
    var data = await _getApiResponse("movieDTO/brands", token: token);
    if (data == null || (data as List).isEmpty) {
      return [];
    }
    return (data as List).map<String>((d) => d.toString()).toList();
  }

  Future<List<Movies>> findMovieStatusTrue() async {
    var data = await _getApiResponse("movieDTO/find-movie-status-true");
    return (data as List).map<Movies>((d) => Movies.fromMap(d)).toList();
  }

  Future<List<Movies>> findMovieStatusFalse() async {
    var data = await _getApiResponse("movieDTO/find-movie-status-false");
    return (data as List).map<Movies>((d) => Movies.fromMap(d)).toList();
  }

  Future<List<Movies>> findByTitle(String keyword, int page, int size) async {
    var data = await _getApiResponse(
      "movieDTO/title",
      queryParams: {
        'keyword': keyword,
        'page': page.toString(),
        'size': size.toString(),
      },
    );
    return (data as List).map<Movies>((d) => Movies.fromMap(d)).toList();
  }

  Future<List<Movies>> findMoviesByGenreName(String genreName) async {
    var data = await _getApiResponse(
      "movieDTO/genre",
      queryParams: {'genreName': genreName},
    );
    return (data as List).map<Movies>((d) => Movies.fromMap(d)).toList();
  }

  Future<List<Movies>> findMoviesByGenreNameAndTitle(String genreName, String title) async {
    var data = await _getApiResponse(
      "movieDTO/genre-title",
      queryParams: {
        'genreName': genreName,
        'title': title,
      },
    );
    return (data as List).map<Movies>((d) => Movies.fromMap(d)).toList();
  }

  Future<List<Theater>> getShowtimesByMovieAndDate(int movieId, DateTime showDate) async {
    String formattedDate = DateFormat("yyyy-MM-dd").format(showDate);
    var data = await _getApiResponse("movieDTO/showtimes/$movieId?showDate=$formattedDate");
    return (data as List).map<Theater>((d) => Theater.fromMap(d)).toList();
  }

  Future<Movies?> findById(int id) async {
    try {
      var data = await _getApiResponse("movieDTO/find-movieid/$id");
      print("API Response for movieId $id: $data"); // Log dữ liệu từ API
      if (data is Map<String, dynamic>) {
        return Movies.fromMap(data);
      }
      return null;
    } catch (ex) {
      print("Error in findById: $ex");
      return null;
    }
  }

  Future<List<Seat>> getSeatsByShowtime(int showtimeId) async {
    try {
      final response = await http.get(
        Uri.parse('${BaseUrl.url}movieDTO/seats/$showtimeId'),
        headers: {'Accept': 'application/json'},
      );

      print("Response from getSeatsByShowtime: ${response.body}");

      switch (response.statusCode) {
        case 200:
          final data = jsonDecode(response.body) as List;
          return data.map((seat) => Seat.fromMap(seat)).toList();
        case 204:
          throw Exception('No seats available for showtime ID: $showtimeId');
        case 404:
          throw Exception('Showtime $showtimeId not found');
        default:
          throw Exception('Failed to load seats (Status code: ${response.statusCode})');
      }
    } on SocketException {
      throw Exception('No Internet connection');
    } on FormatException {
      throw Exception('Invalid JSON format');
    } catch (e) {
      throw Exception('Unexpected error: ${e.toString()}');
    }
  }

  Future<Bookings?> createBooking(int userId, int showtimeId, List<int> seatIds, String token) async {
    try {
      if (seatIds.isEmpty) throw Exception('Danh sách ghế không được để trống');
      if (token.isEmpty) throw Exception('Token không hợp lệ');

      var request = {
        "userId": userId,
        "showtimeId": showtimeId,
        "seatIds": seatIds,
      };

      final response = await http.post(
        Uri.parse('${BaseUrl.url}movieDTO/bookings/create'),
        body: jsonEncode(request),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("Request: userId=$userId, showtimeId=$showtimeId, seatIds=$seatIds");
      print("Response status: ${response.statusCode}");
      print("Response body: ${response.body}");

      switch (response.statusCode) {
        case 201:
          final data = jsonDecode(response.body);
          return Bookings.fromMap(data);
        case 400:
          throw Exception('Dữ liệu không hợp lệ: ${response.body}');
        case 409:
          throw Exception('Ghế đã được đặt: ${response.body}');
        case 500:
          throw Exception('Lỗi hệ thống: ${response.body}');
        default:
          throw Exception('Không thể tạo đặt vé (Mã lỗi: ${response.statusCode})');
      }
    } on SocketException {
      throw Exception('Không có kết nối internet');
    } on FormatException {
      throw Exception('Định dạng JSON không hợp lệ');
    } catch (e) {
      print('Lỗi khi tạo đặt vé: $e');
      rethrow;
    }
  }

  Future<List<BookingHistory>> getBookingHistory(String email, String token) async {
    try {
      final response = await http.get(
        Uri.parse('${BaseUrl.url}movieDTO/history?email=$email'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      switch (response.statusCode) {
        case 200:
          final data = jsonDecode(response.body) as List;
          return data.map((item) => BookingHistory.fromMap(item)).toList();
        case 204:
          return [];
        default:
          throw Exception('Failed to load booking history: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<List<Genres>> findAllGenres() async {
    var data = await _getApiResponse("movieDTO/find-all-genres");
    return (data as List).map<Genres>((d) => Genres.fromMap(d)).toList();
  }

  Future<Map<String, String>> createPaypalPayment(
      double amount,
      String currency,
      String returnUrl,
      String cancelUrl,
      int showtimeId,
      List<int> seatIds,
      int userId,
      String token,
      ) async {
    try {
      final response = await http.post(
        Uri.parse('${BaseUrl.url}paypal/create-payment'), // Cập nhật endpoint
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'amount': amount,
          'currency': currency,
          'returnUrl': returnUrl,
          'cancelUrl': cancelUrl,
          'showtimeId': showtimeId,
          'seatIds': seatIds,
          'userId': userId,
        }),
      ).timeout(const Duration(seconds: 10), onTimeout: () {
        throw Exception("Hết thời gian chờ phản hồi từ server");
      });

      print("Response from createPaypalPayment: ${response.statusCode} - ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['approvalUrl'] != null && data['orderId'] != null) {
          return {
            'approvalUrl': data['approvalUrl'],
            'orderId': data['orderId'],
          };
        } else {
          throw Exception("Không tìm thấy approvalUrl hoặc orderId: ${response.body}");
        }
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['error'] ?? 'Không thể tạo giao dịch PayPal: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('Không có kết nối internet');
    } on FormatException {
      throw Exception('Định dạng JSON không hợp lệ');
    } catch (e) {
      print('Lỗi khi tạo giao dịch PayPal: $e');
      rethrow;
    }
  }

  Future<String> confirmPaypalPayment(String orderId, String token) async {
    try {
      final response = await http.post(
        Uri.parse('${BaseUrl.url}paypal/confirm-payment'), // Cập nhật endpoint
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'orderId': orderId,
        }),
      ).timeout(const Duration(seconds: 10), onTimeout: () {
        throw Exception("Hết thời gian chờ phản hồi từ server");
      });

      print("Response from confirmPaypalPayment: ${response.statusCode} - ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['status'] ?? 'COMPLETED';
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['error'] ?? 'Không thể xác nhận giao dịch: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('Không có kết nối internet');
    } on FormatException {
      throw Exception('Định dạng JSON không hợp lệ');
    } catch (e) {
      print('Lỗi khi xác nhận giao dịch PayPal: $e');
      rethrow;
    }
  }

  Future<Map<String, String>> cancelPaypalPayment(String orderId, String token) async {
    try {
      final response = await http.post(
        Uri.parse('${BaseUrl.url}paypal/cancel-payment'), // Cập nhật endpoint
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'orderId': orderId,
        }),
      ).timeout(const Duration(seconds: 10), onTimeout: () {
        throw Exception("Hết thời gian chờ phản hồi từ server");
      });

      print("Response from cancelPaypalPayment: ${response.statusCode} - ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'status': data['status'] ?? 'CANCELLED',
          'message': data['message'] ?? 'Giao dịch đã bị hủy',
        };
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['error'] ?? 'Không thể hủy giao dịch: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('Không có kết nối internet');
    } on FormatException {
      throw Exception('Định dạng JSON không hợp lệ');
    } catch (e) {
      print('Lỗi khi hủy giao dịch PayPal: $e');
      rethrow;
    }
  }
}