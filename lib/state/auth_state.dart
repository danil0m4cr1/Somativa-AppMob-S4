import 'package:flutter/foundation.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/token_store.dart';

enum AuthStatus { carregando, autenticado, visitante }

class AuthState extends ChangeNotifier {
  AuthState(this._tokens, this._api, this._service) {
    _api.onSessaoExpirada = () {
      _email = null;
      _status = AuthStatus.visitante;
      notifyListeners();
    };
  }

  final TokenStore _tokens;
  final ApiClient _api;
  final AuthService _service;

  AuthStatus _status = AuthStatus.carregando;
  String? _email;

  AuthStatus get status => _status;
  String? get email => _email;

  Future<void> restaurar() async {
    final ok = await _api.restaurarSessao();
    if (ok) {
      _email = await _tokens.email();
      _status = AuthStatus.autenticado;
    } else {
      _status = AuthStatus.visitante;
    }
    notifyListeners();
  }

  Future<void> entrar(String email, String senha) async {
    _email = await _service.entrar(email: email, password: senha);
    _status = AuthStatus.autenticado;
    notifyListeners();
  }

  Future<void> cadastrar(String email, String senha) =>
      _service.cadastrar(email: email, password: senha);

  Future<void> sair() async {
    await _service.sair();
    _email = null;
    _status = AuthStatus.visitante;
    notifyListeners();
  }
}
