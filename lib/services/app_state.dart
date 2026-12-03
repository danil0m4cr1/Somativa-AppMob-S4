import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/filme.dart';
import 'services.dart';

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

class FilmesState extends ChangeNotifier {
  FilmesState(this._service);
  final FilmesService _service;

  List<Filme> filmes = [];
  bool carregando = false;
  String? erro;

  Filme? get destaque => filmes.isEmpty ? null : filmes.first;

  Filme? porId(int id) {
    for (final f in filmes) {
      if (f.id == id) return f;
    }
    return null;
  }

  Future<void> carregar({bool forcar = false}) async {
    if (carregando) return;
    if (filmes.isNotEmpty && !forcar) return;
    carregando = true;
    erro = null;
    notifyListeners();
    try {
      filmes = await _service.buscar();
    } catch (_) {
      erro = 'Verifique sua conexão e tente novamente.';
    } finally {
      carregando = false;
      notifyListeners();
    }
  }
}

class FavoritosState extends ChangeNotifier {
  Set<int> _ids = {};
  String _chave = 'mangeflix_favoritos';

  Set<int> get ids => _ids;
  bool contem(int id) => _ids.contains(id);

  Future<void> carregar(String? email) async {
    _chave = 'mangeflix_favoritos_${email ?? 'anon'}';
    final prefs = await SharedPreferences.getInstance();
    _ids = (prefs.getStringList(_chave) ?? []).map(int.parse).toSet();
    notifyListeners();
  }

  Future<void> alternar(int id) async {
    _ids = _ids.contains(id) ? ({..._ids}..remove(id)) : {..._ids, id};
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_chave, _ids.map((e) => '$e').toList());
  }

  void limpar() {
    _ids = {};
    notifyListeners();
  }
}
