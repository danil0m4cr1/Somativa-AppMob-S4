import 'package:flutter/material.dart';
import '../models/filme.dart';
import '../_core/theme.dart';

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
