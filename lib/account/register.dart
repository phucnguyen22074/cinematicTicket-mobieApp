import 'package:cinematicticket/account/login.dart';
import 'package:cinematicticket/account/verify_account.dart';
import 'package:cinematicticket/apis/account_api.dart';
import 'package:cinematicticket/entities/users.dart';
import 'package:cinematicticket/main.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({Key? key}) : super(key: key);

  @override
  RegisterPageState createState() => RegisterPageState();
}

class RegisterPageState extends State<RegisterPage> {
  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final dobController = TextEditingController();
  final dateFormat = DateFormat("dd/MM/yyyy");
  final accountAPI = AccountApi();
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage; // Variable to store error message

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Register",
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
            const Text(
              "Register an account",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 30),
            _buildTextField(
              controller: emailController,
              label: "Email",
              icon: Icons.email,
              keyboardType: TextInputType.emailAddress,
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
              readOnly: true,
              onTap: selectStartDate,
            ),
            const SizedBox(height: 20),
            _buildTextField(
              controller: passwordController,
              label: "Password",
              icon: Icons.lock,
              obscureText: _obscurePassword,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility : Icons.visibility_off,
                  color: Colors.deepPurple,
                ),
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
              ),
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
                  "Register",
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            if (_errorMessage != null) // Display error message on the interface
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: goBackToLogin,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  side: const BorderSide(color: Colors.deepPurple, width: 2),
                ),
                child: const Text(
                  "Back to Login",
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.deepPurple,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    Widget? suffixIcon,
    VoidCallback? onTap,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey[600]),
        prefixIcon: Icon(icon, color: Colors.deepPurple),
        suffixIcon: suffixIcon,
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
      keyboardType: keyboardType,
      obscureText: obscureText,
      readOnly: readOnly,
      onTap: onTap,
    );
  }

  void selectStartDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      initialDate: dobController.text.isNotEmpty ? dateFormat.parse(dobController.text) : DateTime.now(),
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
        dobController.text = dateFormat.format(pickedDate);
      });
    }
  }

  bool isValidEmail(String email) {
    return RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$").hasMatch(email);
  }

  bool isValidFullName(String fullName) {
    return RegExp(r'^[a-zA-Z\s]+$').hasMatch(fullName) && fullName.length >= 2;
  }

  bool isValidPassword(String password) {
    return RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}$').hasMatch(password);
  }

  bool isValidAge(String dob) {
    try {
      DateTime birthDate = dateFormat.parse(dob);
      DateTime now = DateTime.now();
      int age = now.year - birthDate.year;
      if (now.month < birthDate.month || (now.month == birthDate.month && now.day < birthDate.day)) {
        age--;
      }
      return age >= 13;
    } catch (e) {
      return false;
    }
  }

  void save() async {
    setState(() => _errorMessage = null); // Reset error message before validation

    // Check for empty fields
    if (emailController.text.isEmpty ||
        fullNameController.text.isEmpty ||
        dobController.text.isEmpty ||
        passwordController.text.isEmpty) {
      setState(() => _errorMessage = "Please fill in all information.");
      return;
    }

    // Validate email
    if (!isValidEmail(emailController.text)) {
      setState(() => _errorMessage = "Invalid email. Please enter a valid format (e.g., abc@example.com).");
      return;
    }
    if (emailController.text.length > 100) {
      setState(() => _errorMessage = "Email must not exceed 100 characters.");
      return;
    }

    // Validate full name
    if (!isValidFullName(fullNameController.text)) {
      setState(() => _errorMessage = "Full name must be at least 2 characters and contain only letters.");
      return;
    }

    // Validate date of birth
    if (!isValidAge(dobController.text)) {
      setState(() => _errorMessage = "Invalid date of birth or you must be at least 13 years old.");
      return;
    }

    // Validate password
    if (!isValidPassword(passwordController.text)) {
      setState(() => _errorMessage = "Password must be at least 8 characters, including uppercase, lowercase, numbers, and special characters.");
      return;
    }

    setState(() => _isLoading = true);

    var account = User(
      email: emailController.text,
      fullName: fullNameController.text,
      dob: dateFormat.parse(dobController.text),
      password: passwordController.text,
    );

    try {
      bool? isSuccess = await accountAPI.create(account);
      if (isSuccess == true) {
        setState(() => _errorMessage = null); // Clear error if successful
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Registration successful! Please verify your account."),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.push(
          context,
          MaterialPageRoute(builder: (ctx) => const VerifyAccountPage()),
        );
      } else {
        setState(() => _errorMessage = "Registration failed. Email may already exist or system error.");
      }
    } catch (e) {
      setState(() => _errorMessage = "Connection error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void goBackToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (ctx) => const MainScreen()),
    );
  }

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    dobController.dispose();
    super.dispose();
  }
}