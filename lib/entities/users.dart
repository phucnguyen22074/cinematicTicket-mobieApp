import 'package:intl/intl.dart';

class User {
  int? userId;
  String? email;
  String? password;
  String? fullName;
  DateTime? dob;
  String? securityCode;
  User({
    this.userId,
    this.email,
    this.password,
    this.fullName,
    this.dob,
    this.securityCode
  });
  var dateFormat = DateFormat("dd/MM/yyyy");
  User.fromMap(Map<String, dynamic> map) {
    userId = map["userId"];
    email = map["email"];
    password = map["password"];
    fullName = map["fullName"];
    securityCode = map["securityCode"];
    dob = dateFormat.parse(map["dob"].toString());
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      "userId": userId,
      "email": email,
      "password": password,
      "fullName": fullName,
      "securityCode": securityCode,
      "dob": dateFormat.format(dob!),
    };
  }
}