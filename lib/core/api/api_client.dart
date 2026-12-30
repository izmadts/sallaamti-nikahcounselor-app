import 'dart:io';

import 'package:dio/dio.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../config/app_config.dart';
import '../storage/secure_store.dart';
import 'api_exception.dart';

// Thin Dio wrapper: every request automatically carries the stored bearer
// token (if any) and Accept: application/json, and every failure is
// normalized into an ApiException before it reaches a repository or
// screen — nothing above this layer should ever touch a raw DioException.
// Copied/adapted from the member app (SallaamtiFlutterApp) verbatim.
class ApiClient {
  late final Dio _dio;

  // The app's build number, sent as X-App-Build on every request so the
  // backend can give newer builds a newer response shape while older
  // installs keep the old one (e.g. the shared nikah wizard from build 22).
  static Future<String>? _buildNumber;
  static Future<String> _appBuild() => _buildNumber ??= PackageInfo.fromPlatform()
      .then((info) => info.buildNumber)
      .catchError((_) => '0');

  ApiClient() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      // Found live (16 Nov 2026): 15s was too tight for a multipart photo
      // upload (selfie/CNIC/payment screenshot) on a slow mobile
      // connection — it repeatedly misreported a slow-but-working upload
      // as "Couldn't connect". The member app (SallaamtiFlutterApp) hit
      // and fixed this exact same copied-from ApiClient bug earlier with
      // these same values — matched here rather than guessed, since 60s/
      // 30s is the already-proven real-world number for this app's own
      // traffic (photo upload headroom / shared-hosting processing time).
      sendTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Accept': 'application/json'},
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await SecureStore.readToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        final locale = await SecureStore.readLocale();
        if (locale != null) {
          options.headers['X-Locale'] = locale;
        }
        options.headers['X-App-Build'] = await _appBuild();
        // 30 Dec 2026: our own name, not Dart's default "Dart/3.x (dart:io)",
        // which the hosting firewall (Imunify360) can take for a bot.
        options.headers['User-Agent'] = 'SallaamtiNikahCounselor/${options.headers['X-App-Build']} (Android)';
        handler.next(options);
      },
    ));
  }

  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query}) =>
      _request(() => _dio.get(path, queryParameters: query));

  Future<Map<String, dynamic>> post(String path, {Map<String, dynamic>? data}) =>
      _request(() => _dio.post(path, data: data));

  Future<Map<String, dynamic>> patch(String path, {Map<String, dynamic>? data}) =>
      _request(() => _dio.patch(path, data: data));

  Future<Map<String, dynamic>> delete(String path, {Map<String, dynamic>? query}) =>
      _request(() => _dio.delete(path, queryParameters: query));

  // Laravel reads booleans from multipart bodies via $request->boolean(),
  // which only recognizes string forms ('1'/'true'/'on'/'yes') — a Dart
  // `bool` serialized as FormData would arrive as the literal text "true",
  // which boolean() also accepts, but converting explicitly here avoids
  // relying on that overlap for values like `0`/`false`.
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    Map<String, dynamic> fields = const {},
    Map<String, File> files = const {},
  }) async {
    final map = <String, dynamic>{};
    fields.forEach((key, value) {
      if (value == null) return;
      if (value is bool) {
        map[key] = value ? '1' : '0';
      } else if (value is List) {
        for (final item in value) {
          map.putIfAbsent('$key[]', () => <String>[]);
          (map['$key[]'] as List).add(item.toString());
        }
      } else {
        map[key] = value.toString();
      }
    });

    for (final entry in files.entries) {
      map[entry.key] = await MultipartFile.fromFile(entry.value.path, filename: entry.value.path.split(Platform.pathSeparator).last);
    }

    // Found live (16 Nov 2026): the base 15s connect/receive timeout — fine
    // for a plain JSON call — repeatedly misreported a slow-but-working
    // mobile connection as "Couldn't connect" while a multi-megabyte
    // selfie/CNIC/payment-screenshot photo was still genuinely uploading.
    // Every multipart call in the app goes through this one method, so a
    // generous timeout here (120s) fixes registration/document-upload
    // broadly, not just one screen, without loosening the 15s timeout that
    // correctly fails fast on a truly dead connection for ordinary
    // JSON requests.
    return _request(() => _dio.post(
          path,
          data: FormData.fromMap(map),
          options: Options(sendTimeout: const Duration(seconds: 120), receiveTimeout: const Duration(seconds: 120)),
        ));
  }

  Future<Map<String, dynamic>> _request(Future<Response> Function() call) async {
    try {
      final response = await call();
      if (response.data is Map) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      return {};
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw ApiException.network();
      }
      throw ApiException.fromResponseData(e.response?.data, e.response?.statusCode);
    }
  }
}
