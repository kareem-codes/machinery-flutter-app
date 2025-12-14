import 'dart:convert';

class DailyStat {
  final int? id;
  final int machineId;
  final DateTime date;
  final String day;
  final int operatingHours;
  final bool isOperational;
  final String? company;
  final String? notes;
  final String? message;
  final List<String> images;
  final String? location;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String? machineName;
  String? machineNumber;

  DailyStat({
    this.id,
    required this.machineId,
    required this.date,
    required this.day,
    required this.operatingHours,
    required this.isOperational,
    this.company,
    this.notes,
    this.message,
    this.images = const [],
    this.location,
    this.createdAt,
    this.updatedAt,
    this.machineName,
    this.machineNumber,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'machine_id': machineId,
      'date': date.toIso8601String().split('T')[0],
      'day': day,
      'operating_hours': operatingHours,
      'is_operational': isOperational ? 1 : 0,
      'company': company,
      'notes': notes,
      'message': message,
      'images_json': jsonEncode(images),
      'location': location,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory DailyStat.fromMap(Map<String, dynamic> map) {
    List<String> imagesList = [];
    if (map['images_json'] != null && map['images_json'].toString().isNotEmpty) {
      try {
        imagesList = List<String>.from(jsonDecode(map['images_json']));
      } catch (e) {
        imagesList = [];
      }
    }

    print('DEBUG: machine_name = ${map['machine_name']}, machine_number = ${map['machine_number']}');

    return DailyStat(
      id: map['id'] as int?,
      machineId: map['machine_id'] as int,
      date: DateTime.parse(map['date']),
      day: map['day'] as String,
      operatingHours: map['operating_hours'] as int,
      isOperational: map['is_operational'] == 1,
      company: map['company'] as String?,
      notes: map['notes'] as String?,
      message: map['message'] as String?,
      images: imagesList,
      location: map['location'] as String?,
      createdAt: map['created_at'] != null ? DateTime.parse(map['created_at']) : null,
      updatedAt: map['updated_at'] != null ? DateTime.parse(map['updated_at']) : null,
      machineName: map['machine_name'] as String?,
      machineNumber: map['machine_number'] as String?,
    );
  }

  DailyStat copyWith({
    int? id,
    int? machineId,
    DateTime? date,
    String? day,
    int? operatingHours,
    bool? isOperational,
    String? company,
    String? notes,
    String? message,
    List<String>? images,
    String? location,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? machineName,
    String? machineNumber,
  }) {
    return DailyStat(
      id: id ?? this.id,
      machineId: machineId ?? this.machineId,
      date: date ?? this.date,
      day: day ?? this.day,
      operatingHours: operatingHours ?? this.operatingHours,
      isOperational: isOperational ?? this.isOperational,
      company: company ?? this.company,
      notes: notes ?? this.notes,
      message: message ?? this.message,
      images: images ?? this.images,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      machineName: machineName ?? this.machineName,
      machineNumber: machineNumber ?? this.machineNumber,
    );
  }
}
