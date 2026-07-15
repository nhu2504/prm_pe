import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/user.dart';
import '../repositories/in_memory_user_repository.dart';
import '../repositories/sqlite_user_repository.dart';
import '../repositories/user_repository.dart';

part 'user_view_model.g.dart';

class UserState {
  final List<UserModel> items;
  final bool isLoading;

  const UserState({
    this.items = const <UserModel>[],
    this.isLoading = false,
  });

  UserState copyWith({
    List<UserModel>? items,
    bool? isLoading,
  }) {
    return UserState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

@riverpod
UserRepository userRepository(UserRepositoryRef ref) {
  if (kIsWeb) {
    return InMemoryUserRepository();
  }
  return SQLiteUserRepository();
}

@riverpod
class UserViewModel extends _$UserViewModel {
  @override
  UserState build() {
    // Khởi tạo dữ liệu ngay khi provider được tạo
    Future.microtask(() => loadUsers());
    return const UserState(isLoading: true);
  }

  UserRepository get _repository => ref.read(userRepositoryProvider);

  Future<void> loadUsers() async {
    state = state.copyWith(isLoading: true);
    try {
      final users = await _repository.getUsers();
      state = state.copyWith(items: users, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> addUser({
    required String fullName,
    required String email,
    required String avatar,
  }) async {
    final newUser = UserModel(
      id: 0,
      fullName: fullName,
      email: email,
      avatar: avatar,
    );

    await _repository.addUser(newUser);
    await loadUsers();
  }

  Future<void> updateUser(UserModel user) async {
    await _repository.updateUser(user);
    await loadUsers();
  }

  Future<void> deleteUser(int id) async {
    await _repository.deleteUser(id);
    await loadUsers();
  }
}
