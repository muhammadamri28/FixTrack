class ReportStatus {
  static const String pending = 'Menunggu';
  static const String inProgress = 'Diproses';
  static const String completed = 'Selesai';

  static const List<String> values = [pending, inProgress, completed];
}

class ReportPriority {
  static const String low = 'Rendah';
  static const String medium = 'Sedang';
  static const String high = 'Tinggi';

  static const List<String> values = [low, medium, high];
}

class ReportModel {
  const ReportModel({
    this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.location,
    required this.priority,
    required this.status,
    this.photoPath,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String title;
  final String category;
  final String description;
  final String location;
  final String priority;
  final String status;
  final String? photoPath;
  final DateTime createdAt;
  final DateTime updatedAt;

  ReportModel copyWith({
    int? id,
    String? title,
    String? category,
    String? description,
    String? location,
    String? priority,
    String? status,
    String? photoPath,
    bool removePhoto = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ReportModel(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      location: location ?? this.location,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      photoPath: removePhoto ? null : (photoPath ?? this.photoPath),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'category': category,
      'description': description,
      'location': location,
      'priority': priority,
      'status': status,
      'photo_path': photoPath,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory ReportModel.fromMap(Map<String, Object?> map) {
    return ReportModel(
      id: map['id'] as int?,
      title: map['title'] as String? ?? '',
      category: map['category'] as String? ?? 'Lainnya',
      description: map['description'] as String? ?? '',
      location: map['location'] as String? ?? '',
      priority: map['priority'] as String? ?? ReportPriority.medium,
      status: map['status'] as String? ?? ReportStatus.pending,
      photoPath: map['photo_path'] as String?,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
