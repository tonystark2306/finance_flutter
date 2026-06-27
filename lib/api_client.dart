// HTTP client — port of apps/web/src/lib/api.ts + auth-client.ts.
// Uses Dio with a persistent cookie jar so the better-auth session cookie
// survives app restarts (mirrors the browser's credentialed fetch).
import 'package:dio/dio.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:path_provider/path_provider.dart';

import 'config.dart';
import 'models.dart';

class ApiError implements Exception {
  final int status;
  final String message;
  final String? code;
  ApiError(this.status, this.message, [this.code]);
  @override
  String toString() => message;
}

class ApiClient {
  late final Dio _dio;
  late final PersistCookieJar cookieJar;

  ApiClient._();

  static Future<ApiClient> create() async {
    final c = ApiClient._();
    final dir = await getApplicationSupportDirectory();
    c.cookieJar = PersistCookieJar(
      storage: FileStorage('${dir.path}/.cookies/'),
    );
    c._dio = Dio(BaseOptions(
      baseUrl: kApiUrl,
      // Accept any status so we can shape errors like the web client.
      validateStatus: (_) => true,
      headers: {'Accept': 'application/json'},
    ));
    c._dio.interceptors.add(CookieManager(c.cookieJar));
    return c;
  }

  Future<void> clearCookies() => cookieJar.deleteAll();

  // --- core request, mirrors api.ts request<T>() error shaping ---
  Future<dynamic> _request(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
  }) async {
    final cleanQuery = <String, dynamic>{};
    query?.forEach((k, v) {
      if (v != null && v != '') cleanQuery[k] = v;
    });
    final res = await _dio.request(
      '/api$path',
      data: body,
      queryParameters: cleanQuery.isEmpty ? null : cleanQuery,
      options: Options(
        method: method,
        contentType: body != null ? Headers.jsonContentType : null,
      ),
    );
    final code = res.statusCode ?? 0;
    if (code < 200 || code >= 300) {
      String message = res.statusMessage ?? 'Request failed';
      String? errCode;
      final data = res.data;
      if (data is Map && data['error'] is Map) {
        message = (data['error']['message'] ?? message) as String;
        errCode = data['error']['code'] as String?;
      }
      throw ApiError(code, message, errCode);
    }
    return res.data;
  }

  Map<String, dynamic> _obj(dynamic d) => (d as Map).cast<String, dynamic>();

  // ===================== AUTH (better-auth) =====================
  // Returns the Me on success, throws ApiError on failure.
  Future<void> signInEmail(String email, String password) async {
    final res = await _dio.post('/api/auth/sign-in/email',
        data: {'email': email, 'password': password},
        options: Options(contentType: Headers.jsonContentType));
    final code = res.statusCode ?? 0;
    if (code < 200 || code >= 300) {
      throw ApiError(code, _authMessage(res.data, 'Invalid email or password'));
    }
  }

  Future<void> signUpEmail(String name, String email, String password) async {
    final res = await _dio.post('/api/auth/sign-up/email',
        data: {'name': name, 'email': email, 'password': password},
        options: Options(contentType: Headers.jsonContentType));
    final code = res.statusCode ?? 0;
    if (code < 200 || code >= 300) {
      throw ApiError(code, _authMessage(res.data, 'Could not create account'));
    }
  }

  Future<void> signOut() async {
    await _dio.post('/api/auth/sign-out',
        options: Options(contentType: Headers.jsonContentType));
  }

  /// GET /api/auth/get-session → user, or null if not signed in.
  Future<Me?> getSession() async {
    final res = await _dio.get('/api/auth/get-session');
    final code = res.statusCode ?? 0;
    if (code < 200 || code >= 300) return null;
    final data = res.data;
    if (data is Map && data['user'] is Map) {
      return Me.fromJson((data['user'] as Map).cast<String, dynamic>());
    }
    return null;
  }

  String _authMessage(dynamic data, String fallback) {
    if (data is Map) {
      if (data['message'] is String) return data['message'] as String;
      if (data['error'] is Map && data['error']['message'] is String) {
        return data['error']['message'] as String;
      }
    }
    return fallback;
  }

  // ===================== ME =====================
  Future<Me> meGet() async => Me.fromJson(_obj(await _request('GET', '/me')));

  Future<Me> meUpdate(Map<String, dynamic> body) async =>
      Me.fromJson(_obj(await _request('PATCH', '/me', body: body)));

  Future<void> meRemove() async => _request('DELETE', '/me');

  // ===================== CATEGORIES =====================
  Future<List<Category>> categoriesList([String? type]) async {
    final d = await _request('GET', '/categories', query: {'type': type});
    return (d as List).map((e) => Category.fromJson(_obj(e))).toList();
  }

  // ===================== TRANSACTIONS =====================
  Future<Paginated<TransactionWithCategory>> transactionsList(
      Map<String, dynamic> q) async {
    final d = await _request('GET', '/transactions', query: q);
    return Paginated.fromJson(
        _obj(d), (m) => TransactionWithCategory.fromJson(m));
  }

  Future<void> transactionCreate(Map<String, dynamic> body) async =>
      _request('POST', '/transactions', body: body);

  Future<void> transactionUpdate(String id, Map<String, dynamic> body) async =>
      _request('PATCH', '/transactions/$id', body: body);

  Future<void> transactionRemove(String id) async =>
      _request('DELETE', '/transactions/$id');

  // ===================== GOALS =====================
  Future<List<Goal>> goalsList() async {
    final d = await _request('GET', '/goals');
    return (d as List).map((e) => Goal.fromJson(_obj(e))).toList();
  }

  Future<void> goalCreate(Map<String, dynamic> body) async =>
      _request('POST', '/goals', body: body);

  Future<void> goalContribute(String id, int amount) async =>
      _request('POST', '/goals/$id/contribute', body: {'amount': amount});

  Future<void> goalRemove(String id) async => _request('DELETE', '/goals/$id');

  // ===================== BUDGETS =====================
  Future<List<BudgetWithUsage>> budgetsList() async {
    final d = await _request('GET', '/budgets');
    return (d as List).map((e) => BudgetWithUsage.fromJson(_obj(e))).toList();
  }

  Future<void> budgetCreate(Map<String, dynamic> body) async =>
      _request('POST', '/budgets', body: body);

  Future<void> budgetRemove(String id) async =>
      _request('DELETE', '/budgets/$id');

  // ===================== STATS =====================
  Future<Summary> statsSummary(String period, [int? date]) async => Summary.fromJson(
      _obj(await _request('GET', '/stats/summary',
          query: {'period': period, 'date': date})));

  Future<ByCategoryResult> statsByCategory(String type,
          [int? from, int? to]) async =>
      ByCategoryResult.fromJson(_obj(await _request('GET', '/stats/by-category',
          query: {'type': type, 'from': from, 'to': to})));

  Future<TrendResult> statsTrend(String interval, int count) async =>
      TrendResult.fromJson(_obj(await _request('GET', '/stats/trend',
          query: {'interval': interval, 'count': count})));
}
