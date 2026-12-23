import 'obstacle_report.dart';

/// Responsible municipal authority for one or more barrier categories.
class Authority {
  const Authority({
    required this.id,
    required this.name,
    required this.department,
    required this.contactEmail,
    required this.slaDays,
    required this.wards,
    required this.handledCategories,
  });

  final String id;
  final String name;
  final String department;
  final String contactEmail;
  final int slaDays;
  final List<String> wards;
  final List<ObstacleCategory> handledCategories;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'department': department,
        'contactEmail': contactEmail,
        'slaDays': slaDays,
        'wards': wards,
        'handledCategories': handledCategories.map((c) => c.id).toList(),
      };

  factory Authority.fromJson(Map<String, dynamic> json) {
    final rawWards = json['wards'] as List<dynamic>? ?? [];
    final rawCategories = json['handledCategories'] as List<dynamic>? ?? [];
    return Authority(
      id: json['id'] as String? ?? 'auth-civic',
      name: json['name'] as String? ?? 'Civic Ward Office',
      department: json['department'] as String? ?? 'General civic services',
      contactEmail: json['contactEmail'] as String? ?? 'access@example.city',
      slaDays: (json['slaDays'] as num?)?.toInt() ?? 14,
      wards: rawWards.map((e) => e.toString()).toList(),
      handledCategories: rawCategories
          .map((e) => ObstacleCategory.fromId(e as String?))
          .toList(),
    );
  }
}
