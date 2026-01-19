class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://20.171.254.45/api', // Puerto 80 es el default
  );
  // Para dispositivo físico en la misma red: 'http://192.168.x.x:8000/api'
  // Para iOS simulator: 'http://127.0.0.1:8000/api'
}