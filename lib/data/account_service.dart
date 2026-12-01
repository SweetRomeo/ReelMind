import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../models/learning_reel.dart';

enum AccountFailure implements Exception {
  credentials,
  registration,
  emailInUse,
  expired,
  rateLimited,
  unavailable,
  storage,
  configuration,
}

class AccountSession {
  AccountSession(
    this.token,
    this.email,
    this.results, {
    Set<LessonId>? savedLessons,
  }) : savedLessons = savedLessons ?? {};

  final String token;
  final String email;
  final Map<LessonId, bool> results;
  final Set<LessonId> savedLessons;

  factory AccountSession.fromJson(Map<String, dynamic> data, String token) {
    final results = data['results'] as Map<String, dynamic>;
    final saved = data['savedLessons'] as List<dynamic>? ?? const [];
    return AccountSession(
      token,
      data['email'] as String,
      {
        for (final lesson in LessonId.values)
          if (results[lesson.storageId] case final bool value) lesson: value,
      },
      savedLessons: {
        for (final lesson in LessonId.values)
          if (saved.contains(lesson.storageId)) lesson,
      },
    );
  }
}

class AccountService {
  AccountService(this.origin);

  factory AccountService.configured() {
    const configured = String.fromEnvironment('REELMIND_API_URL');
    final url = configured.isNotEmpty
        ? Uri.tryParse(configured)
        : kDebugMode
        ? Uri.parse('http://127.0.0.1:8000')
        : kIsWeb
        ? Uri.base
        : null;
    final local =
        url != null && ['localhost', '127.0.0.1', '::1'].contains(url.host);
    return AccountService(
      url != null &&
              url.hasAuthority &&
              (url.scheme == 'https' || (local && url.scheme == 'http'))
          ? Uri.parse(url.origin)
          : null,
    );
  }

  final Uri? origin;
  final _vault = const FlutterSecureStorage();
  String get _key => 'reelmind.session.$origin';

  Future<AccountSession?> restore() async {
    if (origin == null) return null;
    final token = await _vault.read(key: _key);
    if (token == null) return null;
    try {
      final data = await _request('GET', 'me', token: token);
      return AccountSession.fromJson(data, token);
    } on AccountFailure catch (error) {
      if (error != AccountFailure.expired) rethrow;
      await forget(token);
      return null;
    }
  }

  Future<AccountSession> authenticate(
    String email,
    String password, {
    required bool register,
  }) async {
    final data = await _request(
      'POST',
      register ? 'register' : 'login',
      body: {'email': email.trim(), 'password': password},
    );
    final session = AccountSession.fromJson(data, data['token'] as String);
    try {
      await _vault.write(key: _key, value: session.token);
    } catch (_) {
      // Revoke the newly issued session if the device cannot retain it.
      try {
        await _request('POST', 'logout', token: session.token);
      } on AccountFailure {
        // An unreachable server will expire the unretained token.
      }
      throw AccountFailure.storage;
    }
    return session;
  }

  Future<void> save(
    AccountSession session,
    LessonId lesson,
    bool correct,
  ) async {
    await _request(
      'PUT',
      'results/${lesson.storageId}',
      token: session.token,
      body: {'correct': correct},
    );
  }

  Future<void> setLessonSaved(
    AccountSession session,
    LessonId lesson,
    bool saved,
  ) async {
    await _request(
      'PUT',
      'saved-lessons/${lesson.storageId}',
      token: session.token,
      body: {'saved': saved},
    );
  }

  Future<void> signOut(AccountSession session) async {
    try {
      await _request('POST', 'logout', token: session.token);
    } on AccountFailure catch (error) {
      if (error != AccountFailure.expired) rethrow;
    }
    await forget(session.token);
  }

  Future<void> forget(String token) async {
    try {
      if (await _vault.read(key: _key) == token) await _vault.delete(key: _key);
    } catch (_) {
      throw AccountFailure.storage;
    }
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    String? token,
    Map<String, Object>? body,
  }) async {
    final base = origin;
    if (base == null) throw AccountFailure.configuration;
    final uri = base.resolve('/api/accounts/$path');
    final headers = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Token $token',
    };
    final encoded = body == null ? null : jsonEncode(body);
    try {
      final response = await (switch (method) {
        'GET' => http.get(uri, headers: headers),
        'PUT' => http.put(uri, headers: headers, body: encoded),
        _ => http.post(uri, headers: headers, body: encoded),
      }).timeout(const Duration(seconds: 8));
      if (response.statusCode == 429) throw AccountFailure.rateLimited;
      if (response.statusCode == 401) {
        throw token == null
            ? AccountFailure.credentials
            : AccountFailure.expired;
      }
      if (response.statusCode == 409) throw AccountFailure.emailInUse;
      if (response.statusCode == 400 && path == 'register') {
        throw AccountFailure.registration;
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw AccountFailure.unavailable;
      }
      return response.bodyBytes.isEmpty
          ? {}
          : jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    } on http.ClientException {
      throw AccountFailure.unavailable;
    } on TimeoutException {
      throw AccountFailure.unavailable;
    } on FormatException {
      throw AccountFailure.unavailable;
    }
  }
}
