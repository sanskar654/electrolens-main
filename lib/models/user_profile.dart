import 'package:flutter/material.dart';
import 'quiz_attempt.dart';

class UserProfile {
  final String id;
  final String email;
  final String name;
  final int age;
  final String hashedPassword;
  final int level;
  final int points;
  final List<String> scannedComponentIds;
  final List<String> unlockedAchievements;
  final List<QuizAttempt> quizAttempts;

  UserProfile({
    required this.id,
    required this.email,
    required this.name,
    this.age = 0,
    this.hashedPassword = '',
    this.level = 1,
    this.points = 0,
    this.scannedComponentIds = const [],
    this.unlockedAchievements = const [],
    this.quizAttempts = const [],
  });

  UserProfile copyWith({
    String? name,
    int? age,
    String? hashedPassword,
    int? level,
    int? points,
    List<String>? scannedComponentIds,
    List<String>? unlockedAchievements,
    List<QuizAttempt>? quizAttempts,
  }) {
    return UserProfile(
      id: id,
      email: email,
      name: name ?? this.name,
      age: age ?? this.age,
      hashedPassword: hashedPassword ?? this.hashedPassword,
      level: level ?? this.level,
      points: points ?? this.points,
      scannedComponentIds: scannedComponentIds ?? this.scannedComponentIds,
      unlockedAchievements: unlockedAchievements ?? this.unlockedAchievements,
      quizAttempts: quizAttempts ?? this.quizAttempts,
    );
  }

  // To/From JSON for future database
  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'name': name,
    'age': age,
    'hashedPassword': hashedPassword,
    'level': level,
    'points': points,
    'scanned': scannedComponentIds,
    'achievements': unlockedAchievements,
    'quizAttempts': quizAttempts.map((e) => e.toJson()).toList(),
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id: json['id'],
    email: json['email'],
    name: json['name'],
    age: json['age'] ?? 0,
    hashedPassword: json['hashedPassword'] ?? '',
    level: json['level'] ?? 1,
    points: json['points'] ?? 0,
    scannedComponentIds: List<String>.from(json['scanned'] ?? []),
    unlockedAchievements: List<String>.from(json['achievements'] ?? []),
    quizAttempts: (json['quizAttempts'] as List? ?? []).map((e) => QuizAttempt.fromJson(e)).toList(),
  );
}
