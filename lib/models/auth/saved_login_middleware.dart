import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class SavedLoginCredential {
  final String email;
  final String password;

  const SavedLoginCredential({required this.email, required this.password});

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
      };

  factory SavedLoginCredential.fromJson(Map<String, dynamic> json) {
    return SavedLoginCredential(
      email: (json['email'] ?? '').toString(),
      password: (json['password'] ?? '').toString(),
    );
  }
}

class SavedLoginMiddleware {
  static const String _storageKey = 'saved_login_accounts';
  late SharedPreferences _prefs;

  Future<SavedLoginMiddleware> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  Future<List<SavedLoginCredential>> getSavedAccounts() async {
    final rawList = _prefs.getStringList(_storageKey) ?? [];

    return rawList
        .map((raw) {
          try {
            final map = jsonDecode(raw) as Map<String, dynamic>;
            return SavedLoginCredential.fromJson(map);
          } catch (_) {
            return null;
          }
        })
        .whereType<SavedLoginCredential>()
        .toList();
  }

  Future<void> saveAccount({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || password.isEmpty) return;

    final accounts = await getSavedAccounts();

    final deduplicated = accounts
        .where((account) => account.email.toLowerCase() != trimmedEmail.toLowerCase())
        .toList();

    deduplicated.insert(
      0,
      SavedLoginCredential(email: trimmedEmail, password: password),
    );

    final limited = deduplicated.take(5).toList();
    final encoded = limited.map((account) => jsonEncode(account.toJson())).toList();
    await _prefs.setStringList(_storageKey, encoded);
  }

  Future<void> removeAccount(String email) async {
    final accounts = await getSavedAccounts();

    final filtered = accounts
        .where((account) => account.email.toLowerCase() != email.toLowerCase())
        .toList();

    final encoded = filtered.map((account) => jsonEncode(account.toJson())).toList();
    await _prefs.setStringList(_storageKey, encoded);
  }

  Future<void> clearAll() async {
    await _prefs.remove(_storageKey);
  }
}
