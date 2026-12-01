import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Favoritos salvos no aparelho (equivalente ao localStorage do web),
/// separados por usuário para que contas diferentes não se misturem.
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
