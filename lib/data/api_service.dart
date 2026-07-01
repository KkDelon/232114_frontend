import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Use 10.14.203.144 for BlueStacks/Physical Device on the same network
  static const String baseUrl = 'http://10.14.203.144:8000/api';
  
  final Dio _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
  ));

  ApiService() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) {
        // Handle global error handling here if necessary
        return handler.next(e);
      },
    ));
  }

  // --- Token Management ---
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
  }

  // --- Authentication API ---
  Future<Response> register(String name, String email, String password) async {
    return await _dio.post('/auth/register', data: {
      'name': name,
      'email': email,
      'password': password,
    });
  }

  Future<Response> login(String email, String password) async {
    return await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
  }

  Future<Response> logout() async {
    return await _dio.post('/auth/logout');
  }

  Future<Response> getProfile() async {
    return await _dio.get('/auth/me');
  }

  // --- Album CRUD API ---
  Future<Response> getAlbums() async {
    return await _dio.get('/albums');
  }

  Future<Response> createAlbum({
    required int formatId,
    required String title,
    required String artist,
    required int releaseYear,
  }) async {
    return await _dio.post('/albums', data: {
      'format_id': formatId,
      'title': title,
      'artist': artist,
      'release_year': releaseYear,
    });
  }

  Future<Response> updateAlbum({
    required int id,
    required int formatId,
    required String title,
    required String artist,
    required int releaseYear,
  }) async {
    return await _dio.put('/albums/$id', data: {
      'format_id': formatId,
      'title': title,
      'artist': artist,
      'release_year': releaseYear,
    });
  }

  Future<Response> deleteAlbum(int id) async {
    return await _dio.delete('/albums/$id');
  }

  Future<Response> getFormats() async {
    return await _dio.get('/formats');
  }
}
