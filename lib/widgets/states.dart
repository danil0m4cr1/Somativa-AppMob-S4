import 'package:flutter/material.dart';
import '../theme.dart';

class LoadingView extends StatelessWidget {
  const LoadingView(this.mensagem, {super.key});
  final String mensagem;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              strokeWidth: 4,
              color: MF.red,
              backgroundColor: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 16),
          Text(mensagem, style: const TextStyle(fontSize: 14, color: MF.muted)),
        ],
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.titulo, required this.mensagem, required this.onTentar});
  final String titulo;
  final String mensagem;
  final VoidCallback onTentar;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Text(mensagem,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: MF.muted)),
            const SizedBox(height: 24),
            RedButton(label: 'Tentar novamente', onPressed: onTentar),
          ],
        ),
      ),
    );
  }
}

/// Botão vermelho do catálogo (#e50914, raio 5, altura 44).
class RedButton extends StatelessWidget {
  const RedButton({super.key, required this.label, required this.onPressed, this.expandido = false});
  final String label;
  final VoidCallback? onPressed;
  final bool expandido;

  @override
  Widget build(BuildContext context) {
    final btn = FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: MF.red,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
      child: Text(label),
    );
    return expandido ? SizedBox(width: double.infinity, child: btn) : btn;
  }
}
