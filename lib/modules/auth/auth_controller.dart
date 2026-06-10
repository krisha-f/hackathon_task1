import 'package:flutter/material.dart';

class AuthController extends ChangeNotifier {
  // Hardcoded list of users for the hackathon demo
  final List<Map<String, String>> mockUsers = [
    {'id': 'user_1', 'name': 'Player One'},
    {'id': 'user_2', 'name': 'Player Two'},
  ];

  String? _currentUserId;
  String? _userName;

  String? get currentUserId => _currentUserId;
  String? get userName => _userName;
  bool get isAuthenticated => _currentUserId != null;

  // Simple login: sets the user ID to be used in API headers
  void login(String userId) {
    final user = mockUsers.firstWhere((u) => u['id'] == userId);
    _currentUserId = user['id'];
    _userName = user['name'];
    notifyListeners();
  }

  void logout() {
    _currentUserId = null;
    _userName = null;
    notifyListeners();
  }

  // This header will be used in all your API calls
  Map<String, String> get authHeader {
    return {
      'Content-Type': 'application/json',
      'X-User-Id': _currentUserId ?? '',
    };
  }
}