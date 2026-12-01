import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../state/auth_state.dart';
import '../theme.dart';
import '../widgets/auth_widgets.dart';
import 'cadastro_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _senha = TextEditingController();
  String _erroEmail = '';
  String _erroSenha = '';
  String _erroGeral = '';
  bool _carregando = false;

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  bool _validarEmail() {
    final v = _email.text.trim();
    String erro = '';
    if (v.isEmpty) {
      erro = 'O e-mail é obrigatório.';
    } else if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v)) {
      erro = 'Informe um e-mail válido.';
    }
    setState(() => _erroEmail = erro);
    return erro.isEmpty;
  }

  bool _validarSenha() {
    final erro = _senha.text.isEmpty ? 'A senha é obrigatória.' : '';
    setState(() => _erroSenha = erro);
    return erro.isEmpty;
  }

  Future<void> _entrar() async {
    FocusScope.of(context).unfocus();
    setState(() => _erroGeral = '');
    final okEmail = _validarEmail();
    final okSenha = _validarSenha();
    if (!okEmail || !okSenha) return;

    setState(() => _carregando = true);
    try {
      await context.read<AuthState>().entrar(_email.text, _senha.text);
      // o AuthGate troca para o catálogo automaticamente
    } on AuthException catch (e) {
      if (mounted) setState(() => _erroGeral = e.mensagem);
    } catch (_) {
      if (mounted) setState(() => _erroGeral = 'E-mail ou senha inválidos.');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MF.authBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Image.asset('assets/logo_claro.png', width: 256),
                    ),
                    const SizedBox(height: 40),
                    const Text('Login',
                        style: TextStyle(
                            fontSize: 30, fontWeight: FontWeight.w700, color: Colors.white)),
                    const SizedBox(height: 40),
                    AuthField(
                      label: 'E-mail',
                      hint: 'seuemail@exemplo.com',
                      controller: _email,
                      teclado: TextInputType.emailAddress,
                      autofill: const [AutofillHints.email],
                      erro: _erroEmail,
                      onBlur: _validarEmail,
                    ),
                    const SizedBox(height: 24),
                    AuthField(
                      label: 'Senha',
                      hint: 'Digite sua senha',
                      controller: _senha,
                      senha: true,
                      autofill: const [AutofillHints.password],
                      erro: _erroSenha,
                      onBlur: _validarSenha,
                      acao: TextInputAction.done,
                      onSubmit: _entrar,
                    ),
                    if (_erroGeral.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      AuthErrorBox(_erroGeral),
                    ],
                    const SizedBox(height: 24),
                    AuthButton(
                      label: _carregando ? 'Entrando...' : 'Entrar',
                      carregando: _carregando,
                      onPressed: _entrar,
                    ),
                    const SizedBox(height: 32),
                    Center(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text('Ainda não possui uma conta? ',
                              style: TextStyle(fontSize: 14, color: MF.authMuted)),
                          GestureDetector(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const CadastroScreen()),
                            ),
                            child: const Text('Cadastre-se',
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: MF.authLink)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
