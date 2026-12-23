import '../../models/authority.dart';
import '../../models/obstacle_report.dart';
import '../../services/authority_router.dart';

/// Clearly labelled sample city data used on first launch (not live municipal data).
abstract final class SeedData {
  static const String dataSourceLabel = 'Sample city data';

  static const List<String> wards = [
    'Central Ward',
    'Northside Ward',
    'Riverside Ward',
    'Eastgate Ward',
    'Hillcrest Ward',
  ];

  static const List<Authority> authorities = [
    Authority(
      id: 'auth-street-access',
      name: 'Street Access & Ramp Unit',
      department: 'Transport and public realm',
      contactEmail: 'street.access@example.city',
      slaDays: 7,
      wards: ['Central Ward', 'Northside Ward'],
      handledCategories: [
        ObstacleCategory.brokenRamp,
        ObstacleCategory.missingTactilePaving,
      ],
    ),
    Authority(
      id: 'auth-south-access',
      name: 'Riverside & Eastgate Access Team',
      department: 'South district public realm',
      contactEmail: 'south.access@example.city',
      slaDays: 9,
      wards: ['Riverside Ward', 'Eastgate Ward', 'Hillcrest Ward'],
      handledCategories: [
        ObstacleCategory.brokenRamp,
        ObstacleCategory.missingTactilePaving,
      ],
    ),
    Authority(
      id: 'auth-footpaths',
      name: 'Footpath Clearance Division',
      department: 'Public works',
      contactEmail: 'footpaths@example.city',
      slaDays: 5,
      wards: [],
      handledCategories: [ObstacleCategory.blockedFootpath],
    ),
    Authority(
      id: 'auth-lifts',
      name: 'Public Lift Maintenance Unit',
      department: 'Public buildings',
      contactEmail: 'lifts@example.city',
      slaDays: 3,
      wards: [],
      handledCategories: [ObstacleCategory.outOfOrderLift],
    ),
  ];

