import 'package:flutter/material.dart';
import '../models/filme.dart';
import '../theme.dart';

/// Card do catálogo: pôster 2:3, nota dourada, título, ano • gênero e coração.
class MovieCard extends StatelessWidget {
  const MovieCard({
    super.key,
    required this.filme,
    required this.favorito,
    required this.onTap,
    required this.onToggleFavorito,
  });

  final Filme filme;
  final bool favorito;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorito;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 2 / 3,
          child: GestureDetector(
            onTap: onTap,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(color: MF.card),
                  PosterImage(url: filme.poster),
                  Positioned(
                    left: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xCC000000),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text('★ ${filme.nota}',
                          style: const TextStyle(color: MF.gold, fontSize: 10)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(filme.titulo,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700, height: 1.3)),
                    const SizedBox(height: 6),
                    Text.rich(
                      TextSpan(children: [
                        TextSpan(text: filme.ano),
                        const TextSpan(
                            text: '  •  ', style: TextStyle(color: MF.mutedDarker)),
                        TextSpan(text: filme.genero),
                      ]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 10, color: MF.mutedDark),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FavoriteButton(ativo: favorito, onTap: onToggleFavorito),
            ],
          ),
        ),
      ],
    );
  }
}

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.ativo, required this.onTap});
  final bool ativo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: ativo ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: MF.favBtn,
            shape: BoxShape.circle,
            border: Border.all(color: ativo ? MF.redFavBorder : MF.borderFav),
          ),
          child: Text(ativo ? '♥' : '♡',
              style: TextStyle(
                  fontSize: 17,
                  height: 1.1,
                  color: ativo ? MF.redFav : const Color(0xFFAAAAAA))),
        ),
      ),
    );
  }
}

/// Imagem de rede com placeholder escuro e fallback em caso de erro.
class PosterImage extends StatelessWidget {
  const PosterImage({super.key, required this.url, this.fit = BoxFit.cover});
  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: fit,
      loadingBuilder: (c, child, p) =>
          p == null ? child : Container(color: MF.card),
      errorBuilder: (c, e, s) => Container(
        color: MF.card,
        alignment: Alignment.center,
        child: const Icon(Icons.movie_outlined, color: MF.mutedDarker, size: 32),
      ),
    );
  }
}
