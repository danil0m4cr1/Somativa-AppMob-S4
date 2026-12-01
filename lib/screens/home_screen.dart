import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/filme.dart';
import '../state/favoritos_state.dart';
import '../state/filmes_state.dart';
import '../theme.dart';
import '../widgets/filme_grid.dart';
import '../widgets/states.dart';
import 'detalhes_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _busca = TextEditingController();
  String _genero = 'Todos';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => context.read<FilmesState>().carregar());
  }

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  void _abrir(Filme f) => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => DetalhesScreen(filmeId: f.id)));

  @override
  Widget build(BuildContext context) {
    final filmesState = context.watch<FilmesState>();
    final favs = context.watch<FavoritosState>();

    if (filmesState.carregando && filmesState.filmes.isEmpty) {
      return const LoadingView('Carregando catálogo...');
    }
    if (filmesState.erro != null && filmesState.filmes.isEmpty) {
      return ErrorView(
        titulo: 'Não foi possível carregar o catálogo',
        mensagem: filmesState.erro!,
        onTentar: () => filmesState.carregar(forcar: true),
      );
    }
    if (filmesState.filmes.isEmpty) {
      return const Center(
        child: Text('Nenhum filme disponível no momento.',
            style: TextStyle(fontSize: 14, color: MF.muted)),
      );
    }

    final termo = _busca.text.toLowerCase();
    final generos = [
      'Todos',
      ...{
        for (final f in filmesState.filmes)
          if (f.genero != 'Não informado') f.genero
      }
    ];
    final filtrados = filmesState.filmes
        .where((f) =>
            (_genero == 'Todos' || f.genero == _genero) &&
            f.titulo.toLowerCase().contains(termo))
        .toList();

    return RefreshIndicator(
      color: MF.red,
      backgroundColor: MF.card,
      onRefresh: () => filmesState.carregar(forcar: true),
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          if (filmesState.destaque != null)
            SliverToBoxAdapter(
              child: _Destaque(
                filme: filmesState.destaque!,
                favorito: favs.contem(filmesState.destaque!.id),
                onExplorar: () => _abrir(filmesState.destaque!),
                onLista: () => favs.alternar(filmesState.destaque!.id),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 40, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text('Explore o catálogo',
                            style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -1.2)),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('${filtrados.length} títulos',
                            style: const TextStyle(fontSize: 11, color: MF.mutedDark)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _CampoBusca(controller: _busca, onChanged: (_) => setState(() {})),
                  if (generos.length > 1) ...[
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final g in generos)
                          _ChipGenero(
                            label: g,
                            ativo: g == _genero,
                            onTap: () => setState(() => _genero = g),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
          if (filtrados.isNotEmpty)
            FilmeGrid(
              filmes: filtrados,
              favoritos: favs.ids,
              onAbrir: _abrir,
              onToggle: (f) => favs.alternar(f.id),
            )
          else
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 64, horizontal: 16),
                child: Column(
                  children: [
                    Text('Nenhum título encontrado',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    SizedBox(height: 8),
                    Text('Tente alterar sua pesquisa ou selecionar outro gênero.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: MF.muted)),
                  ],
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 56)),
          const SliverToBoxAdapter(child: _Rodape()),
        ],
      ),
    );
  }
}

class _Destaque extends StatelessWidget {
  const _Destaque({
    required this.filme,
    required this.favorito,
    required this.onExplorar,
    required this.onLista,
  });
  final Filme filme;
  final bool favorito;
  final VoidCallback onExplorar;
  final VoidCallback onLista;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 560,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(filme.capa,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (c, e, s) => Container(color: MF.card)),
          // linear-gradient(90deg, #080808 0%, rgba(8,8,8,.88) 36%, rgba(8,8,8,.18) 100%)
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xFF080808), Color(0xE0080808), Color(0x2E080808)],
                stops: [0, .36, 1],
              ),
            ),
          ),
          // linear-gradient(0deg, #080808 0%, transparent 45%)
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Color(0xFF080808), Color(0x00080808)],
                stops: [0, .45],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 56),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('DESTAQUE DA SEMANA',
                    style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.8,
                        color: Color(0xFFE5E5E5))),
                const SizedBox(height: 20),
                Text(filme.titulo,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 40,
                        height: 1.02,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -2)),
                const SizedBox(height: 20),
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
                    style: const TextStyle(fontSize: 12, height: 1.8, color: MF.textSoft)),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    RedButton(label: 'Explorar filme', onPressed: onExplorar),
                    OutlinedButton(
                      onPressed: onLista,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: const Color(0x1AFFFFFF),
                        side: const BorderSide(color: Color(0x4DFFFFFF)),
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                      child: Text(favorito ? 'Na minha lista' : 'Minha lista'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const _meta = TextStyle(fontSize: 11, color: MF.textMeta);
}

class _CampoBusca extends StatelessWidget {
  const _CampoBusca({required this.controller, required this.onChanged});
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        cursorColor: MF.red,
        style: const TextStyle(fontSize: 12, color: Colors.white),
        decoration: InputDecoration(
          hintText: 'Buscar por título...',
          hintStyle: const TextStyle(color: Color(0xFF777777), fontSize: 12),
          filled: true,
          fillColor: MF.input,
          contentPadding: const EdgeInsets.symmetric(horizontal: 13),
          prefixIcon: const Icon(Icons.search, size: 18, color: MF.mutedDark),
          prefixIconConstraints: const BoxConstraints(minWidth: 38),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close, size: 16, color: MF.mutedDark),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: const BorderSide(color: MF.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: const BorderSide(color: MF.red),
          ),
        ),
      ),
    );
  }
}

class _ChipGenero extends StatelessWidget {
  const _ChipGenero({required this.label, required this.ativo, required this.onTap});
  final String label;
  final bool ativo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: ativo ? MF.red : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: ativo ? MF.red : MF.border),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 10, color: ativo ? Colors.white : const Color(0xFFAAAAAA))),
      ),
    );
  }
}

class _Rodape extends StatelessWidget {
  const _Rodape();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFF1B1B1B))),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFF9CA3AF), width: 2)),
        ),
        child: const Text(
          'Todos os direitos reservados por Danilo Macri © 2026',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: MF.text),
        ),
      ),
    );
  }
}
