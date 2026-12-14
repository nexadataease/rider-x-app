// ignore_for_file: file_names

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final String _tokenKey = "riderx_token";
  final String _userIdKey = "user_id";
  final String _resellUserIdKey = "reseller_id";

  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<void> saveUserId(String userId) async {
  await _storage.write(key: _userIdKey, value: userId);
}

  Future<void> saveResellerId(String resellerId) async {
  await _storage.write(key: _resellUserIdKey, value: resellerId);
}

  Future<String?> getUserId() async {
    return await _storage.read(key: _userIdKey);
  }


   Future<String?> getResellerId() async {
    return await _storage.read(key: _resellUserIdKey);
  }

  Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }
}