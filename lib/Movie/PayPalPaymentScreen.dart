import 'dart:convert';
import 'package:cinematicticket/apis/base_url.dart';
import 'package:flutter/material.dart';
import 'package:cinematicticket/apis/movies_api.dart';
import 'package:cinematicticket/apis/account_api.dart';
import 'package:cinematicticket/entities/Bookings.dart';
import 'package:cinematicticket/entities/users.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:cinematicticket/main.dart';
import 'package:cinematicticket/Movie/BookingHistoryScreen.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:http/http.dart' as http;

class PayPalPaymentScreen extends StatefulWidget {
  final String token;
  final double amount;
  final int showtimeId;
  final List<int> seatIds;
  final int userId;

  const PayPalPaymentScreen({
    Key? key,
    required this.token,
    required this.amount,
    required this.showtimeId,
    required this.seatIds,
    required this.userId,
  }) : super(key: key);

  @override
  _PayPalPaymentScreenState createState() => _PayPalPaymentScreenState();
}

class _PayPalPaymentScreenState extends State<PayPalPaymentScreen> {
  final MoviesApi _moviesApi = MoviesApi();
  final AccountApi _accountApi = AccountApi();
  bool _isLoading = false;
  String? _email;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchEmailFromToken();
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error retrieving user information: $e"), backgroundColor: Colors.red),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pay with PayPal', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple,
        elevation: 0,
      ),
      body: Stack(
        children: [
          Center(
            child: _email == null
                ? const CircularProgressIndicator(color: Colors.deepPurple)
                : _errorMessage != null
                ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Error: $_errorMessage",
                    style: const TextStyle(fontSize: 16, color: Colors.red), textAlign: TextAlign.center),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _errorMessage = null;
                    });
                    _startPayment();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("Try Again", style: TextStyle(color: Colors.white, fontSize: 16)),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => Navigator.pushReplacement(
                      context, MaterialPageRoute(builder: (context) => const MainScreen())),
                  child: const Text("Return to Main Page",
                      style: TextStyle(color: Colors.deepPurple, fontSize: 16)),
                ),
              ],
            )
                : ElevatedButton(
              onPressed: _isLoading ? null : _startPayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child:
              const Text('Pay with PayPal', style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ),
          if (_isLoading) const Center(child: CircularProgressIndicator(color: Colors.deepPurple)),
        ],
      ),
    );
  }

  Future<void> _startPayment() async {
    if (!mounted || _email == null) return;

    if (widget.amount <= 0 || widget.amount.isNaN || widget.amount.isInfinite) {
      setState(() {
        _errorMessage = "Invalid amount, please check again!";
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Call API to create PayPal transaction
      final paymentData = await _moviesApi.createPaypalPayment(
        widget.amount,
        "USD",
        "http://yourdomain.com/return", // Replace with actual returnUrl
        "http://yourdomain.com/cancel", // Replace with actual cancelUrl
        widget.showtimeId,
        widget.seatIds,
        widget.userId,
        widget.token,
      );

      String approvalUrl = paymentData['approvalUrl']!;
      String orderId = paymentData['orderId']!;

      // Open WebView for user confirmation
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
                      // Confirm payment
                      String status = await _moviesApi.confirmPaypalPayment(orderId, widget.token);
                      if (status == "COMPLETED") {
                        // Call createBooking to save booking to database
                        Bookings? booking = await _moviesApi.createBooking(
                          widget.userId,
                          widget.showtimeId,
                          widget.seatIds,
                          widget.token,
                        );

                        if (booking != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                              Text("Payment and booking successful! Booking code: ${booking.barcode}"),
                              backgroundColor: Colors.green,
                            ),
                          );
                          Navigator.pop(context); // Exit WebView
                          if (mounted) {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BookingHistoryScreen(
                                  userId: widget.userId,
                                  token: widget.token,
                                  email: _email!,
                                ),
                              ),
                                  (Route<dynamic> route) => false,
                            );
                          }
                        } else {
                          throw Exception("Unable to create booking after payment");
                        }
                      } else {
                        throw Exception("Payment not completed, status: $status");
                      }
                    } catch (e) {
                      setState(() {
                        _errorMessage = "Error: $e";
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
                      );
                      Navigator.pop(context);
                    }
                  } else if (url.toString().contains('http://yourdomain.com/cancel')) {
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
      setState(() {
        _isLoading = false;
        _errorMessage = "Error initiating payment: $e";
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}