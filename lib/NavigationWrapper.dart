import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cinematicticket/Movie/HomeScreen.dart';
import 'package:cinematicticket/Movie/BookingHistoryScreen.dart';
import 'package:cinematicticket/account/welcome.dart';
import 'package:cinematicticket/account/login.dart';
import 'package:cinematicticket/apis/account_api.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:fluttertoast/fluttertoast.dart';

class NavigationWrapper extends StatefulWidget {
  const NavigationWrapper({super.key});

  @override
  State<NavigationWrapper> createState() => _NavigationWrapperState();
}

class _NavigationWrapperState extends State<NavigationWrapper> {
  int _selectedIndex = 0;
  final AccountApi _accountApi = AccountApi();
  String? _userEmail;
  String? _userToken;
  int? _userId;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');

    if (token != null) {
      try {
        Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
        String email = decodedToken['sub'];
        final user = await _accountApi.findByEmail(email, token);
        if (user != null) {
          setState(() {
            _userEmail = email;
            _userToken = token;
            _userId = user.userId;
          });
        } else {
          Fluttertoast.showToast(msg: "User information not found, please log in again!");
          await prefs.remove('jwt_token');
          await prefs.remove('user_email');
          await prefs.remove('user_id');
          setState(() {
            _userEmail = null;
            _userToken = null;
            _userId = null;
            _selectedIndex = 1; // Switch to "Account" tab to show login screen
          });
        }
      } catch (e) {
        print("Error retrieving user data: $e");
        Fluttertoast.showToast(msg: "Invalid login session, please log in again!");
        await prefs.remove('jwt_token');
        await prefs.remove('user_email');
        await prefs.remove('user_id');
        setState(() {
          _userEmail = null;
          _userToken = null;
          _userId = null;
          _selectedIndex = 1; // Switch to "Account" tab to show login screen
        });
      }
    } else {
      setState(() {
        _selectedIndex = 1; // Switch to "Account" tab to show login screen
      });
    }
  }

  Future<void> _onLoginSuccess(String email, String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', token);
      await prefs.setString('user_email', email);

      Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
      String decodedEmail = decodedToken['sub'];
      final user = await _accountApi.findByEmail(decodedEmail, token);
      if (user != null && user.userId != null) {
        await prefs.setInt('user_id', user.userId!);
      }

      setState(() {
        _userEmail = email;
        _userToken = token;
        _userId = user?.userId;
        _selectedIndex = 1; // Switch to "Account" tab
      });
    } catch (e) {
      print("Error processing login: $e");
      Fluttertoast.showToast(msg: "Login error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Login error: $e"), backgroundColor: Colors.red),
      );
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(userId: _userId ?? 0, token: _userToken ?? ''),
      _userToken != null
          ? WelcomeAPIPage(token: _userToken)
          : LoginApiPage(onLoginSuccess: _onLoginSuccess),
      _userToken != null && _userEmail != null
          ? BookingHistoryScreen(
        userId: _userId ?? 0,
        token: _userToken!,
        email: _userEmail!,
      )
          : LoginApiPage(onLoginSuccess: _onLoginSuccess),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.pink,
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.movie),
            label: "Select Movie",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Account",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: "History",
          ),
        ],
      ),
    );
  }
}