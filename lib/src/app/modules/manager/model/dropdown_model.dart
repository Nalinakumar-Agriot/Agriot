class DragDown {
  final int id;
  final String name;

  DragDown({required this.id, required this.name});

  factory DragDown.fromJson(Map<String, dynamic> json) =>
      DragDown(id: json['id'], name: json['name']);
}
