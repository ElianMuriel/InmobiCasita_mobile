import 'package:dio/dio.dart';
import '../config/api_config.dart';
import 'auth_service.dart';

class ApiClient {
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
  ));

  static Dio get dio {
    _dio.interceptors.clear();
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (opt, h) async {
        final t = await AuthService.getAccessToken();
        if (t != null && t.isNotEmpty) opt.headers['Authorization'] = 'Bearer $t';
        return h.next(opt);
      },
      onError: (e, h) async {
        if (e.response?.statusCode == 401 && !(e.requestOptions.extra['_retry'] == true)) {
          e.requestOptions.extra['_retry'] = true;
          final ok = await AuthService.refreshToken();
          if (ok) {
            final response = await _dio.fetch(e.requestOptions);
            return h.resolve(response);
          }
        }
        return h.next(e);
      },
    ));
    return _dio;
  }
}