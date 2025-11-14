import 'package:intl/intl.dart';

class Brand {
  int? brandId;
  String? name;
  String? brandImage;

  Brand({
    this.brandId,
    this.name,
    this.brandImage,
  });

  Brand.fromMap(Map<String, dynamic> map) {
    brandId = map["brandId"];
    name = map["brandName"] ?? map["name"]; // Linh hoạt với key từ API
    brandImage = map["brandImage"] ?? map["brandImage"]; // Linh hoạt với key từ API
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      "brandId": brandId,
      "brandName": name,
      "brandImage": brandImage,
    };
  }
}
