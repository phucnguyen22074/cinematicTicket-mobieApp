import 'package:cinematicticket/Movie/HomeScreen.dart';
import 'package:cinematicticket/apis/movies_api.dart';
import 'package:cinematicticket/entities/BookingHistory.dart';
import 'package:cinematicticket/main.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';

class BookingHistoryScreen extends StatefulWidget {
  final int userId;
  final String token;
  final String email;

  const BookingHistoryScreen({
    Key? key,
    required this.userId,
    required this.token,
    required this.email,
  }) : super(key: key);

  @override
  _BookingHistoryScreenState createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen> {
  late Future<List<BookingHistory>> _historyFuture;
  final MoviesApi _moviesApi = MoviesApi();

  @override
  void initState() {
    super.initState();
    _historyFuture = _moviesApi.getBookingHistory(widget.email, widget.token);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Booking History",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.deepPurple,
        elevation: 0,
        centerTitle: true,
      ),
      body: FutureBuilder<List<BookingHistory>>(
        future: _historyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.deepPurple));
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(fontSize: 16, color: Colors.red),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'No booking history available.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          } else {
            final history = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: history.length,
              itemBuilder: (context, index) {
                return _buildBookingCard(history[index]);
              },
            );
          }
        },
      ),
    );
  }

  Widget _buildBookingCard(BookingHistory booking) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Booking Code:',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
                booking.barcode != null
                    ? QrImageView(
                  data: booking.barcode!,
                  version: QrVersions.auto,
                  size: 100.0,
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.all(8),
                )
                    : const Text(
                  'N/A',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Booking Date: ${booking.bookingDate != null ? DateFormat('dd/MM/yyyy HH:mm').format(booking.bookingDate!) : 'N/A'}',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              'Total Amount: ${booking.totalPrice?.toStringAsFixed(0) ?? '0'} VND',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Details:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            ...?booking.bookingDetails?.map((detail) => Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Movie: ${detail.movieTitle ?? 'N/A'}'), // Thêm hiển thị movieTitle
                  Text('Seat: ${detail.seatNumber ?? 'N/A'}'),
                  Text('Theater: ${detail.theaterName ?? 'N/A'}'),
                  Text('Show Date: ${detail.showDate ?? 'N/A'} ${detail.startTime ?? 'N/A'}'),
                  Text('Price: ${detail.price?.toStringAsFixed(0) ?? '0'} VND'),
                ],
              ),
            )),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const MainScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Book Another Ticket', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}