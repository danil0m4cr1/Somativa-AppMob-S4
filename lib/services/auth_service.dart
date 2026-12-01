import 'package:dio/dio.dart';
import 'api_client.dart';
import 'token_store.dart';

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
