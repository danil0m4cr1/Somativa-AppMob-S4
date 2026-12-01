import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/auth_state.dart';
import '../widgets/app_header.dart';
import '../theme.dart';
import 'favoritos_screen.dart';
import 'home_screen.dart';

/// Estrutura logada: header fixo (logo + Sair) e navegação inferior
/// com "Catálogo" e "Meus favoritos" (menu do site web).
class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});
  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _aba = 0;

  Future<void> _sair() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: MF.menu,
        title: const Text('Sair da conta?'),
        content: const Text('Você precisará fazer login novamente.',
            style: TextStyle(color: MF.muted)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar', style: TextStyle(color: MF.muted))),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Sair', style: TextStyle(color: MF.red))),
        ],
      ),
    );
    if (confirmar == true && mounted) {
      await context.read<AuthState>().sair();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MF.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(onSair: _sair),
            Expanded(
              child: IndexedStack(
                index: _aba,
                children: [
                  const HomeScreen(),
                  FavoritosScreen(onExplorar: () => setState(() => _aba = 0)),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFF292929))),
        ),
        child: NavigationBar(
          selectedIndex: _aba,
          onDestinationSelected: (i) => setState(() => _aba = i),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.movie_outlined),
                selectedIcon: Icon(Icons.movie),
                label: 'Catálogo'),
            NavigationDestination(
                icon: Icon(Icons.favorite_border),
                selectedIcon: Icon(Icons.favorite),
                label: 'Meus favoritos'),
          ],
        ),
      ),
    );
  }
}
