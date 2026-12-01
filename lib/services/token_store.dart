import 'package:flutter_secure_storage/flutter_secure_storage.dart';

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
