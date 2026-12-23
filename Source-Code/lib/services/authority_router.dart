import '../models/authority.dart';
import '../models/obstacle_report.dart';

/// Deterministically maps a barrier category and ward to a responsible authority.
class AuthorityRouter {
  const AuthorityRouter(this.authorities);

  final List<Authority> authorities;

  static const Authority defaultAuthority = Authority(
    id: 'auth-civic',
    name: 'Civic Ward Office',
    department: 'General civic services',
    contactEmail: 'access@example.city',
    slaDays: 14,
    wards: [],
    handledCategories: ObstacleCategory.values,
  );

  Authority resolve({
    required ObstacleCategory category,
    required String ward,
  }) {
    final byCategory =
        authorities.where((a) => a.handledCategories.contains(category)).toList();
    if (byCategory.isEmpty) return defaultAuthority;

    for (final authority in byCategory) {
      if (authority.wards.contains(ward)) return authority;
    }
    for (final authority in byCategory) {
      if (authority.wards.isEmpty) return authority;
    }
    return byCategory.first;
  }

  Authority byId(String id) {
    for (final authority in authorities) {
      if (authority.id == id) return authority;
    }
    return defaultAuthority;
  }
}
