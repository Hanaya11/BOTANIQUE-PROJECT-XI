import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  final int id;
  final String name;
  final String email;
  final String role;

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: int.parse(json['id_user'].toString()),
    name: json['nama']?.toString() ?? '',
    email: json['email']?.toString() ?? '',
    role: json['role']?.toString() ?? 'customer',
  );
}

class ApiService {
  ApiService._();

  static final ApiService instance = ApiService._();
  static const _apiRoot = String.fromEnvironment(
    'BOTANIQUE_API_URL',
    defaultValue: 'http://192.168.1.7:3000/api',
  );

  String? _token;
  AuthUser? _user;

  AuthUser? get user => _user;
  bool get isAuthenticated => _token != null && _user != null;

  Future<AuthUser?> restoreSession() async {
    final preferences = await SharedPreferences.getInstance();
    final token = preferences.getString('auth_token');
    final id = preferences.getInt('user_id');
    if (token == null || id == null) return null;

    _token = token;
    _user = AuthUser(
      id: id,
      name: preferences.getString('user_name') ?? '',
      email: preferences.getString('user_email') ?? '',
      role: preferences.getString('user_role') ?? 'customer',
    );
    return _user;
  }

  Future<AuthUser> login(
    String email,
    String password, {
    required bool rememberMe,
  }) async {
    final data = await _request(
      'POST',
      '/users/login',
      body: {'email': email, 'password': password},
      authenticated: false,
    );
    final userData = Map<String, dynamic>.from(data['user'] as Map);
    final user = AuthUser.fromJson(userData);
    final token = data['token']?.toString();
    if (token == null || token.isEmpty) {
      throw const ApiException('Server tidak mengirim token login.');
    }

    _token = token;
    _user = user;
    final preferences = await SharedPreferences.getInstance();
    if (rememberMe) {
      await preferences.setString('auth_token', token);
      await preferences.setInt('user_id', user.id);
      await preferences.setString('user_name', user.name);
      await preferences.setString('user_email', user.email);
      await preferences.setString('user_role', user.role);
    } else {
      await preferences.remove('auth_token');
      await preferences.remove('user_id');
      await preferences.remove('user_name');
      await preferences.remove('user_email');
      await preferences.remove('user_role');
    }
    return user;
  }

  Future<void> register(String name, String email, String password) async {
    await _request(
      'POST',
      '/users/register',
      body: {'nama': name, 'email': email, 'password': password},
      authenticated: false,
    );
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove('auth_token');
    await preferences.remove('user_id');
    await preferences.remove('user_name');
    await preferences.remove('user_email');
    await preferences.remove('user_role');
  }

  Future<List<Map<String, dynamic>>> products() async =>
      _list(await _request('GET', '/produk', authenticated: false));

  Future<List<Map<String, dynamic>>> categories() async =>
      _list(await _request('GET', '/kategori', authenticated: false));

  Future<void> addProduct({
    required int categoryId,
    required String name,
    required String description,
    required int price,
    required int stock,
    required XFile image,
  }) async {
    final token = _token;
    if (token == null || token.isEmpty) {
      throw const ApiException('Sesi login berakhir. Silakan login kembali.');
    }

    final request = http.MultipartRequest('POST', Uri.parse('$_apiRoot/produk'))
      ..headers['Authorization'] = 'Bearer $token'
      ..fields.addAll({
        'id_kategori': categoryId.toString(),
        'nama_produk': name,
        'deskripsi': description,
        'harga': price.toString(),
        'stok': stock.toString(),
      })
      ..files.add(
        http.MultipartFile.fromBytes(
          'gambar',
          await image.readAsBytes(),
          filename: image.name,
        ),
      );

    late final http.Response response;
    try {
      final streamedResponse = await request.send();
      response = await http.Response.fromStream(streamedResponse);
    } on http.ClientException catch (error) {
      throw ApiException('Tidak dapat terhubung ke server: ${error.message}');
    } catch (error) {
      throw ApiException('Permintaan tambah produk gagal: $error');
    }

    dynamic data;
    try {
      data = response.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(response.body);
    } on FormatException {
      throw const ApiException(
        'Server mengirim respons yang tidak dapat dibaca.',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = data is Map ? data['message']?.toString() : null;
      throw ApiException(message ?? 'Gagal menambahkan produk.');
    }
  }

  Future<List<Map<String, dynamic>>> cart() async =>
      _list(await _request('GET', '/keranjang'));

  Future<void> addToCart(int productId, int quantity) async {
    await _request(
      'POST',
      '/keranjang',
      body: {'id_produk': productId, 'jumlah': quantity},
    );
  }

  Future<void> updateCartItem(int id, int quantity) async {
    await _request('PUT', '/keranjang/$id', body: {'jumlah': quantity});
  }

  Future<void> removeCartItem(int id) async {
    await _request('DELETE', '/keranjang/$id');
  }

  Future<List<Map<String, dynamic>>> addresses() async =>
      _list(await _request('GET', '/alamat'));

  Future<void> addAddress({
    required String recipient,
    required String phone,
    required String address,
  }) async {
    await _request(
      'POST',
      '/alamat',
      body: {
        'nama_penerima': recipient,
        'no_telepon': phone,
        'alamat_lengkap': address,
      },
    );
  }

  Future<List<Map<String, dynamic>>> orders() async =>
      _list(await _request('GET', '/pesanan'));

  Future<void> checkout({
    required int addressId,
    required String paymentMethod,
  }) async {
    await _request(
      'POST',
      '/pesanan/checkout',
      body: {'id_alamat': addressId, 'metode_pembayaran': paymentMethod},
    );
  }

  Future<AuthUser> updateProfile({
    required String name,
    required String email,
  }) async {
    final data = await _request(
      'PUT',
      '/users/me',
      body: {'nama': name, 'email': email},
    );
    final updatedUser = AuthUser.fromJson(
      Map<String, dynamic>.from(data['user'] as Map),
    );
    _user = updatedUser;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('user_name', updatedUser.name);
    await preferences.setString('user_email', updatedUser.email);
    return updatedUser;
  }

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) async {
    final uri = Uri.parse('$_apiRoot$path');
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (authenticated && _token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }

    late final http.Response response;
    try {
      switch (method) {
        case 'GET':
          response = await http.get(uri, headers: headers);
          break;
        case 'POST':
          response = await http.post(
            uri,
            headers: headers,
            body: jsonEncode(body),
          );
          break;
        case 'PUT':
          response = await http.put(
            uri,
            headers: headers,
            body: jsonEncode(body),
          );
          break;
        case 'DELETE':
          response = await http.delete(uri, headers: headers);
          break;
        default:
          throw ArgumentError.value(method, 'method');
      }
    } on http.ClientException catch (error) {
      throw ApiException('Tidak dapat terhubung ke server: ${error.message}');
    } catch (error) {
      if (error is ApiException) rethrow;
      throw ApiException('Permintaan ke server gagal: $error');
    }

    dynamic data;
    try {
      data = response.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(response.body);
    } on FormatException {
      throw ApiException('Server mengirim respons yang tidak dapat dibaca.');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = data is Map ? data['message']?.toString() : null;
      throw ApiException(
        message ?? 'Permintaan gagal (${response.statusCode}).',
      );
    }
    return data;
  }

  List<Map<String, dynamic>> _list(dynamic data) {
    if (data is! List) {
      throw const ApiException('Format data dari server tidak sesuai.');
    }
    return data.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }
}
