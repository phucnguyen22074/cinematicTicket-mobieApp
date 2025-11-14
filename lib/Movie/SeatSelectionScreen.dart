import 'dart:convert';
import 'package:cinematicticket/Movie/BookingHistoryScreen.dart'; // Add import BookingHistoryScreen
import 'package:cinematicticket/apis/movies_api.dart';
import 'package:cinematicticket/entities/Bookings.dart';
import 'package:cinematicticket/entities/movies.dart';
import 'package:cinematicticket/entities/seat.dart';
import 'package:cinematicticket/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:jwt_decoder/jwt_decoder.dart'; // Add import JwtDecoder

class SeatSelectionScreen extends StatefulWidget {
  final int showtimeId;
  final int movieId;
  final int userId;
  final String token;

  const SeatSelectionScreen({
    Key? key,
    required this.showtimeId,
    required this.movieId,
    required this.userId,
    required this.token,
  }) : super(key: key);

  @override
  _SeatSelectionScreenState createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  final MoviesApi _moviesApi = MoviesApi();
  late Future<List<Seat>> _seatsFuture;
  late Future<Movies?> _movieFuture;
  List<Seat> selectedSeats = [];
  bool _isLoading = false;
  String? _email; // Add email variable

  @override
  void initState() {
    super.initState();
    _seatsFuture = _moviesApi.getSeatsByShowtime(widget.showtimeId);
    _movieFuture = _moviesApi.findById(widget.movieId);
    _fetchEmailFromToken(); // Fetch email from token
  }

