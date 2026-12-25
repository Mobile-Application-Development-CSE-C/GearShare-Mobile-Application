import '../models/user_model.dart';
import '../models/user_role.dart';
import '../utils/api_config.dart';
import '../utils/session_manager.dart';
import 'api_service.dart';

class AuthService {
  static Future<UserModel> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required UserRole role,
    String shopName = '',
  }) async {
    final res = await ApiService.post('${ApiConfig.usersEndpoint}/register', {
      'name': name.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
      'password': password,
      'role': role.isBuyer ? 'buyer' : 'seller',
      'shopName': shopName.trim(),
    });

    final user = UserModel.fromJson(res['data'] as Map<String, dynamic>);
    SessionManager.instance.setUser(user);
    return user;
  }

  static Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final res = await ApiService.post('${ApiConfig.usersEndpoint}/login', {
      'email': email.trim(),
      'password': password,
    });

    final user = UserModel.fromJson(res['data'] as Map<String, dynamic>);
    SessionManager.instance.setUser(user);
    return user;
  }

  static Future<UserModel> updateProfile({
    required String userId,
    required String name,
    required String phone,
    String shopName = '',
    String location = 'Pollachi, Tamil Nadu',
  }) async {
    final res = await ApiService.put('${ApiConfig.usersEndpoint}/$userId', {
      'name': name.trim(),
      'phone': phone.trim(),
      'shopName': shopName.trim(),
      'location': location.trim(),
    });

    final updated = UserModel.fromJson(res['data'] as Map<String, dynamic>);
    SessionManager.instance.updateUser(updated);
    return updated;
  }

  static void logout() {
    SessionManager.instance.clear();
  }
}
