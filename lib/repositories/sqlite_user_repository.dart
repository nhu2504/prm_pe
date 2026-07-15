import '../models/user.dart';
import 'database_helper.dart';
import 'user_repository.dart';

class SQLiteUserRepository implements UserRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  Future<List<UserModel>> getUsers() async {
    return await _dbHelper.getUsers();
  }

  @override
  Future<void> addUser(UserModel user) async {
    await _dbHelper.insertUser(user);
  }

  @override
  Future<void> updateUser(UserModel user) async {
    await _dbHelper.updateUser(user);
  }

  @override
  Future<void> deleteUser(int id) async {
    await _dbHelper.deleteUser(id);
  }
}
