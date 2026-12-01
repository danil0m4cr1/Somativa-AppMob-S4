import 'package:flutter/material.dart';
import '../theme.dart';

/// Header do web: 68px, fundo #080808, borda inferior sutil, logo à esquerda.
class AppHeader extends StatelessWidget {
  const AppHeader({super.key, this.onSair});
  final VoidCallback? onSair;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: Color(0xF2080808),
        border: Border(bottom: BorderSide(color: MF.headerBorder)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Image.asset(
            'assets/logo_claro.png',
            width: 125,
            height: 42,
            fit: BoxFit.contain,
            alignment: Alignment.centerLeft,
          ),
          if (onSair != null)
            TextButton(
              onPressed: onSair,
              style: TextButton.styleFrom(foregroundColor: const Color(0xFFAAAAAA)),
              child: const Text('Sair', style: TextStyle(fontSize: 14)),
            ),
        ],
      ),
    );
  }
}
