import 'package:intl/intl.dart';

class Director {
  int? id;
  String? name;
  String? imageUrl;

  Director({
    this.id,
    this.name,
    this.imageUrl,
  });

  Director.fromMap(Map<String, dynamic> map) {
    id = map["id"];
    name = map["name"] ?? map["name"]; // Linh hoạt với key từ API
    imageUrl = map["imageUrl"] ?? map["imageUrl"]; // Linh hoạt với key từ API
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      "id": id,
      "name": name,
      "imageUrl": imageUrl,
    };
  }
}
