import 'package:flutter/material.dart';
import '../theme.dart';

/// Campo de formulário das telas de login/cadastro (gray-900, borda gray-700,
/// foco vermelho, erro em red-400).
class AuthField extends StatefulWidget {
  const AuthField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.erro,
    this.senha = false,
    this.teclado,
    this.onBlur,
    this.ajuda,
    this.autofill,
    this.acao = TextInputAction.next,
    this.onSubmit,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final String? erro;
  final bool senha;
  final TextInputType? teclado;
  final VoidCallback? onBlur;
  final String? ajuda;
  final Iterable<String>? autofill;
  final TextInputAction acao;
  final VoidCallback? onSubmit;

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  final _focus = FocusNode();
  bool _mostrar = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) widget.onBlur?.call();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  OutlineInputBorder _borda(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: c, width: w),
      );

  @override
  Widget build(BuildContext context) {
    final temErro = widget.erro != null && widget.erro!.isNotEmpty;
    final corBorda = temErro
        ? const Color(0xFFEF4444)
        : (_focus.hasFocus ? const Color(0xFFEF4444) : MF.authBorder);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label,
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w500, color: MF.authLabel)),
        const SizedBox(height: 8),
        TextField(
          controller: widget.controller,
          focusNode: _focus,
          obscureText: widget.senha && !_mostrar,
          keyboardType: widget.teclado,
          textInputAction: widget.acao,
          autofillHints: widget.autofill,
          autocorrect: false,
          enableSuggestions: !widget.senha,
          onSubmitted: (_) => widget.onSubmit?.call(),
          cursorColor: MF.red,
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: const TextStyle(color: MF.authHint),
            filled: true,
            fillColor: MF.authField,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            enabledBorder: _borda(corBorda),
            focusedBorder: _borda(corBorda, 1.5),
            suffixIcon: widget.senha
                ? IconButton(
                    onPressed: () => setState(() => _mostrar = !_mostrar),
                    icon: Image.asset(
                      _mostrar ? 'assets/ocultar.png' : 'assets/visivel.png',
                      width: 20,
                      height: 20,
                    ),
                  )
                : null,
          ),
        ),
        if (temErro)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(widget.erro!,
                style: const TextStyle(fontSize: 14, color: MF.authError)),
          )
        else if (widget.ajuda != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(widget.ajuda!,
                style: const TextStyle(fontSize: 12, color: MF.authHint)),
          ),
      ],
    );
  }
}

class AuthButton extends StatelessWidget {
  const AuthButton({super.key, required this.label, required this.carregando, required this.onPressed});
  final String label;
  final bool carregando;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: carregando ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: MF.authBtn,
          disabledBackgroundColor: MF.authBtn.withAlpha(150),
          foregroundColor: Colors.white,
          disabledForegroundColor: Colors.white70,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        child: Text(label),
      ),
    );
  }
}

class AuthErrorBox extends StatelessWidget {
  const AuthErrorBox(this.mensagem, {super.key});
  final String mensagem;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0x1AEF4444),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0x4DEF4444)),
      ),
      child: Text(mensagem, style: const TextStyle(fontSize: 14, color: MF.authError)),
    );
  }
}
