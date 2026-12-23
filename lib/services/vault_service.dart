import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/api_key_entry.dart';

/// Cofre local: guarda as chaves e o PIN usando o armazenamento seguro
/// da plataforma (Android Keystore via flutter_secure_storage).
///
/// Nada sai do aparelho: não há rede, conta ou sincronização.
class VaultService {
  const VaultService([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  static const String _entriesKey = 'vault_entries_v1';
  static const String _pinHashKey = 'vault_pin_hash_v1';
  static const String _pinSaltKey = 'vault_pin_salt_v1';

  // ---------------------------------------------------------------- chaves

  Future<List<ApiKeyEntry>> loadEntries() async {
    final raw = await _storage.read(key: _entriesKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final entries = decoded
          .whereType<Map<String, dynamic>>()
          .map(ApiKeyEntry.fromJson)
          .toList();
      entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return entries;
    } on FormatException {
      return const [];
    }
  }

  Future<void> saveEntries(List<ApiKeyEntry> entries) async {
    final raw = jsonEncode(entries.map((e) => e.toJson()).toList());
    await _storage.write(key: _entriesKey, value: raw);
  }

  /// Apaga todas as chaves (mantém o PIN).
  Future<void> clearEntries() => _storage.delete(key: _entriesKey);

  // ------------------------------------------------------------------- PIN

  Future<bool> hasPin() async {
    final hash = await _storage.read(key: _pinHashKey);
    return hash != null && hash.isNotEmpty;
  }

  String _hashPin(String pin, String salt) {
    return sha256.convert(utf8.encode('$salt:$pin')).toString();
  }

  String _newSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  /// Define (ou redefine) o PIN. Guardamos apenas hash + salt,
  /// nunca o PIN em texto puro.
  Future<void> setPin(String pin) async {
    final salt = _newSalt();
    await _storage.write(key: _pinSaltKey, value: salt);
    await _storage.write(key: _pinHashKey, value: _hashPin(pin, salt));
  }

  Future<bool> verifyPin(String pin) async {
    final salt = await _storage.read(key: _pinSaltKey);
    final expected = await _storage.read(key: _pinHashKey);
    if (salt == null || expected == null) return false;
    return _hashPin(pin, salt) == expected;
  }

  /// Troca o PIN conferindo o atual. Retorna false se o atual não bater.
  Future<bool> changePin({
    required String currentPin,
    required String newPin,
  }) async {
    if (!await verifyPin(currentPin)) return false;
    await setPin(newPin);
    return true;
  }
}
