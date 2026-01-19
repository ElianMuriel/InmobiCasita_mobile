import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  Map<String, dynamic>? _user;
  bool _loading = true;

  Map<String, dynamic>? get user => _user;
  bool get loading => _loading;
  bool get isAuthenticated => _user != null;
  bool get isAdmin {
    final isStaff = _user?['is_staff'] == true;
    print('🔍 Verificando isAdmin - user: $_user, is_staff: ${_user?['is_staff']}, resultado: $isStaff'); // LOG TEMPORAL
    return isStaff;
  }

  Future<void> init() async {
    _loading = true;
    notifyListeners();
    if (await AuthService.isAuthenticated()) _user = await AuthService.getStoredUser();
    _loading = false;
    notifyListeners();
  }

  Future<bool> login(String username, String password) async {
    final u = await AuthService.login(username, password);
    _user = u;
    print('📝 Usuario después de login: $_user'); // LOG TEMPORAL
    print('👑 Es admin? ${_user?['is_staff']}'); // LOG TEMPORAL
    notifyListeners();
    return u != null;
  }

  Future<void> logout() async {
    await AuthService.logout();
    _user = null;
    notifyListeners();
  }
}