import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../state/auth_state.dart';
import '../theme.dart';
import '../widgets/auth_widgets.dart';

class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key});
  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _confirma = TextEditingController();

  String _erroNome = '', _erroEmail = '', _erroSenha = '', _erroConfirma = '';
  String _erroGeral = '';
  bool _carregando = false;

  @override
  void dispose() {
    for (final c in [_nome, _email, _senha, _confirma]) {
      c.dispose();
    }
    super.dispose();
  }

  bool _validarNome() {
    final v = _nome.text.trim();
    String erro = '';
    if (v.isEmpty) {
      erro = 'O nome é obrigatório.';
    } else if (v.length < 3) {
      erro = 'O nome deve possuir pelo menos 3 caracteres.';
    }
    setState(() => _erroNome = erro);
    return erro.isEmpty;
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
    String erro = '';
    if (_senha.text.isEmpty) {
      erro = 'A senha é obrigatória.';
    } else if (_senha.text.length < 6) {
      erro = 'A senha deve possuir pelo menos 6 caracteres.';
    }
    setState(() => _erroSenha = erro);
    return erro.isEmpty;
  }

  bool _validarConfirma() {
    String erro = '';
    if (_confirma.text.isEmpty) {
      erro = 'Confirme sua senha.';
    } else if (_confirma.text != _senha.text) {
      erro = 'As senhas não coincidem.';
    }
    setState(() => _erroConfirma = erro);
    return erro.isEmpty;
  }

  Future<void> _cadastrar() async {
    FocusScope.of(context).unfocus();
    setState(() => _erroGeral = '');
    final ok = [_validarNome(), _validarEmail(), _validarSenha(), _validarConfirma()];
    if (ok.contains(false)) return;

    setState(() => _carregando = true);
    try {
      await context.read<AuthState>().cadastrar(_email.text, _senha.text);
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Conta criada! Faça login para entrar.')));
    } on AuthException catch (e) {
      if (mounted) setState(() => _erroGeral = e.mensagem);
    } catch (_) {
      if (mounted) setState(() => _erroGeral = 'Não foi possível realizar o cadastro.');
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
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: Image.asset('assets/logo_claro.png', width: 256)),
                  const SizedBox(height: 24),
                  const Text('Criar conta',
                      style: TextStyle(
                          fontSize: 30, fontWeight: FontWeight.w700, color: Colors.white)),
                  const SizedBox(height: 28),
                  AuthField(
                    label: 'Nome',
                    hint: 'Digite seu nome',
                    controller: _nome,
                    teclado: TextInputType.name,
                    erro: _erroNome,
                    onBlur: _validarNome,
                  ),
                  const SizedBox(height: 20),
                  AuthField(
                    label: 'E-mail',
                    hint: 'seuemail@exemplo.com',
                    controller: _email,
                    teclado: TextInputType.emailAddress,
                    erro: _erroEmail,
                    onBlur: _validarEmail,
                  ),
                  const SizedBox(height: 20),
                  AuthField(
                    label: 'Senha',
                    hint: 'Digite sua senha',
                    controller: _senha,
                    senha: true,
                    erro: _erroSenha,
                    ajuda: 'A senha deve conter pelo menos 6 caracteres.',
                    onBlur: _validarSenha,
                  ),
                  const SizedBox(height: 20),
                  AuthField(
                    label: 'Confirmar senha',
                    hint: 'Confirme sua senha',
                    controller: _confirma,
                    senha: true,
                    erro: _erroConfirma,
                    onBlur: _validarConfirma,
                    acao: TextInputAction.done,
                    onSubmit: _cadastrar,
                  ),
                  if (_erroGeral.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    AuthErrorBox(_erroGeral),
                  ],
                  const SizedBox(height: 20),
                  AuthButton(
                    label: _carregando ? 'Cadastrando...' : 'Criar conta',
                    carregando: _carregando,
                    onPressed: _cadastrar,
                  ),
                  const SizedBox(height: 32),
                  Center(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text('Já possui uma conta? ',
                            style: TextStyle(fontSize: 14, color: MF.authMuted)),
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: const Text('Faça login',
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
    );
  }
}
