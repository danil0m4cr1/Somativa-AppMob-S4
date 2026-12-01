class Filme {
  final int id;
  final String titulo;
  final String poster;
  final String capa;
  final String duracao;
  final String ano;
  final String nota;
  final String genero;
  final String classificacao;
  final String descricao;

  const Filme({
    required this.id,
    required this.titulo,
    required this.poster,
    required this.capa,
    required this.duracao,
    required this.ano,
    required this.nota,
    this.genero = 'Não informado',
    this.classificacao = 'Não informado',
    this.descricao = 'Descrição não disponível.',
  });

  factory Filme.fromJson(Map<String, dynamic> json, int index) {
    final imagem = (json['imagem'] ?? '').toString();
    return Filme(
      id: index + 1,
      titulo: (json['nome'] ?? '').toString(),
      poster: imagem,
      capa: imagem,
      duracao: (json['duração'] ?? json['duracao'] ?? '').toString(),
      ano: (json['ano de lançamento'] ?? '').toString(),
      nota: (json['nota'] ?? '').toString(),
    );
  }
}
