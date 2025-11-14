import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cinematicticket/account/login.dart';
import 'package:cinematicticket/account/profile.dart';
import 'package:cinematicticket/apis/account_api.dart';
import 'package:cinematicticket/entities/users.dart';
import 'package:cinematicticket/main.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class WelcomeAPIPage extends StatelessWidget {
  final String? token;

  const WelcomeAPIPage({
    this.token,
    Key? key,
  }) : super(key: key);

  Future<User?> _loadUser(String token) async {
    final AccountApi accountApi = AccountApi();
    try {
      Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
      String email = decodedToken['sub'];
      print("Email from token: $email");
      return await accountApi.findByEmail(email, token);
    } catch (e) {
      print("Error decoding token: $e");
      return null;
    }
  }

  void _handleTokenExpired(BuildContext context) {
    Fluttertoast.showToast(msg: "Login session has expired, please log in again!");
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MainScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Check token before making API call
    if (token == null || token!.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleTokenExpired(context);
      });
      return const Center(child: CircularProgressIndicator(color: Colors.deepPurple));
    }

    return FutureBuilder<User?>(
      future: _loadUser(token!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.deepPurple));
        } else if (snapshot.hasError) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Fluttertoast.showToast(msg: "Error loading account information: ${snapshot.error}");
            _handleTokenExpired(context);
          });
          return const Center(
            child: Text(
              "An error occurred, please log in again.",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        } else if (snapshot.data == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Fluttertoast.showToast(msg: "Account information not found!");
            _handleTokenExpired(context);
          });
          return const Center(
            child: Text(
              "Account information not found, please log in again.",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        } else {
          User user = snapshot.data!;
          return Scaffold(
            backgroundColor: Colors.grey[100],
            appBar: AppBar(
              title: const Text(
                "Welcome",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              backgroundColor: Colors.deepPurple,
              elevation: 0,
              automaticallyImplyLeading: false,
              centerTitle: true,
              actions: [
                PopupMenuButton<int>(
                  onSelected: (value) {
                    if (value == 1) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (ctx) => const ProfileAPIPage()),
                      );
                    } else if (value == 2) {
                      _logoutMenu(context);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 1,
                      child: Row(
                        children: [
                          Icon(Icons.person, color: Colors.deepPurple),
                          SizedBox(width: 8),
                          Text("Profile"),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 2,
                      child: Row(
                        children: [
                          Icon(Icons.logout, color: Colors.deepPurple),
                          SizedBox(width: 8),
                          Text("Logout"),
                        ],
                      ),
                    ),
                  ],
                  icon: const Icon(Icons.more_vert, color: Colors.white),
                ),
              ],
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    height: 120,
                    width: 180,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Welcome ${user.fullName ?? 'User'}",
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (token != null) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const MainScreen(),
                            ),
                          );
                        } else {
                          Fluttertoast.showToast(msg: "Please log in to book tickets!");
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const MainScreen()),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 5,
                      ),
                      child: const Text(
                        "Book Tickets Now",
                        style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        if (token != null) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const MainScreen(),
                            ),
                          );
                        } else {
                          Fluttertoast.showToast(msg: "Please log in to view booking history!");
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const MainScreen()),
                          );
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.deepPurple, width: 2),
                        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        "Booking History",
                        style: TextStyle(fontSize: 18, color: Colors.deepPurple, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    "Need help?",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Contact us via email: support@datveonline.com",
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }
      },
    );
  }

  void _logoutMenu(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    await prefs.remove('user_email');
    await prefs.remove('user_id');
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (ctx) => const MainScreen()),
          (route) => false,
    );
  }
}