  static List<ObstacleReport> buildReports({DateTime? now}) {
    final base = now ?? DateTime.now();
    final router = AuthorityRouter(authorities);
    final date = (int daysAgo) => base.subtract(Duration(days: daysAgo));

    final entries = <_ReportSeed>[
      _ReportSeed(
        id: 'AM-2026-101',
        category: ObstacleCategory.brokenRamp,
        title: 'Collapsed kerb ramp at Civic Square',
        description:
            'The concrete lip of the ramp has broken away, leaving a 6 cm step for wheelchair users.',
        severity: ReportSeverity.critical,
        ward: 'Central Ward',
        address: 'Civic Square, opposite the library entrance',
        latitude: 28.6139,
        longitude: 77.2090,
        status: ReportStatus.inProgress,
        createdDaysAgo: 9,
        updatedDaysAgo: 2,
        confirmations: 18,
      ),
      _ReportSeed(
        id: 'AM-2026-102',
        category: ObstacleCategory.blockedFootpath,
        title: 'Construction barriers blocking whole footpath',
        description:
            'Scaffolding and stacked materials leave no accessible passage along the pavement.',
        severity: ReportSeverity.critical,
        ward: 'Riverside Ward',
        address: 'Riverside Road near the bus depot',
        latitude: 28.6205,
        longitude: 77.2188,
        status: ReportStatus.acknowledged,
        createdDaysAgo: 4,
        updatedDaysAgo: 1,
        confirmations: 12,
      ),
      _ReportSeed(
        id: 'AM-2026-103',
        category: ObstacleCategory.outOfOrderLift,
        title: 'Station footbridge lift out of service',
        description:
            'Both lifts at the pedestrian footbridge have been out of order since Monday.',
        severity: ReportSeverity.critical,
        ward: 'Central Ward',
        address: 'Central Station, east footbridge',
        latitude: 28.6118,
        longitude: 77.2133,
        status: ReportStatus.fixed,
        createdDaysAgo: 12,
        updatedDaysAgo: 9,
        confirmations: 31,
      ),
      _ReportSeed(
        id: 'AM-2026-104',
        category: ObstacleCategory.missingTactilePaving,
        title: 'Tactile paving missing at pedestrian crossing',
        description:
            'No warning tiles before the carriageway at a busy signalised crossing.',
        severity: ReportSeverity.high,
        ward: 'Northside Ward',
        address: 'Market Street & 4th Avenue crossing',
        latitude: 28.6291,
        longitude: 77.2015,
        status: ReportStatus.fixed,
        createdDaysAgo: 15,
        updatedDaysAgo: 11,
        confirmations: 9,
      ),
      _ReportSeed(
        id: 'AM-2026-105',
        category: ObstacleCategory.brokenRamp,
        title: 'Ramp handrail loose at clinic entrance',
        description:
            'One handrail bracket has come free from the wall, making the ramp unsafe.',
        severity: ReportSeverity.high,
        ward: 'Eastgate Ward',
        address: 'Eastgate Community Clinic, main entrance',
        latitude: 28.6074,
        longitude: 77.2312,
        status: ReportStatus.submitted,
        createdDaysAgo: 2,
        updatedDaysAgo: 2,
        confirmations: 4,
      ),
      _ReportSeed(
        id: 'AM-2026-106',
        category: ObstacleCategory.blockedFootpath,
        title: 'Parked delivery vans across accessible path',
        description:
            'Delivery vehicles regularly block the shared footpath beside the market.',
        severity: ReportSeverity.high,
        ward: 'Central Ward',
        address: 'Wholesale Market Lane',
        latitude: 28.6152,
        longitude: 77.2056,
        status: ReportStatus.fixed,
        createdDaysAgo: 18,
        updatedDaysAgo: 13,
        confirmations: 15,
      ),
      _ReportSeed(
        id: 'AM-2026-107',
        category: ObstacleCategory.outOfOrderLift,
        title: 'Library lift door fails to open',
        description:
            'Lift stops at first floor with doors stuck; staff have posted an out-of-order sign.',
        severity: ReportSeverity.high,
        ward: 'Hillcrest Ward',
        address: 'Hillcrest Public Library',
        latitude: 28.5987,
        longitude: 77.2264,
        status: ReportStatus.inProgress,
        createdDaysAgo: 6,
        updatedDaysAgo: 3,
        confirmations: 7,
      ),
      _ReportSeed(
        id: 'AM-2026-108',
        category: ObstacleCategory.missingTactilePaving,
        title: 'Tactile strip worn out at tram stop',
        description:
            'The boarding edge tactile strip is completely worn away at platform two.',
        severity: ReportSeverity.medium,
        ward: 'Riverside Ward',
        address: 'Riverside Tram Stop, platform 2',
        latitude: 28.6220,
        longitude: 77.2150,
        status: ReportStatus.submitted,
        createdDaysAgo: 1,
        updatedDaysAgo: 1,
        confirmations: 3,
      ),
      _ReportSeed(
        id: 'AM-2026-109',
        category: ObstacleCategory.brokenRamp,
        title: 'Steep ramp with cracked surface at park gate',
        description:
            'Deep cracks and a raised slab make the park entrance ramp difficult to traverse.',
        severity: ReportSeverity.medium,
        ward: 'Northside Ward',
        address: 'Northside Park, west gate',
        latitude: 28.6330,
        longitude: 77.1980,
        status: ReportStatus.fixed,
        createdDaysAgo: 21,
        updatedDaysAgo: 16,
        confirmations: 6,
      ),
      _ReportSeed(
        id: 'AM-2026-110',
        category: ObstacleCategory.blockedFootpath,
        title: 'Utility poles and cables across walkway',
        description:
            'Temporary utility cables lie across the footpath without a protective ramp.',
        severity: ReportSeverity.high,
        ward: 'Eastgate Ward',
        address: 'Eastgate Main Road near post office',
        latitude: 28.6045,
        longitude: 77.2350,
        status: ReportStatus.fixed,
        createdDaysAgo: 14,
        updatedDaysAgo: 10,
        confirmations: 11,
      ),
      _ReportSeed(
        id: 'AM-2026-111',
        category: ObstacleCategory.missingTactilePaving,
        title: 'No tactile guide at hospital entrance',
        description:
            'Entrance to the outpatient block has no guiding tactile path from the drop-off.',
        severity: ReportSeverity.high,
        ward: 'Hillcrest Ward',
        address: 'Hillcrest Hospital, outpatient drop-off',
        latitude: 28.5955,
        longitude: 77.2210,
        status: ReportStatus.acknowledged,
        createdDaysAgo: 5,
        updatedDaysAgo: 3,
        confirmations: 8,
      ),
      _ReportSeed(
        id: 'AM-2026-112',
        category: ObstacleCategory.outOfOrderLift,
        title: 'Pedestrian underpass lift closed for repair',
        description:
            'Underpass lift has been closed with a notice but no alternative step-free route signage.',
        severity: ReportSeverity.medium,
        ward: 'Riverside Ward',
        address: 'Riverside Underpass, north exit',
        latitude: 28.6180,
        longitude: 77.2120,
        status: ReportStatus.fixed,
        createdDaysAgo: 20,
        updatedDaysAgo: 17,
        confirmations: 5,
      ),
      _ReportSeed(
        id: 'AM-2026-113',
        category: ObstacleCategory.blockedFootpath,
        title: 'Overflowing bins narrow pavement to one metre',
        description:
            'Commercial waste bins block the accessible section of the pavement after closing.',
        severity: ReportSeverity.medium,
        ward: 'Northside Ward',
        address: 'Market Street, shopfront row',
        latitude: 28.6275,
        longitude: 77.2030,
        status: ReportStatus.inProgress,
        createdDaysAgo: 7,
        updatedDaysAgo: 4,
        confirmations: 2,
      ),
      _ReportSeed(
        id: 'AM-2026-114',
        category: ObstacleCategory.brokenRamp,
        title: 'Missing edge kerb on pedestrian ramp',
        description:
            'Side kerb is missing on a ramp beside the bus shelter, creating a fall risk.',
        severity: ReportSeverity.medium,
        ward: 'Central Ward',
        address: 'Town Hall Bus Stop, southbound',
        latitude: 28.6125,
        longitude: 77.2075,
        status: ReportStatus.fixed,
        createdDaysAgo: 25,
        updatedDaysAgo: 19,
        confirmations: 10,
      ),
      _ReportSeed(
        id: 'AM-2026-115',
        category: ObstacleCategory.missingTactilePaving,
        title: 'Tactile paving gaps at station concourse',
        description:
            'A section of tactile guidance paving was removed during flooring works and not replaced.',
        severity: ReportSeverity.medium,
        ward: 'Eastgate Ward',
        address: 'Eastgate Transit Concourse',
        latitude: 28.6060,
        longitude: 77.2290,
        status: ReportStatus.submitted,
        createdDaysAgo: 3,
        updatedDaysAgo: 3,
        confirmations: 4,
      ),
      _ReportSeed(
        id: 'AM-2026-116',
        category: ObstacleCategory.outOfOrderLift,
        title: 'Community centre lift out of order',
        description:
            'Lift to the upper hall has failed; notice asks visitors to use the stairs.',
        severity: ReportSeverity.high,
        ward: 'Hillcrest Ward',
        address: 'Hillcrest Community Centre',
        latitude: 28.6005,
        longitude: 77.2245,
        status: ReportStatus.fixed,
        createdDaysAgo: 11,
        updatedDaysAgo: 8,
        confirmations: 14,
      ),
    ];

    return entries
        .map((seed) => seed.toReport(router, date))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
}

class _ReportSeed {
  const _ReportSeed({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.severity,
    required this.ward,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.createdDaysAgo,
    required this.updatedDaysAgo,
    required this.confirmations,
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
  final ReportStatus status;
  final int createdDaysAgo;
  final int updatedDaysAgo;
  final int confirmations;

  ObstacleReport toReport(AuthorityRouter router, DateTime Function(int) date) {
    final authority = router.resolve(category: category, ward: ward);
    final createdAt = date(createdDaysAgo);
    final updatedAt = date(updatedDaysAgo);
    return ObstacleReport(
      id: id,
      category: category,
      title: title,
      description: description,
      severity: severity,
      ward: ward,
      address: address,
      latitude: latitude,
      longitude: longitude,
      photoDataBase64: null,
      authorityId: authority.id,
      status: status,
      createdAt: createdAt,
      updatedAt: updatedAt,
      confirmations: confirmations,
      isMine: false,
      timeline: _buildTimeline(status, createdAt, updatedAt, authority.name),
    );
  }

  static List<StatusEvent> _buildTimeline(
    ReportStatus status,
    DateTime createdAt,
    DateTime updatedAt,
    String authorityName,
  ) {
    const progression = [
      ReportStatus.submitted,
      ReportStatus.acknowledged,
      ReportStatus.inProgress,
      ReportStatus.fixed,
    ];
    if (status == ReportStatus.queuedOffline) {
      return [
        StatusEvent(
          status: ReportStatus.queuedOffline,
          timestamp: createdAt,
          note: 'Saved on this device, waiting to sync.',
          updatedBy: 'You',
        ),
      ];
    }
    final endIndex = progression.indexOf(status);
    if (endIndex < 0) {
      return [
        StatusEvent(
          status: ReportStatus.submitted,
          timestamp: createdAt,
          note: 'Report received by $authorityName.',
          updatedBy: 'AccessMap',
        ),
      ];
    }
    final span = updatedAt.difference(createdAt).inMinutes;
    return List.generate(endIndex + 1, (index) {
      final fraction = endIndex == 0 ? 0.0 : index / endIndex;
      final timestamp = createdAt.add(Duration(minutes: (span * fraction).round()));
      return StatusEvent(
        status: progression[index],
        timestamp: timestamp,
        note: _noteFor(progression[index], authorityName),
        updatedBy: index == 0 ? 'AccessMap' : authorityName,
      );
    });
  }

  static String _noteFor(ReportStatus status, String authorityName) {
    switch (status) {
      case ReportStatus.submitted:
        return 'Report submitted to $authorityName (sample data).';
      case ReportStatus.acknowledged:
        return '$authorityName acknowledged the barrier and logged it for review.';
      case ReportStatus.inProgress:
        return '$authorityName scheduled repair work.';
      case ReportStatus.fixed:
        return 'Repair completed and marked as fixed by $authorityName.';
      case ReportStatus.queuedOffline:
        return 'Saved on this device, waiting to sync.';
    }
  }
}
