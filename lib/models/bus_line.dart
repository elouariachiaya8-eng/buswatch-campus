class BusLine {
  final int? id;
  final String code;
  final String name;
  final String colorHex;

  const BusLine({
    this.id,
    required this.code,
    required this.name,
    required this.colorHex,
  });

  // Objet Dart -> Map pour SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'color_hex': colorHex,
    };
  }

  // Map SQLite -> objet Dart
  factory BusLine.fromMap(Map<String, dynamic> m) {
    return BusLine(
      id: m['id'] as int?,
      code: m['code'] as String,
      name: m['name'] as String,
      colorHex: m['color_hex'] as String,
    );
  }
}