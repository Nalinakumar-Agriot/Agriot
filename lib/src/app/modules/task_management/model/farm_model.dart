class FarmModel {
  final int id;
  final String landName;

  FarmModel({required this.id, required this.landName});

  factory FarmModel.fromJson(Map<String, dynamic> json) => FarmModel(
    id: json['id'],
    landName: json['land_name'] ?? '',
  );
}