  Future<void> _fetchEmailFromToken() async {
    try {
      Map<String, dynamic> decodedToken = JwtDecoder.decode(widget.token);
      String email = decodedToken['sub'];
      setState(() {
        _email = email;
      });
    } catch (e) {
      print("Error retrieving email from token: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Movies?>(
      future: _movieFuture,
      builder: (context, movieSnapshot) {
        String title = 'Select Seats';
        if (movieSnapshot.hasData) {
          title = '${movieSnapshot.data?.title ?? ""}';
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            backgroundColor: Colors.deepPurple,
            elevation: 0,
            centerTitle: true,
          ),
          body: Stack(
            children: [
              Column(
                children: [
                  if (movieSnapshot.connectionState == ConnectionState.waiting)
                    const LinearProgressIndicator(
                      backgroundColor: Colors.deepPurpleAccent,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  _buildScreenDiagram(),
                  Expanded(child: _buildSeatGrid()),
                  _buildLegend(),
                  _buildSelectionSummary(),
                ],
              ),
              if (_isLoading) const Center(child: CircularProgressIndicator(color: Colors.deepPurple)),
            ],
          ),
          backgroundColor: Colors.grey[100],
        );
      },
    );
  }

  Widget _buildScreenDiagram() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20),
      height: 40,
      width: MediaQuery.of(context).size.width * 0.8,
      decoration: BoxDecoration(
        color: Colors.deepPurple.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: const Center(
        child: Text(
          'SCREEN',
          style: TextStyle(
            color: Colors.deepPurple,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildSeatGrid() {
    return FutureBuilder<List<Seat>>(
      future: _seatsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.deepPurple));
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
        }

        final seats = snapshot.data ?? [];
        if (seats.isEmpty) {
          return const Center(child: Text('No seats available', style: TextStyle(fontSize: 16)));
        }

        return GridView.builder(
          padding: const EdgeInsets.all(20),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 8,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.0,
          ),
          itemCount: seats.length,
          itemBuilder: (context, index) {
            final seat = seats[index];
            return _buildSeatItem(seat);
          },
        );
      },
    );
  }

  Widget _buildSeatItem(Seat seat) {
    final isSelected = selectedSeats.contains(seat);
    final isBooked = seat.status == 1;

    return GestureDetector(
      onTap: isBooked ? null : () => _toggleSeatSelection(seat),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: isBooked
              ? Colors.grey[400]
              : isSelected
              ? Colors.deepPurple
              : Colors.green[400],
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            seat.seatNumber ?? '',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ),
      ),
    );
  }

  void _toggleSeatSelection(Seat seat) {
    setState(() {
      if (selectedSeats.contains(seat)) {
        selectedSeats.remove(seat);
      } else {
        if (selectedSeats.length < 8) {
          selectedSeats.add(seat);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('You can only select up to 8 seats!')),
          );
        }
      }
    });
  }

  Widget _buildLegend() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildLegendItem(Colors.green[400]!, 'Available'),
          const SizedBox(width: 20),
          _buildLegendItem(Colors.deepPurple, 'Selected'),
          const SizedBox(width: 20),
          _buildLegendItem(Colors.grey[400]!, 'Booked'),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 14)),
      ],
    );
  }

  Widget _buildSelectionSummary() {
    final totalPrice = selectedSeats.fold<double>(
      0,
          (sum, seat) {
        print("Seat price: ${seat.price}");
        return sum + (seat.price ?? 0);
      },
    );
    print("Total price before PayPal: $totalPrice");

    final amountInUSD = totalPrice / 23000;
    final adjustedAmount = amountInUSD < 0.01 ? 0.01 : amountInUSD;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.withOpacity(0.2), spreadRadius: 2, blurRadius: 10, offset: const Offset(0, -2)),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Selected Seats:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.5,
                child: Text(
                  selectedSeats.isEmpty ? 'None selected' : selectedSeats.map((s) => s.seatNumber).join(', '),
                  style: const TextStyle(fontSize: 16, color: Colors.deepPurple),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(
                '${totalPrice.toStringAsFixed(0)} VND (${adjustedAmount.toStringAsFixed(2)} USD)',
                style: const TextStyle(fontSize: 18, color: Colors.deepPurple, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 5,
              ),
              onPressed: selectedSeats.isEmpty || _isLoading || totalPrice <= 0 ? null : () => _startPayment(totalPrice),
              child: Text(
                'CONFIRM (${selectedSeats.length} SEATS)',
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _startPayment(double totalPrice) async {
    if (selectedSeats.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select at least one seat!")),
      );
      return;
    }

    if (totalPrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid amount, please check again!")),
      );
      return;
    }

    if (widget.token.isEmpty || widget.showtimeId == 0 || widget.userId == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Payment information is incomplete!"), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    List<int> seatIds = selectedSeats.map((seat) => seat.seatId!).toList();
    final amountInUSD = totalPrice / 23000;
    final adjustedAmount = amountInUSD < 0.01 ? 0.01 : amountInUSD;

    try {
      print("Creating PayPal payment with: amount=$adjustedAmount, showtimeId=${widget.showtimeId}, seatIds=$seatIds, userId=${widget.userId}");
      final paymentData = await _moviesApi.createPaypalPayment(
        adjustedAmount,
        "USD",
        "http://yourdomain.com/return",
        "http://yourdomain.com/cancel",
        widget.showtimeId,
        seatIds,
        widget.userId,
        widget.token,
      );

      String approvalUrl = paymentData['approvalUrl']!;
      String orderId = paymentData['orderId']!;
      print("Payment created: approvalUrl=$approvalUrl, orderId=$orderId");

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => Scaffold(
            appBar: AppBar(title: const Text('PayPal Payment')),
            body: InAppWebView(
              initialUrlRequest: URLRequest(url: WebUri(approvalUrl)),
              onLoadStop: (controller, url) async {
                if (url != null) {
                  if (url.toString().contains('http://yourdomain.com/return')) {
                    try {
                      print("Confirming payment with orderId=$orderId");
                      String status = await _moviesApi.confirmPaypalPayment(orderId, widget.token);
                      print("Payment status: $status");
                      if (status == "COMPLETED") {
                        print("Creating booking with: userId=${widget.userId}, showtimeId=${widget.showtimeId}, seatIds=$seatIds");
                        Bookings? booking = await _moviesApi.createBooking(
                          widget.userId,
                          widget.showtimeId,
                          seatIds,
                          widget.token,
                        );

                        if (booking != null) {
                          print("Booking created: barcode=${booking.barcode}");
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Payment and booking successful! Booking code: ${booking.barcode}"),
                              backgroundColor: Colors.green,
                            ),
                          );
                          Navigator.pop(context); // Exit WebView
                          if (mounted && _email != null) {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (context) => MainScreen(),
                              ),
                                  (Route<dynamic> route) => false,
                            );
                          } else {
                            Navigator.pop(context); // Go back if no email
                          }
                        } else {
                          throw Exception("Unable to create booking after payment");
                        }
                      } else {
                        throw Exception("Payment not completed, status: $status");
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(e.toString().contains("SocketException")
                              ? "No internet connection"
                              : "Error during payment process: $e"),
                          backgroundColor: Colors.red,
                        ),
                      );
                      Navigator.pop(context);
                    }
                  } else if (url.toString().contains('http://192.168.1.37:8088/api/paypal/cancel-payment')) {
                    await _moviesApi.cancelPaypalPayment(orderId, widget.token);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Payment canceled")),
                    );
                    Navigator.pop(context);
                  }
                }
              },
            ),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().contains("SocketException")
              ? "No internet connection"
              : "Error initiating payment: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}