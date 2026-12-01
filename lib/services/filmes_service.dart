import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/filme.dart';

const _urlFilmes =
    'https://raw.githubusercontent.com/danielvieira95/DESM-2/master/filmes.json';

class FilmesService {
  final _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 20),
    responseType: ResponseType.plain,
  ));

  Future<List<Filme>> buscar() async {
    final r = await _dio.get<String>(_urlFilmes);
    final dados = jsonDecode(r.data ?? '[]') as List;
    return [
      for (var i = 0; i < dados.length; i++)
        Filme.fromJson(Map<String, dynamic>.from(dados[i] as Map), i),
    ];
  }
}
