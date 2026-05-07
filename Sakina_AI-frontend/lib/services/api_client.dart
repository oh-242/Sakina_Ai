import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:path_provider/path_provider.dart';

class ApiClient {
  static const String _defaultBaseUrl = 'http://192.168.100.102:8080';

  late Dio dio;
  late PersistCookieJar cookieJar;
  String? _csrfToken;
  String _baseUrl;

  bool _initialized = false;

  ApiClient({String? baseUrl}) : _baseUrl = baseUrl ?? _defaultBaseUrl;

  String get baseUrl => _baseUrl;

  Future<void> init() async {
    if (_initialized) return;

    final dir = await getApplicationDocumentsDirectory();

    try {
      final configFile = File('${dir.path}/server_url.txt');
      if (await configFile.exists()) {
        final stored = await configFile.readAsString();
        final trimmed = stored.trim();
        if (trimmed.isNotEmpty) {
          _baseUrl = trimmed;
        }
      }
    } catch (_) {}

    cookieJar = PersistCookieJar(
      storage: FileStorage(dir.path),
      ignoreExpires: true,
    );

    final persistedCookies = await cookieJar.loadForRequest(Uri.parse(_baseUrl));
    for (final cookie in persistedCookies) {
      if (cookie.name == 'XSRF-TOKEN') {
        _csrfToken = cookie.value;
        break;
      }
    }

    _setupDio();

    _initialized = true;
  }

  void _setupDio() {
    dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 90),
      headers: {'Content-Type': 'application/json'},
    ));

    dio.interceptors.add(CookieManager(cookieJar));

    dio.interceptors.add(InterceptorsWrapper(
      onResponse: (response, handler) {
        _extractCsrfToken(response);
        handler.next(response);
      },
      onError: (error, handler) {
        if (error.response != null) {
          _extractCsrfToken(error.response!);
        }
        handler.next(error);
      },
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        _attachCsrfHeader(options);
        handler.next(options);
      },
    ));
  }

  void _extractCsrfToken(Response response) {
    final cookies = response.headers.map['set-cookie'];
    if (cookies == null) return;

    for (final cookie in cookies) {
      if (cookie.startsWith('XSRF-TOKEN=')) {
        _csrfToken = cookie.split(';').first.split('=').last;
        break;
      }
    }
  }

  void _attachCsrfHeader(RequestOptions options) {
    final method = options.method.toUpperCase();
    if (method == 'GET' || method == 'HEAD' || method == 'OPTIONS') return;
    if (_csrfToken != null) {
      options.headers['X-XSRF-TOKEN'] = _csrfToken;
    }
  }

  Future<void> setBaseUrl(String url) async {
    final normalized = _normalizeUrl(url);
    if (normalized == _baseUrl) return;

    await clearSession();
    _baseUrl = normalized;
    dio.options.baseUrl = normalized;

    try {
      final dir = await getApplicationDocumentsDirectory();
      final configFile = File('${dir.path}/server_url.txt');
      await configFile.writeAsString(normalized);
    } catch (_) {}
  }

  String _normalizeUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return _defaultBaseUrl;
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      return 'http://$trimmed';
    }
    return trimmed;
  }

  Future<bool> hasValidSession() async {
    try {
      await dio.get('/api/auth/me');
      return true;
    } on DioException {
      return false;
    }
  }

  Future<void> clearSession() async {
    _csrfToken = null;
    await cookieJar.deleteAll();
  }
}
