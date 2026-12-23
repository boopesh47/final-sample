import 'package:flutter/material.dart';

/// The four accessibility barrier types supported by AccessMap.
enum ObstacleCategory {
  brokenRamp(
    id: 'brokenRamp',
    label: 'Broken ramp',
    shortLabel: 'Ramp',
    description: 'Damaged ramp surface, edge or handrail',
    icon: Icons.accessible,
    color: Color(0xFFB3261E),
  ),
  blockedFootpath(
    id: 'blockedFootpath',
    label: 'Blocked footpath',
    shortLabel: 'Footpath',
    description: 'Obstruction blocking a pedestrian path',
    icon: Icons.block,
    color: Color(0xFF9A4A00),
  ),
  missingTactilePaving(
    id: 'missingTactilePaving',
    label: 'Missing tactile paving',
    shortLabel: 'Tactile',
    description: 'Absent or damaged tactile ground surface indicators',
    icon: Icons.grid_on,
    color: Color(0xFF6A4C93),
  ),
  outOfOrderLift(
    id: 'outOfOrderLift',
    label: 'Out-of-order lift',
    shortLabel: 'Lift',
    description: 'Public lift unavailable or unsafe to use',
    icon: Icons.swap_vert,
    color: Color(0xFF1565C0),
  );

  const ObstacleCategory({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.description,
    required this.icon,
    required this.color,
  });

  final String id;
  final String label;
  final String shortLabel;
  final String description;
  final IconData icon;
  final Color color;

  static ObstacleCategory fromId(String? id) {
    for (final value in values) {
      if (value.id == id) return value;
    }
    return brokenRamp;
  }
}

/// Impact level of an accessibility barrier.
enum ReportSeverity {
  critical(id: 'critical', label: 'Critical', rank: 3, color: Color(0xFFB3261E)),
  high(id: 'high', label: 'High', rank: 2, color: Color(0xFF9A4A00)),
  medium(id: 'medium', label: 'Medium', rank: 1, color: Color(0xFF0B6E6E));

  const ReportSeverity({
    required this.id,
    required this.label,
    required this.rank,
    required this.color,
  });

  final String id;
  final String label;
  final int rank;
  final Color color;

  static ReportSeverity fromId(String? id) {
    for (final value in values) {
      if (value.id == id) return value;
    }
    return medium;
  }
}

/// Public lifecycle of a submitted report.
enum ReportStatus {
  queuedOffline(
    id: 'queuedOffline',
    label: 'Queued offline',
    description: 'Saved on this device until synced',
    icon: Icons.cloud_off,
    color: Color(0xFF616161),
    isOpen: true,
  ),
  submitted(
    id: 'submitted',
    label: 'Submitted',
    description: 'Sent to the responsible authority',
    icon: Icons.send,
    color: Color(0xFF1565C0),
    isOpen: true,
  ),
  acknowledged(
    id: 'acknowledged',
    label: 'Acknowledged',
    description: 'Authority has logged the barrier',
    icon: Icons.check_circle_outline,
    color: Color(0xFF6A4C93),
    isOpen: true,
  ),
  inProgress(
    id: 'inProgress',
    label: 'In progress',
    description: 'Repair work has been scheduled',
    icon: Icons.build_outlined,
    color: Color(0xFF9A4A00),
    isOpen: true,
  ),
  fixed(
    id: 'fixed',
    label: 'Fixed',
    description: 'Barrier verified as resolved',
    icon: Icons.verified,
    color: Color(0xFF1B6B3A),
    isOpen: false,
  );

  const ReportStatus({
    required this.id,
    required this.label,
    required this.description,
    required this.icon,
    required this.color,
    required this.isOpen,
  });

  final String id;
  final String label;
  final String description;
  final IconData icon;
  final Color color;
  final bool isOpen;

  static ReportStatus fromId(String? id) {
    for (final value in values) {
      if (value.id == id) return value;
    }
    return submitted;
  }
}

/// One entry in a report's public status timeline.
class StatusEvent {
  const StatusEvent({
    required this.status,
    required this.timestamp,
    required this.note,
    required this.updatedBy,
  });

  final ReportStatus status;
  final DateTime timestamp;
  final String note;
  final String updatedBy;

  Map<String, dynamic> toJson() => {
        'status': status.id,
        'timestamp': timestamp.toIso8601String(),
        'note': note,
        'updatedBy': updatedBy,
      };

  factory StatusEvent.fromJson(Map<String, dynamic> json) {
    return StatusEvent(
      status: ReportStatus.fromId(json['status'] as String?),
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      note: json['note'] as String? ?? '',
      updatedBy: json['updatedBy'] as String? ?? 'Authority portal',
    );
  }
}

/// A single accessibility obstacle report with photo, location and history.
class ObstacleReport {
  const ObstacleReport({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.severity,
    required this.ward,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.authorityId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.confirmations,
    required this.isMine,
    required this.timeline,
    this.photoDataBase64,
  });

  final String id;
  final ObstacleCategory category;
  final String title;
  final String description;
  final ReportSeverity severity;
  final String ward;
  final String address;
  final double latitude;
  final double longitude;
  final String? photoDataBase64;
  final String authorityId;
  final ReportStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int confirmations;
  final bool isMine;
  final List<StatusEvent> timeline;

  bool get isOpen => status.isOpen;

  ObstacleReport copyWith({
    String? id,
    ObstacleCategory? category,
    String? title,
    String? description,
    ReportSeverity? severity,
    String? ward,
    String? address,
    double? latitude,
    double? longitude,
    String? photoDataBase64,
    String? authorityId,
    ReportStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? confirmations,
    bool? isMine,
    List<StatusEvent>? timeline,
  }) {
    return ObstacleReport(
      id: id ?? this.id,
      category: category ?? this.category,
      title: title ?? this.title,
      description: description ?? this.description,
      severity: severity ?? this.severity,
      ward: ward ?? this.ward,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      photoDataBase64: photoDataBase64 ?? this.photoDataBase64,
      authorityId: authorityId ?? this.authorityId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      confirmations: confirmations ?? this.confirmations,
      isMine: isMine ?? this.isMine,
      timeline: timeline ?? this.timeline,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category.id,
        'title': title,
        'description': description,
        'severity': severity.id,
        'ward': ward,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'photoDataBase64': photoDataBase64,
        'authorityId': authorityId,
        'status': status.id,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'confirmations': confirmations,
        'isMine': isMine,
        'timeline': timeline.map((event) => event.toJson()).toList(),
      };

  factory ObstacleReport.fromJson(Map<String, dynamic> json) {
    final rawTimeline = json['timeline'] as List<dynamic>? ?? [];
    return ObstacleReport(
      id: json['id'] as String? ?? 'AM-0000',
      category: ObstacleCategory.fromId(json['category'] as String?),
      title: json['title'] as String? ?? 'Untitled barrier',
      description: json['description'] as String? ?? '',
      severity: ReportSeverity.fromId(json['severity'] as String?),
      ward: json['ward'] as String? ?? 'Unknown ward',
      address: json['address'] as String? ?? 'Address not provided',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      photoDataBase64: json['photoDataBase64'] as String?,
      authorityId: json['authorityId'] as String? ?? 'auth-civic',
      status: ReportStatus.fromId(json['status'] as String?),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
      confirmations: (json['confirmations'] as num?)?.toInt() ?? 0,
      isMine: json['isMine'] as bool? ?? false,
      timeline: rawTimeline
          .whereType<Map<String, dynamic>>()
          .map(StatusEvent.fromJson)
          .toList(),
    );
  }
}
