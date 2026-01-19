import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class AuthService {
  static const _kAccess = 'access_token';
  static const _kRefresh = 'refresh_token';
  static const _kUser = 'user';

  static Future<String?> getAccessToken() async {
    final p = await SharedPreferences.getInstance();
    return p.getString(_kAccess);
  }

  static Future<bool> refreshToken() async {
    final p = await SharedPreferences.getInstance();
    final r = p.getString(_kRefresh);
    if (r == null || r.isEmpty) return false;
    try {
      final res = await Dio().post('${ApiConfig.baseUrl}/auth/refresh/', data: {'refresh': r});
      final access = res.data['access'] as String?;
      if (access != null) {
        await p.setString(_kAccess, access);
        
        // Intentar obtener datos del usuario desde el backend
        final possibleEndpoints = [
          '${ApiConfig.baseUrl}/profile/',
          '${ApiConfig.baseUrl}/auth/profile/',
          '${ApiConfig.baseUrl}/auth/user/',
          '${ApiConfig.baseUrl}/auth/me/',
          '${ApiConfig.baseUrl}/user/',
        ];
        
        for (final endpoint in possibleEndpoints) {
          try {
            final userRes = await Dio().get(
              endpoint,
              options: Options(headers: {'Authorization': 'Bearer $access'}),
            );
            
            if (userRes.data != null) {
              final userData = Map<String, dynamic>.from(userRes.data);
              final user = {
                'username': userData['username'] ?? '',
                'user_id': userData['id'] ?? userData['user_id'],
                'is_staff': userData['is_staff'] ?? false,
              };
              await p.setString(_kUser, jsonEncode(user));
              return true;
            }
          } catch (_) {
            continue;
          }
        }
        
        // Si falla, usar datos del token como fallback
        await _saveUserFromToken(access, p);
        return true;
      }
    } catch (_) {}
    await p.remove(_kAccess);
    await p.remove(_kRefresh);
    await p.remove(_kUser);
    return false;
  }

  static Future<Map<String, dynamic>?> login(String username, String password) async {
    try {
      // Asegurar que no haya barras dobles
      final baseUrl = ApiConfig.baseUrl.endsWith('/') 
          ? ApiConfig.baseUrl.substring(0, ApiConfig.baseUrl.length - 1) 
          : ApiConfig.baseUrl;
      final url = '$baseUrl/auth/login/';
      final loginData = {'username': username, 'password': password};
      
      print('🔐 Intentando login en: $url');
      print('👤 Usuario: $username');
      print('📦 Datos a enviar: $loginData');
      print('🔗 URL completa: $url');
      
      final res = await Dio().post(
        url,
        data: loginData,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );
      final access = res.data['access'] as String?;
      final refresh = res.data['refresh'] as String?;
      if (access == null) {
        print('❌ No se recibió access token en la respuesta');
        return null;
      }
      print('✅ Login exitoso, token recibido');
    final p = await SharedPreferences.getInstance();
    await p.setString(_kAccess, access);
    if (refresh != null) await p.setString(_kRefresh, refresh);
    
    // Obtener datos del usuario desde el backend
    // Intentar varios endpoints posibles
    final possibleEndpoints = [
      '${ApiConfig.baseUrl}/profile/',
      '${ApiConfig.baseUrl}/auth/profile/',
      '${ApiConfig.baseUrl}/auth/user/',
      '${ApiConfig.baseUrl}/auth/me/',
      '${ApiConfig.baseUrl}/user/',
    ];
    
    for (final endpoint in possibleEndpoints) {
      try {
        final userRes = await Dio().get(
          endpoint,
          options: Options(headers: {'Authorization': 'Bearer $access'}),
        );
        
        if (userRes.data != null) {
          final userData = Map<String, dynamic>.from(userRes.data);
          final user = {
            'username': userData['username'] ?? username,
            'user_id': userData['id'] ?? userData['user_id'],
            'is_staff': userData['is_staff'] ?? false,
          };
          print('👤 Datos del usuario desde API ($endpoint): $userData');
          print('💾 Usuario guardado: $user');
          await p.setString(_kUser, jsonEncode(user));
          return user;
        }
      } catch (e) {
        print('⚠️ Endpoint $endpoint no disponible: ${e is DioException ? e.response?.statusCode : e}');
        continue;
      }
    }
    
    print('⚠️ No se encontró endpoint de usuario, usando token básico');
    // Si falla, usar datos del token como fallback
    await _saveUserFromToken(access, p);
    return _parseUser(p);
    } catch (e) {
      print('❌ Error en login: $e');
      if (e is DioException) {
        print('📡 Status Code: ${e.response?.statusCode}');
        print('📄 Response: ${e.response?.data}');
        print('🔗 URL: ${e.requestOptions.uri}');
      }
      rethrow; // Re-lanzar el error para que el login screen lo maneje
    }
  }

  static Future<void> _saveUserFromToken(String access, SharedPreferences p) async {
    try {
      final parts = access.split('.');
      if (parts.length != 3) return;
      final payload = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
      print('🔑 Payload del token: $payload'); // LOG TEMPORAL
      print('👤 is_staff en token: ${payload['is_staff']}'); // LOG TEMPORAL
      final user = {
        'username': payload['username'] ?? payload['user_id']?.toString() ?? '',
        'user_id': payload['user_id'],
        'is_staff': payload['is_staff'] ?? false,
      };
      print('💾 Usuario guardado: $user'); // LOG TEMPORAL
      await p.setString(_kUser, jsonEncode(user));
    } catch (e) {
      print('❌ Error al parsear token: $e'); // LOG TEMPORAL
    }
  }

  static Future<Map<String, dynamic>?> getStoredUser() async {
    final p = await SharedPreferences.getInstance();
    return _parseUser(p);
  }

  static Map<String, dynamic>? _parseUser(SharedPreferences p) {
    final s = p.getString(_kUser);
    if (s == null || s.isEmpty) return null;
    try {
      return Map<String, dynamic>.from(jsonDecode(s));
    } catch (_) {
      return null;
    }
  }

  static Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_kAccess);
    await p.remove(_kRefresh);
    await p.remove(_kUser);
  }

  static Future<bool> isAuthenticated() async => (await getAccessToken())?.isNotEmpty == true;
}