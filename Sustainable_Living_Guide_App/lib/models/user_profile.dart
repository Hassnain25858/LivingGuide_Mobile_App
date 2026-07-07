// lib/models/user_profile.dart

class UserProfile {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? location;
  final String? avatarUrl;
  final int ecoScore;
  final String ecoLevel;
  final DateTime joinedAt;
  final EcoStats stats;
  final List<UserBadge> badges;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.location,
    this.avatarUrl,
    required this.ecoScore,
    required this.ecoLevel,
    required this.joinedAt,
    required this.stats,
    required this.badges,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    // uid, Uid, id, Id — sab try karo
    final rawId = json['uid']
        ?? json['Uid']
        ?? json['id']
        ?? json['Id']
        ?? '';

    return UserProfile(
      id:        rawId.toString(),
      name:      json['name']      ?? json['Name']      ?? '',
      email:     json['email']     ?? json['Email']     ?? '',
      phone:     json['phone']     ?? json['Phone'],
      location:  json['location']  ?? json['Location'],
      avatarUrl: json['avatarUrl'] ?? json['AvatarUrl'],
      ecoScore:  json['ecoScore']  ?? json['EcoScore']  ?? 0,
      ecoLevel:  json['ecoLevel']  ?? json['EcoLevel']  ?? 'Beginner',
      joinedAt:  DateTime.tryParse(
                   json['joinedAt'] ?? json['JoinedAt'] ?? '') ?? DateTime.now(),
      stats:  EcoStats.fromJson(json['stats'] ?? json['Stats'] ?? {}),
      badges: (json['badges'] as List<dynamic>?
               ?? json['Badges'] as List<dynamic>?
               ?? [])
          .map((b) => UserBadge.fromJson(b))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'uid':       id,
    'name':      name,
    'email':     email,
    'phone':     phone,
    'location':  location,
    'avatarUrl': avatarUrl,
  };
}

// ─── Eco Stats ────────────────────────────────────────────────────────────────
class EcoStats {
  final double carbonSaved;
  final double wasteReduced;
  final int    challengesCompleted;
  final int    streakDays;
  final double energySaved;

  EcoStats({
    required this.carbonSaved,
    required this.wasteReduced,
    required this.challengesCompleted,
    required this.streakDays,
    required this.energySaved,
  });

  factory EcoStats.fromJson(Map<String, dynamic> json) {
    return EcoStats(
      // camelCase AND PascalCase dono handle karo
      carbonSaved:  (json['carbonSaved']  ?? json['CarbonSaved']  ?? 0).toDouble(),
      wasteReduced: (json['wasteReduced'] ?? json['WasteReduced'] ?? 0).toDouble(),
      challengesCompleted:
          json['challengesCompleted'] ?? json['ChallengesCompleted'] ?? 0,
      streakDays:  json['streakDays']  ?? json['StreakDays']  ?? 0,
      energySaved: (json['energySaved'] ?? json['EnergySaved'] ?? 0).toDouble(),
    );
  }
}

// ─── UserBadge ────────────────────────────────────────────────────────────────
class UserBadge {
  final String   id;
  final String   name;
  final String   icon;
  final String   description;
  final DateTime earnedAt;

  UserBadge({
    required this.id,
    required this.name,
    required this.icon,
    required this.description,
    required this.earnedAt,
  });

  factory UserBadge.fromJson(Map<String, dynamic> json) {
    return UserBadge(
      id:          json['id']          ?? json['Id']          ?? '',
      name:        json['name']        ?? json['Name']        ?? '',
      icon:        json['icon']        ?? json['Icon']        ?? '🏆',
      description: json['description'] ?? json['Description'] ?? '',
      earnedAt:    DateTime.tryParse(
                     json['earnedAt'] ?? json['EarnedAt'] ?? '') ?? DateTime.now(),
    );
  }
}