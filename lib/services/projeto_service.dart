import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/projeto.dart';

class ProjetoService {
  static const _arquivo = 'projetos.json';

  static Future<File> _getFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_arquivo');
  }

  static Future<List<Projeto>> carregar() async {
    try {
      final file = await _getFile();
      if (!await file.exists()) return [];
      final json = jsonDecode(await file.readAsString()) as List<dynamic>;
      return json
          .map((e) => Projeto.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.dataInicio.compareTo(a.dataInicio));
    } catch (_) {
      return [];
    }
  }

  static Future<void> salvar(List<Projeto> projetos) async {
    final file = await _getFile();
    await file.writeAsString(
      jsonEncode(projetos.map((p) => p.toJson()).toList()),
    );
  }

  // Gera arquivo e abre share sheet do sistema
  static Future<void> exportarECompartilhar(Projeto p, String formato) async {
    final dir = await getTemporaryDirectory();
    final nome = p.nome
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(' ', '_')
        .toLowerCase();
    final ts = p.dataInicio.toString().substring(0, 10);
    final ext = formato == 'shp' ? 'csv' : formato;
    final path = '${dir.path}/${nome}_$ts.$ext';

    final conteudo = switch (formato) {
      'csv' => p.toCsv(),
      'gpx' => p.toGpx(),
      'kml' => p.toKml(),
      'shp' => p.toShp(),
      _ => p.toCsv(),
    };

    final file = File(path);
    await file.writeAsString(conteudo);

    final mimeType = switch (formato) {
      'csv' => 'text/csv',
      'gpx' => 'application/gpx+xml',
      'kml' => 'application/vnd.google-earth.kml+xml',
      'shp' => 'text/csv',
      _ => 'text/plain',
    };

    await Share.shareXFiles(
      [XFile(path, mimeType: mimeType)],
      subject: '${p.nome} - RoraiGeo RTK',
    );
  }
}
