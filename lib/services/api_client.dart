import 'package:dio/dio.dart';
import 'token_store.dart';

const String apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'https://somativa-appweb-s4-production.up.railway.app',
);

class ApiClient {
  ApiClient(this._tokens)
      : dio = Dio(BaseOptions(
          baseUrl: '$apiUrl/api',
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 20),
          headers: {'Content-Type': 'application/json'},
        )) {
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _tokens.access();
        if (token != null && options.extra['semAuth'] != true) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (e, handler) async {
        final req = e.requestOptions;
        final podeRenovar = e.response?.statusCode == 401 &&
            req.extra['semAuth'] != true &&
            req.extra['retry'] != true;
        if (podeRenovar && await _renovar()) {
          req.extra['retry'] = true;
          req.headers['Authorization'] = 'Bearer ${await _tokens.access()}';
          try {
            return handler.resolve(await dio.fetch(req));
          } on DioException catch (err) {
            return handler.next(err);
          }
        }
        handler.next(e);
      },
    ));
  }

  final TokenStore _tokens;
  final Dio dio;

  void Function()? onSessaoExpirada;

  Future<bool> _renovar() async {
    final refresh = await _tokens.refresh();
    if (refresh == null) return false;
    try {
      final r = await dio.post(
        '/token/refresh/',
        data: {'refresh': refresh},
        options: Options(extra: {'semAuth': true}),
      );
      await _tokens.salvarAccess(r.data['access'] as String);
      if (r.data['refresh'] != null) {
        await _tokens.salvarRefresh(r.data['refresh'] as String);
      }
      return true;
    } catch (_) {
      await _tokens.limpar();
      onSessaoExpirada?.call();
      return false;
    }
  }

  Future<bool> restaurarSessao() async {
    if (await _tokens.refresh() == null) return false;
    return _renovar();
  }
}
