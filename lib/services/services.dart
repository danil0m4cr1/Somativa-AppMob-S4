import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/filme.dart';

class TokenStore {
  static const _kAccess = 'mf_access';
  static const _kRefresh = 'mf_refresh';
  static const _kEmail = 'mf_email';

  final _s = const FlutterSecureStorage();

  Future<String?> access() => _s.read(key: _kAccess);
  Future<String?> refresh() => _s.read(key: _kRefresh);
  Future<String?> email() => _s.read(key: _kEmail);

  Future<void> salvarAccess(String v) => _s.write(key: _kAccess, value: v);
  Future<void> salvarRefresh(String v) => _s.write(key: _kRefresh, value: v);
  Future<void> salvarEmail(String v) => _s.write(key: _kEmail, value: v);

  Future<void> limpar() async {
    await _s.delete(key: _kAccess);
    await _s.delete(key: _kRefresh);
    await _s.delete(key: _kEmail);
  }
}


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

class AuthService {
  AuthService(this._api, this._tokens);
  final ApiClient _api;
  final TokenStore _tokens;

  Future<void> cadastrar({required String email, required String password}) async {
    try {
      await _api.dio.post(
        '/usuarios/cadastrar/',
        data: {'email': email.trim().toLowerCase(), 'password': password},
        options: Options(extra: {'semAuth': true}),
      );
    } on DioException catch (e) {
      throw AuthException(_mensagemCadastro(e));
    }
  }

  Future<String> entrar({required String email, required String password}) async {
    final login = email.trim().toLowerCase();
    try {
      final r = await _api.dio.post(
        '/token/',
        data: {'username': login, 'password': password},
        options: Options(extra: {'semAuth': true}),
      );
      await _tokens.salvarAccess(r.data['access'] as String);
      await _tokens.salvarRefresh(r.data['refresh'] as String);
      await _tokens.salvarEmail(login);
      return login;
    } on DioException catch (e) {
      throw AuthException(_mensagemLogin(e));
    }
  }

  Future<void> sair() => _tokens.limpar();

  String _mensagemLogin(DioException e) {
    final status = e.response?.statusCode;
    if (status == null) {
      return 'Sem conexão com o servidor. Verifique sua internet e tente novamente.';
    }
    if (status == 400) return 'Informe seu e-mail e sua senha.';
    if (status == 401) {
      return 'E-mail ou senha incorretos. Verifique os dados ou cadastre-se.';
    }
    if (status == 429) return 'Muitas tentativas. Aguarde um instante e tente de novo.';
    if (status >= 500) {
      return 'O servidor está indisponível no momento. Tente novamente em instantes.';
    }
    return 'Não foi possível entrar. Tente novamente.';
  }

  String _mensagemCadastro(DioException e) {
    final dados = e.response?.data;
    if (dados is Map) {
      for (final campo in ['email', 'password', 'detail']) {
        final v = dados[campo];
        final msg = v is List && v.isNotEmpty ? v.first.toString() : (v is String ? v : null);
        if (msg != null) return _traduzir(msg);
      }
    }
    if (e.response == null) {
      return 'Sem conexão com o servidor. Verifique sua internet e tente novamente.';
    }
    if (e.response!.statusCode! >= 500) {
      return 'O servidor está indisponível no momento. Tente novamente em instantes.';
    }
    return 'Não foi possível realizar o cadastro.';
  }

  String _traduzir(String msg) {
    final m = msg.toLowerCase();
    if (m.contains('valid email')) return 'Informe um e-mail válido.';
    if (m.contains('may not be blank')) return 'Preencha todos os campos.';
    if (m.contains('required')) return 'Preencha todos os campos.';
    if (m.contains('already exists')) return 'Este e-mail já está cadastrado.';
    if (m.contains('too short')) return 'A senha é curta demais.';
    if (m.contains('too common')) return 'Essa senha é muito comum. Escolha outra.';
    if (m.contains('entirely numeric')) return 'A senha não pode ter apenas números.';
    return msg;
  }
}

class AuthException implements Exception {
  AuthException(this.mensagem);
  final String mensagem;
  @override
  String toString() => mensagem;
}

const _urlFilmes =
    'https://raw.githubusercontent.com/danielvieira95/DESM-2/master/filmes.json';

class FilmesService {
  final _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 20),
    responseType: ResponseType.plain,
  ));

  Future<List<Filme>> buscar() async {
    final r = await _dio.get<String>(_urlFilmes);
    final dados = jsonDecode(r.data ?? '[]') as List;
    return [
      for (var i = 0; i < dados.length; i++)
        Filme.fromJson(Map<String, dynamic>.from(dados[i] as Map), i),
    ];
  }
}
