class Machine {
  final int? id;
  final String name;
  final String number;
  final String serialNumber;
  final String? company;
  final String? imagePath;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Machine({
    this.id,
    required this.name,
    required this.number,
    required this.serialNumber,
    this.company,
    this.imagePath,
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'number': number,
      'serial_number': serialNumber,
      'company': company,
      'image_path': imagePath,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory Machine.fromMap(Map<String, dynamic> map) {
    return Machine(
      id: map['id'] as int?,
      name: map['name'] as String,
      number: map['number'] as String,
      serialNumber: map['serial_number'] as String,
      company: map['company'] as String?,
      imagePath: map['image_path'] as String?,
      createdAt: map['created_at'] != null ? DateTime.parse(map['created_at']) : null,
      updatedAt: map['updated_at'] != null ? DateTime.parse(map['updated_at']) : null,
    );
  }

  Machine copyWith({
    int? id,
    String? name,
    String? number,
    String? serialNumber,
    String? company,
    String? imagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Machine(
      id: id ?? this.id,
      name: name ?? this.name,
      number: number ?? this.number,
      serialNumber: serialNumber ?? this.serialNumber,
      company: company ?? this.company,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
