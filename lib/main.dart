import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'screens/login_screen.dart';
import 'screens/shell_screen.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/filmes_service.dart';
import 'services/token_store.dart';
import 'state/auth_state.dart';
import 'state/favoritos_state.dart';
import 'state/filmes_state.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Color(0xFF101010),
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const MangeFlixApp());
}

class MangeFlixApp extends StatefulWidget {
  const MangeFlixApp({super.key});
  @override
  State<MangeFlixApp> createState() => _MangeFlixAppState();
}

class _MangeFlixAppState extends State<MangeFlixApp> {
  late final AuthState _auth;
  late final FilmesState _filmes;
  final _favoritos = FavoritosState();

  @override
  void initState() {
    super.initState();
    final tokens = TokenStore();
    final api = ApiClient(tokens);
    _auth = AuthState(tokens, api, AuthService(api, tokens));
    _filmes = FilmesState(FilmesService());

    String? ultimoEmail;
    _auth.addListener(() {
      if (_auth.status == AuthStatus.autenticado) {
        if (ultimoEmail != _auth.email) {
          ultimoEmail = _auth.email;
          _favoritos.carregar(_auth.email);
        }
      } else if (_auth.status == AuthStatus.visitante) {
        ultimoEmail = null;
        _favoritos.limpar();
      }
    });
    _auth.restaurar();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _auth),
        ChangeNotifierProvider.value(value: _filmes),
        ChangeNotifierProvider.value(value: _favoritos),
      ],
      child: MaterialApp(
        title: 'MangeFlix',
        debugShowCheckedModeBanner: false,
        theme: MF.theme(),
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final status = context.watch<AuthState>().status;
    switch (status) {
      case AuthStatus.carregando:
        return Scaffold(
          backgroundColor: MF.bg,
          body: Center(child: Image.asset('assets/logo_claro.png', width: 240)),
        );
      case AuthStatus.autenticado:
        return const ShellScreen();
      case AuthStatus.visitante:
        return const LoginScreen();
    }
  }
}
