import 'package:shared_preferences/shared_preferences.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'storage_service.g.dart';

class StorageService {
  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static const String _keySessionId = 'customer_session_id';
  static const String _keyAccessToken = 'admin_access_token';
  static const String _keyRefreshToken = 'admin_refresh_token';
  static const String _keyCustomerAccessToken = 'customer_access_token';
  static const String _keyCustomerRefreshToken = 'customer_refresh_token';

  // Customer Session
  Future<void> saveSessionId(String sessionId) async {
    await _prefs.setString(_keySessionId, sessionId);
  }

  String? getSessionId() {
    return _prefs.getString(_keySessionId);
  }

  Future<void> clearSessionId() async {
    await _prefs.remove(_keySessionId);
  }

  // Customer Auth
  Future<void> saveCustomerAccessToken(String token) async {
    await _prefs.setString(_keyCustomerAccessToken, token);
  }

  String? getCustomerAccessToken() {
    return _prefs.getString(_keyCustomerAccessToken);
  }

  Future<void> clearCustomerAccessToken() async {
    await _prefs.remove(_keyCustomerAccessToken);
  }

  Future<void> saveCustomerRefreshToken(String token) async {
    await _prefs.setString(_keyCustomerRefreshToken, token);
  }

  String? getCustomerRefreshToken() {
    return _prefs.getString(_keyCustomerRefreshToken);
  }

  Future<void> clearCustomerRefreshToken() async {
    await _prefs.remove(_keyCustomerRefreshToken);
  }

  // Admin Auth
  Future<void> saveAccessToken(String token) async {
    await _prefs.setString(_keyAccessToken, token);
  }

  String? getAccessToken() {
    return _prefs.getString(_keyAccessToken);
  }

  Future<void> clearAccessToken() async {
    await _prefs.remove(_keyAccessToken);
  }

  Future<void> saveRefreshToken(String token) async {
    await _prefs.setString(_keyRefreshToken, token);
  }

  String? getRefreshToken() {
    return _prefs.getString(_keyRefreshToken);
  }

  Future<void> clearRefreshToken() async {
    await _prefs.remove(_keyRefreshToken);
  }

  Future<void> clearAll() async {
    await _prefs.clear();
  }

  // Generic methods
  String? getString(String key) => _prefs.getString(key);
  Future<bool> setString(String key, String value) =>
      _prefs.setString(key, value);
  Future<bool> remove(String key) => _prefs.remove(key);
}

// We will initialize SharedPreferences in main.dart and override this provider
@Riverpod(keepAlive: true)
StorageService storageService(Ref ref) {
  throw UnimplementedError('StorageService must be initialized in main.dart');
}
