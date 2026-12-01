import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/filme.dart';
import '../state/favoritos_state.dart';
import '../state/filmes_state.dart';
import '../theme.dart';
import '../widgets/app_header.dart';
import '../widgets/movie_card.dart';
import '../widgets/states.dart';

class DetalhesScreen extends StatefulWidget {
  const DetalhesScreen({super.key, required this.filmeId});
  final int filmeId;

  @override
  State<DetalhesScreen> createState() => _DetalhesScreenState();
}

class _DetalhesScreenState extends State<DetalhesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => context.read<FilmesState>().carregar());
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<FilmesState>();
    final favs = context.watch<FavoritosState>();
    final filme = state.porId(widget.filmeId);

    Widget corpo;
    if (state.carregando && state.filmes.isEmpty) {
      corpo = const LoadingView('Carregando detalhes do filme...');
    } else if (state.erro != null && state.filmes.isEmpty) {
      corpo = ErrorView(
        titulo: 'Não foi possível carregar o filme',
        mensagem: state.erro!,
        onTentar: () => state.carregar(forcar: true),
      );
    } else if (filme == null) {
      corpo = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Filme não encontrado',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            RedButton(
                label: 'Voltar ao catálogo',
                onPressed: () => Navigator.of(context).maybePop()),
          ],
        ),
      );
    } else {
      corpo = _Conteudo(
        filme: filme,
        favorito: favs.contem(filme.id),
        onToggle: () => favs.alternar(filme.id),
      );
    }

    return Scaffold(
      backgroundColor: MF.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const AppHeader(),
            Expanded(child: corpo),
          ],
        ),
      ),
    );
  }
}

class _Conteudo extends StatelessWidget {
  const _Conteudo({required this.filme, required this.favorito, required this.onToggle});
  final Filme filme;
  final bool favorito;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // imagem de fundo com os mesmos gradientes do web
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 470,
          child: Opacity(
            opacity: .75,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(filme.capa,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => const SizedBox.shrink()),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [Color(0xFF080808), Color(0xCC080808), Color(0x73080808)],
                      stops: [0, .55, 1],
                    ),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Color(0xFF080808), Color(0x00080808)],
                      stops: [0, .65],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 28, 16, 64),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => Navigator.of(context).maybePop(),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Text('← Voltar ao catálogo',
                      style: TextStyle(fontSize: 12, color: Color(0xFFBBBBBB))),
                ),
              ),
              const SizedBox(height: 36),
              Container(
                width: 125,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(7),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x99000000), blurRadius: 70, offset: Offset(0, 20)),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: AspectRatio(
                    aspectRatio: 2 / 3,
                    child: PosterImage(url: filme.poster),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const Text('DETALHES',
                  style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                      color: Color(0xFFE5E5E5))),
              const SizedBox(height: 12),
              Text(filme.titulo,
                  style: const TextStyle(
                      fontSize: 34,
                      height: 1.05,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  Text(filme.ano, style: _meta),
                  Text(filme.classificacao, style: _meta),
                  Text(filme.duracao, style: _meta),
                  Text('★ ${filme.nota}', style: _meta.copyWith(color: MF.gold)),
                ],
              ),
              const SizedBox(height: 20),
              Text(filme.descricao,
                  style: const TextStyle(fontSize: 13, height: 1.8, color: MF.textSoft)),
              const SizedBox(height: 20),
              Wrap(
                spacing: 28,
                runSpacing: 20,
                children: [
                  _Info('GÊNERO', filme.genero),
                  _Info('LANÇAMENTO', filme.ano),
                  _Info('CLASSIFICAÇÃO', filme.classificacao),
                ],
              ),
              const SizedBox(height: 24),
              RedButton(
                label: favorito ? 'Remover da minha lista' : 'Adicionar à minha lista',
                onPressed: onToggle,
                expandido: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  static const _meta = TextStyle(fontSize: 11, color: MF.textMeta);
}

class _Info extends StatelessWidget {
  const _Info(this.titulo, this.valor);
  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(titulo,
            style: const TextStyle(fontSize: 9, letterSpacing: 1.5, color: MF.mutedDark)),
        const SizedBox(height: 8),
        Text(valor, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
      ],
    );
  }
}
