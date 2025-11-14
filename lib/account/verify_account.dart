import 'package:cinematicticket/main.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cinematicticket/account/welcome.dart';
import 'package:cinematicticket/apis/account_api.dart';
import 'package:cinematicticket/entities/users.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class VerifyAccountPage extends StatefulWidget {
  const VerifyAccountPage({Key? key}) : super(key: key);

  @override
  VerifyAccountPageState createState() => VerifyAccountPageState();
}

class VerifyAccountPageState extends State<VerifyAccountPage> {
  final securityCodeController = TextEditingController();
  Future<User?>? accountFuture;
  final accountApi = AccountApi();
  String? token;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token = prefs.getString('jwt_token');

    if (token != null) {
      try {
        Map<String, dynamic> decodedToken = JwtDecoder.decode(token!);
        String email = decodedToken['sub'];
        setState(() {
          accountFuture = accountApi.findByEmail(email, token!).catchError((e) {
            Fluttertoast.showToast(msg: "Error loading account information: $e");
            _navigateToLogin();
            return null;
          });
        });
      } catch (e) {
        Fluttertoast.showToast(msg: "Invalid login session!");
        _navigateToLogin();
      }
    } else {
      _navigateToLogin();
    }
  }

  void _navigateToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MainScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Verify Account",
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.deepPurple,
        elevation: 0,
        centerTitle: true,
      ),
      body: FutureBuilder<User?>(
        future: accountFuture,
        builder: (BuildContext context, AsyncSnapshot<User?> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.deepPurple));
          } else if (snapshot.hasData && snapshot.data != null) {
            return _buildVerificationForm(snapshot.data!);
          } else {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Unable to load account information!",
                    style: TextStyle(fontSize: 16, color: Colors.red),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _loadUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text(
                      "Try Again",
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildVerificationForm(User accountEntity) {
    return SingleChildScrollView(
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
          const Text(
            "Enter Verification Code",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "A verification code has been sent to email: ${accountEntity.email}",
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          TextFormField(
            controller: securityCodeController,
            decoration: InputDecoration(
              labelText: "Verification Code",
              prefixIcon: const Icon(Icons.security, color: Colors.deepPurple),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.deepPurple, width: 2),
              ),
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : () => active(accountEntity),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 5,
              ),
              child: _isLoading
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
                  : const Text(
                "Verify",
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void active(User accountEntity) async {
    if (securityCodeController.text.isEmpty) {
      Fluttertoast.showToast(msg: "Please enter the verification code!");
      return;
    }

    if (accountEntity.securityCode == null) {
      Fluttertoast.showToast(msg: "Verification code has not been issued!");
      return;
    }

    setState(() => _isLoading = true);

    if (securityCodeController.text == accountEntity.securityCode) {
      bool isActivated = await accountApi.active(accountEntity);
      if (isActivated) {
        String? newToken = await accountApi.loginJWT(accountEntity.email!, accountEntity.password!);
        if (newToken != null) {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString('jwt_token', newToken);
          await prefs.setString('user_email', accountEntity.email!);
          await prefs.setInt('user_id', accountEntity.userId ?? 0);

          Fluttertoast.showToast(
            msg: "Verification successful!",
            backgroundColor: Colors.green,
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const MainScreen(),
            ),
          );
        } else {
          Fluttertoast.showToast(msg: "Error retrieving new token after verification!");
        }
      } else {
        Fluttertoast.showToast(msg: "Verification failed. Please try again.");
      }
    } else {
      Fluttertoast.showToast(
        msg: "Incorrect verification code!",
        backgroundColor: Colors.red,
      );
    }

    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    securityCodeController.dispose();
    super.dispose();
  }
}