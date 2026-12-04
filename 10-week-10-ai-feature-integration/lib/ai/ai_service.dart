import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

/// Service untuk berkomunikasi dengan Gemini AI API.
///
/// Fitur utama:
/// - API key disimpan aman via [FlutterSecureStorage] (tidak pernah hardcode).
/// - Validasi privasi input sebelum dikirim ke API.
/// - Local in-memory cache untuk menghindari panggilan berulang.
/// - Rate limiter: maksimal [_maxRequestsPerSession] request per sesi.
/// - Fallback lokal jika API tidak tersedia / key belum diatur.
class AiService {
  static const String _apiKeyStorageKey = 'ai_api_key';
  static const String _systemPrompt =
      'Kamu asisten kampus ramah, jawab dalam Bahasa Indonesia, maksimal 2 kalimat.';
  static const List<String> _models = [
    'gemini-2.5-flash',
    'gemini-2.0-flash',
    'gemini-flash-latest',
  ];
  static const String _apiHost =
      'https://generativelanguage.googleapis.com/v1beta/models';
  static const int _maxRequestsPerSession = 20;

  static const String _fallbackResponse =
      'Maaf, layanan AI sementara tidak tersedia. '
      'Untuk informasi jadwal, hubungi akademik kampus atau cek portal mahasiswa.';

  final FlutterSecureStorage _storage;
  final http.Client _client;

  /// Cache in-memory: normalized question → jawaban AI.
  final Map<String, String> _cache = {};

  /// Model yang berhasil merespons pada sesi ini agar tidak mengulang 404.
  String? _resolvedModel;

  /// Jumlah request yang sudah dikirim ke API dalam sesi ini.
  int _requestCount = 0;

  AiService({FlutterSecureStorage? storage, http.Client? client})
      : _storage = storage ?? const FlutterSecureStorage(),
        _client = client ?? http.Client();

  // ---------------------------------------------------------------------------
  // API Key management
  // ---------------------------------------------------------------------------

  /// Membaca API key yang tersimpan di secure storage. Null jika belum diatur.
  Future<String?> getApiKey() async {
    final key = await _storage.read(key: _apiKeyStorageKey);
    return key?.trim();
  }

  /// Menyimpan [key] ke secure storage (di-trim) dan membersihkan cache lama.
  Future<void> saveApiKey(String key) async {
    final trimmed = key.trim();
    if (trimmed.isEmpty) {
      await _storage.delete(key: _apiKeyStorageKey);
    } else {
      await _storage.write(key: _apiKeyStorageKey, value: trimmed);
    }
    clearCache();
  }

  // ---------------------------------------------------------------------------
  // Privacy validation
  // ---------------------------------------------------------------------------

