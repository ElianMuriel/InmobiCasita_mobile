import 'api_client.dart';

class ResourceService {
  ResourceService(this.endpoint);
  final String endpoint;

  Future<Map<String, dynamic>> getAll([Map<String, dynamic>? params]) async {
    final r = await ApiClient.dio.get('/$endpoint/', queryParameters: params);
    return r.data is Map ? Map<String, dynamic>.from(r.data) : {'results': r.data, 'count': (r.data as List).length};
  }

  Future<Map<String, dynamic>> getById(int id) async {
    final r = await ApiClient.dio.get('/$endpoint/$id/');
    return Map<String, dynamic>.from(r.data);
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> data) async {
    final r = await ApiClient.dio.post('/$endpoint/', data: data);
    return Map<String, dynamic>.from(r.data);
  }

  Future<Map<String, dynamic>> update(int id, Map<String, dynamic> data) async {
    final r = await ApiClient.dio.put('/$endpoint/$id/', data: data);
    return Map<String, dynamic>.from(r.data);
  }

  Future<void> delete(int id) async {
    await ApiClient.dio.delete('/$endpoint/$id/');
  }
}

final propietariosService = ResourceService('propietarios');
final clientesService = ResourceService('clientes');
final inmueblesService = ResourceService('inmuebles');
final tiposInmuebleService = ResourceService('tipos-inmueble');
final visitasService = ResourceService('visitas');
final contratosService = ResourceService('contratos');
final pagosService = ResourceService('pagos');
final rolesService = ResourceService('roles');