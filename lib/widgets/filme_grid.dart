import 'package:flutter/material.dart';
import '../models/filme.dart';
import 'movie_card.dart';

/// Grade de 2 colunas (como `grid-cols-2` do web em telas pequenas).
class FilmeGrid extends StatelessWidget {
  const FilmeGrid({
    super.key,
    required this.filmes,
    required this.favoritos,
    required this.onAbrir,
    required this.onToggle,
  });

  final List<Filme> filmes;
  final Set<int> favoritos;
  final void Function(Filme) onAbrir;
  final void Function(Filme) onToggle;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    const lateral = 16.0, gapX = 13.0;
    final cardW = (w - lateral * 2 - gapX) / 2;
    final extent = cardW * 1.5 + 82; // pôster 2:3 + área de texto

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: lateral),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: gapX,
          mainAxisSpacing: 16,
          mainAxisExtent: extent,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, i) {
            final f = filmes[i];
            return MovieCard(
              filme: f,
              favorito: favoritos.contains(f.id),
              onTap: () => onAbrir(f),
              onToggleFavorito: () => onToggle(f),
            );
          },
          childCount: filmes.length,
        ),
      ),
    );
  }
}
