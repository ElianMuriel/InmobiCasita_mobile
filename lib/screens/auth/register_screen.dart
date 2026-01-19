import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/resource_service.dart';
import '../../config/api_config.dart';
import '../../providers/auth_provider.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar Cliente'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/login'),
        ),
      ),
      body: const _RegisterForm(),
    );
  }
}

class _RegisterForm extends StatefulWidget {
  const _RegisterForm();

  @override
  State<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<_RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _nombreController = TextEditingController();
  final _apellidoController = TextEditingController();
  final _identificacionController = TextEditingController();
  final _emailController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _direccionController = TextEditingController();
  String? _error;
  String? _success;
  bool _loading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nombreController.dispose();
    _apellidoController.dispose();
    _identificacionController.dispose();
    _emailController.dispose();
    _telefonoController.dispose();
    _direccionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _error = null;
      _success = null;
      _loading = true;
    });

    try {
      final data = {
        'username': _usernameController.text.trim(),
        'password': _passwordController.text,
        'nombres': _nombreController.text.trim(),
        'apellidos': _apellidoController.text.trim(),
        'identificacion': _identificacionController.text.trim(),
        'email': _emailController.text.trim(),
        'telefono': _telefonoController.text.trim(),
        'direccion': _direccionController.text.trim(),
      };

      print('🔗 Intentando registrar cliente en: ${ApiConfig.baseUrl}/auth/register/');
      print('📦 Datos a enviar: ${data.containsKey('password') ? {...data, 'password': '***'} : data}');

      // Llamar al endpoint de registro que crea User + Cliente
      final dio = Dio();
      final res = await dio.post(
        '${ApiConfig.baseUrl}/auth/register/',
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      if (!mounted) return;

      // Si el registro devuelve tokens, iniciar sesión automáticamente
      if (res.data != null && res.data['access'] != null) {
        // Guardar tokens y datos del usuario
        final access = res.data['access'] as String;
        final refresh = res.data['refresh'] as String?;
        
        final p = await SharedPreferences.getInstance();
        await p.setString('access_token', access);
        if (refresh != null) await p.setString('refresh_token', refresh);
        
        // Obtener datos del usuario
        try {
          final userRes = await dio.get(
            '${ApiConfig.baseUrl}/profile/',
            options: Options(headers: {'Authorization': 'Bearer $access'}),
          );
          if (userRes.data != null) {
            final userData = Map<String, dynamic>.from(userRes.data);
            final user = {
              'username': userData['username'] ?? _usernameController.text.trim(),
              'user_id': userData['id'],
              'is_staff': userData['is_staff'] ?? false,
            };
            await p.setString('user', jsonEncode(user));
          }
        } catch (_) {}
        
        setState(() {
          _success = 'Registro exitoso. Iniciando sesión...';
          _loading = false;
        });
        
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) {
          // Recargar el provider y redirigir
          context.read<AuthProvider>().init();
          context.go('/');
        }
      } else {
        setState(() {
          _success = 'Cliente registrado exitosamente';
          _loading = false;
        });
        
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) context.go('/login');
      }
    } catch (e) {
      if (!mounted) return;

      // Log detallado del error
      print('❌ Error al registrar cliente: $e');
      if (e is DioException) {
        print('📡 Status Code: ${e.response?.statusCode}');
        print('📄 Response: ${e.response?.data}');
        print('🔗 URL: ${e.requestOptions.uri}');
      }

      String errorMessage = 'Error al registrar cliente. Por favor intenta nuevamente.';

      if (e is DioException) {
        if (e.response != null) {
          // Error del servidor (400, 404, 500, etc.)
          final statusCode = e.response!.statusCode;
          final responseData = e.response!.data;

          if (statusCode == 400) {
            // Error de validación
            if (responseData is Map && responseData.containsKey('detail')) {
              errorMessage = responseData['detail'].toString();
            } else if (responseData is Map) {
              // Mostrar el primer error de validación
              final errors = responseData.values.first;
              if (errors is List && errors.isNotEmpty) {
                errorMessage = errors.first.toString();
              } else {
                errorMessage = 'Datos inválidos. Verifica la información ingresada.';
              }
            }
          } else if (statusCode == 500) {
            errorMessage = 'Error del servidor. Por favor intenta más tarde.';
          } else if (statusCode == 404) {
            errorMessage = 'Endpoint no encontrado. Verifica la configuración.';
          } else if (statusCode == 403) {
            errorMessage = 'No tienes permiso para realizar esta acción.';
          }
        } else if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout) {
          errorMessage = 'Tiempo de espera agotado. Verifica tu conexión a internet.';
        } else if (e.type == DioExceptionType.connectionError) {
          errorMessage = 'No se pudo conectar al servidor. Verifica que la API esté disponible.';
        }
      }

      setState(() {
        _error = errorMessage;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: 'Usuario',
                border: OutlineInputBorder(),
                hintText: 'Nombre de usuario para iniciar sesión',
              ),
              enabled: !_loading,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El usuario es requerido';
                }
                if (value.trim().length < 3) {
                  return 'El usuario debe tener al menos 3 caracteres';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: 'Contraseña',
                border: OutlineInputBorder(),
              ),
              enabled: !_loading,
              obscureText: true,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'La contraseña es requerida';
                }
                if (value.length < 6) {
                  return 'La contraseña debe tener al menos 6 caracteres';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _confirmPasswordController,
              decoration: const InputDecoration(
                labelText: 'Confirmar Contraseña',
                border: OutlineInputBorder(),
              ),
              enabled: !_loading,
              obscureText: true,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Confirma tu contraseña';
                }
                if (value != _passwordController.text) {
                  return 'Las contraseñas no coinciden';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nombreController,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                border: OutlineInputBorder(),
              ),
              enabled: !_loading,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El nombre es requerido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _apellidoController,
              decoration: const InputDecoration(
                labelText: 'Apellido',
                border: OutlineInputBorder(),
              ),
              enabled: !_loading,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El apellido es requerido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _identificacionController,
              decoration: const InputDecoration(
                labelText: 'Identificación',
                border: OutlineInputBorder(),
                hintText: 'Cédula, DNI, Pasaporte, etc.',
              ),
              enabled: !_loading,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'La identificación es requerida';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
              enabled: !_loading,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El email es requerido';
                }
                if (!value.contains('@')) {
                  return 'Ingresa un email válido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _telefonoController,
              decoration: const InputDecoration(
                labelText: 'Teléfono',
                border: OutlineInputBorder(),
              ),
              enabled: !_loading,
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El teléfono es requerido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _direccionController,
              decoration: const InputDecoration(
                labelText: 'Dirección',
                border: OutlineInputBorder(),
              ),
              enabled: !_loading,
              maxLines: 2,
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(
                _error!,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            ],
            if (_success != null) ...[
              const SizedBox(height: 16),
              Text(
                _success!,
                style: const TextStyle(color: Colors.green),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loading ? null : _submit,
              child: Text(_loading ? 'Registrando...' : 'Registrarse'),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Ya tienes cuenta, '),
                GestureDetector(
                  onTap: () => context.go('/login'),
                  child: const Text(
                    'inicia sesión',
                    style: TextStyle(
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
