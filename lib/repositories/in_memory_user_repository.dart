import 'dart:convert';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'package:flutter/foundation.dart';
import '../models/user.dart';
import 'user_repository.dart';
import '../widgets/avatar_image.dart';

class InMemoryUserRepository implements UserRepository {
  static const String _storageKey = 'user_manager_data';
  List<UserModel> _users = [];

  InMemoryUserRepository() {
    _loadFromStorage();
  }

  void _loadFromStorage() {
    if (kIsWeb) {
      try {
        final String? data = html.window.localStorage[_storageKey];
        if (data != null) {
          final List<dynamic> decoded = jsonDecode(data);
          _users = decoded.map((item) => UserModel.fromMap(item)).toList();
        } else {
          _initDefault();
        }
      } catch (e) {
        _initDefault();
      }
    } else {
      _initDefault();
    }
  }

  void _initDefault() {
    _users = [
      const UserModel(
        id: 1,
        fullName: 'Default User',
        email: 'default@example.com',
        avatar: defaultAvatarPath,
      ),
    ];
  }

  void _saveToStorage() {
    if (kIsWeb) {
      try {
        final String encoded = jsonEncode(_users.map((u) => u.toMap()).toList());
        html.window.localStorage[_storageKey] = encoded;
      } catch (e) {
        debugPrint('LocalStorage error: $e');
      }
    }
  }

  @override
  Future<List<UserModel>> getUsers() async {
    _loadFromStorage();
    return List<UserModel>.from(_users);
  }

  @override
  Future<void> addUser(UserModel user) async {
    final nextId = _users.isEmpty
        ? 1
        : _users.map((u) => u.id).reduce((a, b) => a > b ? a : b) + 1;
    
    _users.add(user.copyWith(id: nextId));
    _saveToStorage();
  }

  @override
  Future<void> updateUser(UserModel user) async {
    final index = _users.indexWhere((u) => u.id == user.id);
    if (index != -1) {
      _users[index] = user;
      _saveToStorage();
    }
  }

  @override
  Future<void> deleteUser(int id) async {
    _users.removeWhere((u) => u.id == id);
    _saveToStorage();
  }
}