  /// Memvalidasi bahwa [input] tidak mengandung data pribadi sensitif.
  /// Melempar [Exception] dengan pesan ramah jika terdeteksi.
  void _validatePrivacy(String input) {
    // NIK: 16 digit berurutan
    final nikPattern = RegExp(r'\b\d{16}\b');
    // Nomor telepon Indonesia: diawali 08 atau +62
    final phonePattern = RegExp(r'(^|\s)(08|\+62)\d{8,12}');
    // Alamat email
    final emailPattern = RegExp(
      r'[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}',
    );
    // Kata kunci sensitif
    const sensitiveKeywords = ['password', 'alamat'];

    if (nikPattern.hasMatch(input)) {
      throw Exception(
        'Input mengandung nomor NIK. Jangan kirim data pribadi ke AI.',
      );
    }
    if (phonePattern.hasMatch(input)) {
      throw Exception(
        'Input mengandung nomor telepon. Jangan kirim data pribadi ke AI.',
      );
    }
    if (emailPattern.hasMatch(input)) {
      throw Exception(
        'Input mengandung alamat email. Jangan kirim data pribadi ke AI.',
      );
    }
    for (final kw in sensitiveKeywords) {
      if (input.toLowerCase().contains(kw)) {
        throw Exception(
          'Input mengandung data sensitif ($kw). Silakan ubah pertanyaan Anda.',
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Core: ask
  // ---------------------------------------------------------------------------

  /// Mengirim [question] ke Gemini API dan mengembalikan jawaban teks.
  ///
  /// Urutan eksekusi:
  /// 1. Validasi privasi → [_validatePrivacy]
  /// 2. Cek cache → kembalikan jika tersedia
  /// 3. Cek rate limit → kembalikan pesan batas jika tercapai
  /// 4. Ambil API key → kembalikan pesan setup jika kosong
  /// 5. POST ke Gemini API
  /// 6. Parse respons → cache → increment counter
  Future<String> ask(String question) async {
    // 1. Validasi privasi
    _validatePrivacy(question);

    // 2. Cek cache
    final cacheKey = question.trim().toLowerCase();
    if (_cache.containsKey(cacheKey)) return _cache[cacheKey]!;

    // 3. Rate limit
    if (_requestCount >= _maxRequestsPerSession) {
      return 'Batas maksimal pertanyaan sesi ini telah tercapai '
          '($_maxRequestsPerSession pertanyaan). Silakan restart aplikasi.';
    }

    // 4. API key
    final apiKey = await getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      return 'API Key belum diatur. Silakan atur di halaman pengaturan.';
    }

    // 5. POST ke Gemini API
    try {
      final result = await _callGeminiApi(apiKey: apiKey, question: question);
      if (result.isSuccess) {
        _cache[cacheKey] = result.text;
        _requestCount++;
      }
      return result.text;
    } catch (_) {
      return _fallbackResponse;
    }
  }

  // ---------------------------------------------------------------------------
  // HTTP helper (dipecah agar mudah diuji secara terpisah)
  // ---------------------------------------------------------------------------

  Future<({String text, bool isSuccess})> _callGeminiApi({
    required String apiKey,
    required String question,
  }) async {
    final requestBody = jsonEncode(_buildRequestBody(question));
    int lastStatusCode = 0;

    final candidates = _resolvedModel != null
        ? [_resolvedModel!, ..._models.where((m) => m != _resolvedModel)]
        : _models;

    for (final model in candidates) {
      final response = await _postGenerateContent(
        model: model,
        apiKey: apiKey,
        body: requestBody,
      );

      if (response.statusCode == 200) {
        _resolvedModel = model;
        return (text: _parseResponse(response.body), isSuccess: true);
      }

      lastStatusCode = response.statusCode;
      if (response.statusCode != 404) {
        break;
      }
    }

    // Jika semua model statis mengembalikan 404, cari model aktif dari API key.
    if (lastStatusCode == 404) {
      final discovered = await _discoverAvailableModel(apiKey);
      if (discovered != null) {
        final response = await _postGenerateContent(
          model: discovered,
          apiKey: apiKey,
          body: requestBody,
        );
        if (response.statusCode == 200) {
          _resolvedModel = discovered;
          return (text: _parseResponse(response.body), isSuccess: true);
        }
        lastStatusCode = response.statusCode;
      }
    }

    return (
      text: '$_fallbackResponse (Error $lastStatusCode)',
      isSuccess: false,
    );
  }

  Future<http.Response> _postGenerateContent({
    required String model,
    required String apiKey,
    required String body,
  }) {
    final uri = Uri.parse('$_apiHost/$model:generateContent');
    return _client.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'x-goog-api-key': apiKey,
      },
      body: body,
    );
  }

  /// Mengambil daftar model yang didukung API key lalu memilih model flash/gemini aktif.
  Future<String?> _discoverAvailableModel(String apiKey) async {
    try {
      final response = await _client.get(
        Uri.parse(_apiHost),
        headers: {'x-goog-api-key': apiKey},
      );
      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final models = data['models'] as List<dynamic>? ?? const [];
      String? fallbackGemini;

      for (final item in models) {
        if (item is! Map<String, dynamic>) continue;
        final rawName = item['name'] as String? ?? '';
        final methods =
            (item['supportedGenerationMethods'] as List<dynamic>? ?? const [])
                .map((e) => e.toString())
                .toList();
        if (!methods.contains('generateContent')) continue;

        final shortName = rawName.replaceFirst('models/', '');
        if (!shortName.startsWith('gemini')) continue;
        if (shortName.contains('flash')) return shortName;
        fallbackGemini ??= shortName;
      }
      return fallbackGemini;
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> _buildRequestBody(String question) {
    return {
      'system_instruction': {
        'parts': [
          {'text': _systemPrompt},
        ],
      },
      'contents': [
        {
          'parts': [
            {'text': question},
          ],
        },
      ],
    };
  }

  String _parseResponse(String responseBody) {
    final data = jsonDecode(responseBody) as Map<String, dynamic>;
    final candidates = data['candidates'] as List<dynamic>;
    final parts =
        (candidates[0]['content']['parts'] as List<dynamic>);
    return parts[0]['text'] as String;
  }

  // ---------------------------------------------------------------------------
  // Utilities
  // ---------------------------------------------------------------------------

  /// Jumlah request yang sudah dikirim ke API dalam sesi ini (read-only).
  int get requestCount => _requestCount;

  /// Menghapus seluruh cache in-memory.
  void clearCache() => _cache.clear();
}

