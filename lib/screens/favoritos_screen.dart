import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/filme.dart';
import '../state/favoritos_state.dart';
import '../state/filmes_state.dart';
import '../theme.dart';
import '../widgets/filme_grid.dart';
import '../widgets/states.dart';
import 'detalhes_screen.dart';

class FavoritosScreen extends StatefulWidget {
  const FavoritosScreen({super.key, required this.onExplorar});
  final VoidCallback onExplorar;

  @override
  State<FavoritosScreen> createState() => _FavoritosScreenState();
}

class _FavoritosScreenState extends State<FavoritosScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => context.read<FilmesState>().carregar());
  }

  void _abrir(Filme f) => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => DetalhesScreen(filmeId: f.id)));

  @override
  Widget build(BuildContext context) {
    final filmesState = context.watch<FilmesState>();
    final favs = context.watch<FavoritosState>();
    final lista = filmesState.filmes.where((f) => favs.contem(f.id)).toList();

    Widget corpo;
    if (filmesState.carregando && filmesState.filmes.isEmpty) {
      corpo = const LoadingView('Carregando seus favoritos...');
    } else if (filmesState.erro != null && filmesState.filmes.isEmpty) {
      corpo = ErrorView(
        titulo: 'Não foi possível carregar seus favoritos',
        mensagem: filmesState.erro!,
        onTentar: () => filmesState.carregar(forcar: true),
      );
    } else if (lista.isEmpty) {
      corpo = Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Sua lista está vazia',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              const Text(
                'Explore nosso catálogo e adicione seus filmes favoritos à sua lista.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, height: 1.5, color: MF.muted),
              ),
              const SizedBox(height: 24),
              RedButton(label: 'Explorar catálogo', onPressed: widget.onExplorar),
            ],
          ),
        ),
      );
    } else {
      corpo = CustomScrollView(
        slivers: [
          FilmeGrid(
            filmes: lista,
            favoritos: favs.ids,
            onAbrir: _abrir,
            onToggle: (f) => favs.alternar(f.id),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 64)),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 40, 16, 28),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Minha lista',
                  style: TextStyle(
                      fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -1.4)),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('${lista.length} títulos',
                    style: const TextStyle(fontSize: 12, color: MF.mutedDark)),
              ),
            ],
          ),
        ),
        Expanded(child: corpo),
      ],
    );
  }
}
