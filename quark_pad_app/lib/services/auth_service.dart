import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  AuthService._();
  static final instance = AuthService._();

  final _storage = const FlutterSecureStorage();
  static const _cookieKey = 'quark_cookie';

  Future<bool> hasValidCookie() async {
    final c = await getCookie();
    return c != null && c.contains('__pus');
  }

  Future<String?> getCookie() => _storage.read(key: _cookieKey);

  Future<void> saveCookie(String cookie) async {
    await _storage.write(key: _cookieKey, value: cookie);
  }

  Future<void> logout() async {
    await _storage.delete(key: _cookieKey);
  }
}
