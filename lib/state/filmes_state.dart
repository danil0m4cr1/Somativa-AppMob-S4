import 'package:flutter/foundation.dart';
import '../models/filme.dart';
import '../services/filmes_service.dart';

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
