import 'package:cinematicticket/entities/screen.dart';

class Theater {
  int? theaterId;
  int? brandId;
  int? locationId;
  String? brandImage;
  String? name;
  String? address;
  List<Screen>? screens;

  Theater({
    this.theaterId,
    this.brandId,
    this.locationId,
    this.brandImage,
    this.name,
    this.address,
    this.screens,
  });

  Theater.fromMap(Map<String, dynamic> map) {
    theaterId = map["theaterId"];
    brandId = map["brandId"];
    locationId = map["locationId"];
    brandImage = map["brandImage"];
    name = map["name"];
    address = map["address"];
    screens = map["screens"] != null
        ? (map["screens"] as List<dynamic>)
        .map((screen) => Screen.fromMap(screen))
        .toList()
        : [];
  }

  Map<String, dynamic> toMap() {
    return {
      "theaterId": theaterId,
      "brandId": brandId,
      "locationId": locationId,
      "brandImage": brandImage,
      "name": name,
      "address": address,
      "screens": screens?.map((screen) => screen.toMap()).toList(),
    };
  }
}
