import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:cinematicticket/apis/base_url.dart';
import 'package:cinematicticket/entities/users.dart';

class AccountApi {
  Future<String?> _getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  Future<bool> create(User accountEntity) async {
    try {
      String? token = await _getToken();
      if (token == null) throw Exception("No token available");

      var response = await http.post(
        Uri.parse("${BaseUrl.url}accountDTO/create"),
        body: json.encode(accountEntity.toMap()),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        dynamic dyn = jsonDecode(response.body);
        return dyn["result"];
      } else {
        throw Exception("Bad Request: ${response.statusCode}");
      }
    } catch (ex) {
      print("Create error: $ex");
      return false;
    }
  }

  Future<bool> update(User accountEntity, String token) async {
    try {
      var response = await http.put(
        Uri.parse("${BaseUrl.url}accountDTO/update"),
        body: json.encode(accountEntity.toMap()),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        dynamic dyn = jsonDecode(response.body);
        return dyn["result"];
      } else {
        throw Exception("Bad Request: ${response.statusCode}");
      }
    } catch (ex) {
      print("Update error: $ex");
      return false;
    }
  }

  Future<bool> active(User accountEntity) async {
    try {
      String? token = await _getToken();
      if (token == null) throw Exception("No token available");

      var response = await http.put(
        Uri.parse("${BaseUrl.url}accountDTO/active"),
        body: json.encode(accountEntity.toMap()),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        dynamic dyn = jsonDecode(response.body);
        return dyn["result"];
      } else {
        throw Exception("Bad Request: ${response.statusCode}");
      }
    } catch (ex) {
      print("Active error: $ex");
      return false;
    }
  }

  Future<User?> findByEmail(String email, String token) async {
    try {
      var response = await http.get(
        Uri.parse("${BaseUrl.url}accountDTO/findByEmail?email=$email"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        dynamic dyn = jsonDecode(response.body);
        return User.fromMap(dyn);
      } else if (response.statusCode == 401) {
        throw Exception("Token expired or unauthorized");
      } else {
        throw Exception("Bad Request: ${response.statusCode}");
      }
    } catch (ex) {
      print("FindByEmail error: $ex");
      return null;
    }
  }

  Future<String?> loginJWT(String email, String password) async {
    try {
      var account = {"email": email, "password": password};

      var response = await http.post(
        Uri.parse("${BaseUrl.url}accountDTO/loginJWT"),
        body: jsonEncode(account),
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        String token = data["token"];
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('jwt_token', token);
        await prefs.setString('user_email', email); // Lưu email để tái sử dụng
        return token;
      } else {
        return null;
      }
    } catch (ex) {
      print("Login error: $ex");
      return null;
    }
  }
}