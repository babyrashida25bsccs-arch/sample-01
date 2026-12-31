import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class UserProfileData {
  const UserProfileData({
    required this.name,
    required this.email,
    this.phone = '',
    this.area = '',
    this.photoPath,
    this.matchAlerts = true,
    this.sightingAlerts = true,
    this.hideExactLocation = true,
  });

  final String name;
  final String email;
  final String phone;
  final String area;
  final String? photoPath;
  final bool matchAlerts;
  final bool sightingAlerts;
  final bool hideExactLocation;

  UserProfileData copyWith({
    String? name,
    String? email,
    String? phone,
    String? area,
    String? photoPath,
    bool clearPhoto = false,
    bool? matchAlerts,
    bool? sightingAlerts,
    bool? hideExactLocation,
  }) {
    return UserProfileData(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      area: area ?? this.area,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      matchAlerts: matchAlerts ?? this.matchAlerts,
      sightingAlerts: sightingAlerts ?? this.sightingAlerts,
      hideExactLocation: hideExactLocation ?? this.hideExactLocation,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'phone': phone,
        'area': area,
        'photoPath': photoPath,
        'matchAlerts': matchAlerts,
        'sightingAlerts': sightingAlerts,
        'hideExactLocation': hideExactLocation,
      };

  factory UserProfileData.fromJson(Map<String, dynamic> json) => UserProfileData(
        name: (json['name'] as String?) ?? 'Community Member',
        email: (json['email'] as String?) ?? '',
        phone: (json['phone'] as String?) ?? '',
        area: (json['area'] as String?) ?? '',
        photoPath: json['photoPath'] as String?,
        matchAlerts: (json['matchAlerts'] as bool?) ?? true,
        sightingAlerts: (json['sightingAlerts'] as bool?) ?? true,
        hideExactLocation: (json['hideExactLocation'] as bool?) ?? true,
      );
}

class ProfileService {
  static const _key = 'lost_paw_finder_profile_v1';

  Future<UserProfileData> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) {
      return const UserProfileData(name: 'Community Member', email: '');
    }
    return UserProfileData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> save(UserProfileData profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(profile.toJson()));
  }

  Future<void> deleteProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
