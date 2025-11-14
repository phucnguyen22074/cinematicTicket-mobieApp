import 'package:cinematicticket/main.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cinematicticket/account/login.dart';
import 'package:cinematicticket/apis/account_api.dart';
import 'package:cinematicticket/entities/users.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class ProfileAPIPage extends StatefulWidget {
  const ProfileAPIPage({Key? key}) : super(key: key);

  @override
  ProfileAPIPageState createState() => ProfileAPIPageState();
}

class ProfileAPIPageState extends State<ProfileAPIPage> {
  final fullNameController = TextEditingController();
  final passwordController = TextEditingController();
  final emailController = TextEditingController();
  final dobController = TextEditingController();
  final accountAPI = AccountApi();
  Future<User?>? accountFuture;

  String? userToken;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('jwt_token');

    if (token != null) {
      try {
        Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
        String email = decodedToken['sub'];
        setState(() {
          userToken = token;
          accountFuture = accountAPI.findByEmail(email, token);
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
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const MainScreen()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Personal Information",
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
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.deepPurple));
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text("Account not found", style: TextStyle(fontSize: 16)));
          }

          var userData = snapshot.data!;
          if (emailController.text.isEmpty) {
            emailController.text = userData.email ?? '';
            fullNameController.text = userData.fullName ?? '';
            dobController.text = userData.dob != null ? DateFormat("dd/MM/yyyy").format(userData.dob!) : '';
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTextField(
                  controller: emailController,
                  label: "Email",
                  icon: Icons.email,
                  enabled: false,
                ),
                const SizedBox(height: 20),
                _buildTextField(
                  controller: passwordController,
                  label: "Password (leave blank if unchanged)",
                  icon: Icons.lock,
                  obscureText: true,
                ),
                const SizedBox(height: 20),
                _buildTextField(
                  controller: fullNameController,
                  label: "Full Name",
                  icon: Icons.person,
                ),
                const SizedBox(height: 20),
                _buildTextField(
                  controller: dobController,
                  label: "Date of Birth",
                  icon: Icons.calendar_today,
                  onTap: selectDob,
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : save,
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
                      "Save Changes",
                      style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    bool enabled = true,
    VoidCallback? onTap,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey[600]),
        prefixIcon: Icon(icon, color: Colors.deepPurple),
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
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
      ),
      obscureText: obscureText,
      enabled: enabled,
      readOnly: onTap != null,
      onTap: onTap,
    );
  }

  void selectDob() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      initialDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.deepPurple,
              onPrimary: Colors.white,
              surface: Colors.white,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        dobController.text = DateFormat("dd/MM/yyyy").format(pickedDate);
      });
    }
  }

  void save() async {
    setState(() => _isLoading = true);

    var dateFormat = DateFormat("dd/MM/yyyy");
    var account = User(
      dob: dateFormat.parse(dobController.text),
      fullName: fullNameController.text,
      email: emailController.text,
      password: passwordController.text.isNotEmpty ? passwordController.text : null,
    );

    bool? result = await accountAPI.update(account, userToken!);

    if (result == true) {
      Fluttertoast.showToast(msg: "Update successful!");
      if (passwordController.text.isNotEmpty) {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.remove('jwt_token');
        await prefs.remove('user_email');
        _navigateToLogin();
      } else {
        Navigator.pop(context);
      }
    } else {
      Fluttertoast.showToast(msg: "Update failed. Please try again.");
    }

    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    fullNameController.dispose();
    passwordController.dispose();
    emailController.dispose();
    dobController.dispose();
    super.dispose();
  }
}