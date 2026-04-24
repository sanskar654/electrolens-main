import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../models/user_profile.dart';
import '../models/quiz_attempt.dart';

class AuthService with ChangeNotifier {
  UserProfile? _currentUser;
  bool _isLoading = false;
  List<UserProfile> _allUsers = [];

  static const String _storageKey = 'electrolens_users_v4';
  static const String _sessionKey = 'current_session_v4';

  UserProfile? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;

  List<UserProfile> get allUsers {
    final all = [..._allUsers];
    all.sort((a, b) => b.points.compareTo(a.points));
    return all;
  }

  AuthService() {
    _loadData();
  }

  Future<void> _loadData() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      
      final usersJson = prefs.getString(_storageKey);
      if (usersJson != null) {
        final List<dynamic> decoded = jsonDecode(usersJson);
        _allUsers = decoded.map((e) => UserProfile.fromJson(e)).toList();
      }

      // Cleanup: Explicitly delete Aryan's account as requested
      _allUsers.removeWhere((u) => u.email.toLowerCase() == 'aryan.darekar24@vit.edu');
      await _saveToDisk();

      final activeId = prefs.getString(_sessionKey);
      if (activeId != null) {
        _currentUser = _allUsers.where((u) => u.id == activeId).firstOrNull;
      }
    } catch (e) {
      debugPrint("Error loading auth data: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  String _hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  Future<bool> register(String name, String email, String password, int age) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800)); 

    final normalizedEmail = email.trim().toLowerCase();
    
    final existingIdx = _allUsers.indexWhere((u) => u.email.toLowerCase() == normalizedEmail);
    if (existingIdx >= 0) {
      debugPrint("Resetting existing account for: $normalizedEmail");
      _allUsers.removeAt(existingIdx);
    }

    final newUser = UserProfile(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      email: normalizedEmail,
      name: name,
      age: age,
      hashedPassword: _hashPassword(password),
      points: 0,
      level: 1,
    );

    _allUsers.add(newUser);
    await _saveToDisk();

    
    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800));

    final normalizedEmail = email.trim().toLowerCase();
    final hashed = _hashPassword(password);

    final user = _allUsers.where((u) => 
      u.email.toLowerCase() == normalizedEmail && 
      u.hashedPassword == hashed
    ).firstOrNull;

    if (user != null) {
      _currentUser = user;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_sessionKey, user.id);
      
      debugPrint("Login success for: ${user.name}");
      _isLoading = false;
      notifyListeners();
      return true;
    }

    debugPrint("Login failed for: $normalizedEmail. Total users in v4: ${_allUsers.length}");
    for(var u in _allUsers) {
       debugPrint(" - Found user: ${u.email}");
    }
    
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    _currentUser = null;
    notifyListeners();
  }

  Future<void> addPoints(int points) async {
    if (_currentUser == null) return;
    
    final newPoints = _currentUser!.points + points;
    final newLevel = (newPoints ~/ 500) + 1;
    
    _currentUser = _currentUser!.copyWith(points: newPoints, level: newLevel);
    
    
    final idx = _allUsers.indexWhere((u) => u.id == _currentUser!.id);
    if (idx >= 0) {
      _allUsers[idx] = _currentUser!;
      await _saveToDisk();
      notifyListeners();
    }
  }

  Future<void> addQuizRecord(QuizAttempt attempt) async {
    if (_currentUser == null) return;
    
    final updatedAttempts = [..._currentUser!.quizAttempts, attempt];
    _currentUser = _currentUser!.copyWith(quizAttempts: updatedAttempts);
    
    
    final idx = _allUsers.indexWhere((u) => u.id == _currentUser!.id);
    if (idx >= 0) {
      _allUsers[idx] = _currentUser!;
      await _saveToDisk();
      notifyListeners();
    }
  }

  Future<void> _saveToDisk() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(_allUsers.map((u) => u.toJson()).toList());
    await prefs.setString(_storageKey, data);
  }

  int getRank(String userId) {
    final sorted = allUsers;
    final index = sorted.indexWhere((u) => u.id == userId);
    return index >= 0 ? index + 1 : sorted.length + 1;
  }

  Future<void> deleteAccountByEmail(String email) async {
    final normalized = email.trim().toLowerCase();
    _allUsers.removeWhere((u) => u.email.toLowerCase() == normalized);
    await _saveToDisk();
    notifyListeners();
  }

  int getXpForNextLevel(int currentLevel) {
    return currentLevel * 500;
  }

  // Helper for Calendar and Graph
  Map<DateTime, int> getDailyXp() {
    if (_currentUser == null) return {};
    
    final Map<DateTime, int> daily = {};
    for (var attempt in _currentUser!.quizAttempts) {
      final date = DateTime(attempt.date.year, attempt.date.month, attempt.date.day);
      daily[date] = (daily[date] ?? 0) + attempt.score;
    }
    return daily;
  }

  List<MapEntry<DateTime, int>> getCumulativeXpHistory() {
    if (_currentUser == null) return [];
    
    final Map<DateTime, int> daily = getDailyXp();
    final sortedDays = daily.keys.toList()..sort();
    
    int totalPoints = _currentUser!.points;
    List<MapEntry<DateTime, int>> history = [];
    DateTime today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

    if (sortedDays.isEmpty) {
      for (int i = 5; i >= 0; i--) {
        DateTime day = today.subtract(Duration(days: i));
        double progressFactor = (6 - i) / 6.0;
        history.add(MapEntry(day, (totalPoints * progressFactor).toInt()));
      }
    } else {
      int currentActivitySum = 0;
      for (var xp in daily.values) currentActivitySum += xp;
      
      int baseXP = totalPoints - currentActivitySum;
      int runningTotal = baseXP > 0 ? baseXP : 0;
      
      if (baseXP > 0) {
        DateTime firstActivityDay = sortedDays.first;
        for (int i = 3; i >= 1; i--) {
          DateTime preDay = firstActivityDay.subtract(Duration(days: i));
          history.add(MapEntry(preDay, (baseXP * (4-i)/4).toInt()));
        }
      }
      
      for (var day in sortedDays) {
        runningTotal += daily[day]!;
        history.add(MapEntry(day, runningTotal));
      }

      if (history.last.key.isBefore(today)) {
        history.add(MapEntry(today, totalPoints));
      } else {
        history[history.length - 1] = MapEntry(today, totalPoints);
      }
    }
    
    return history;
  }
}
