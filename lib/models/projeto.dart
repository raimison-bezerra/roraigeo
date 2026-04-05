import 'ponto_coletado.dart';

class Projeto {
  final String id;
  String nome;
  String descricao;
  final DateTime dataInicio;
  DateTime? dataFim;
  List<PontoColetado> pontos;

  Projeto({
    required this.id,
    required this.nome,
    this.descricao = '',
    required this.dataInicio,
    this.dataFim,
    List<PontoColetado>? pontos,
  }) : pontos = pontos ?? [];

  int get totalPontos => pontos.length;

  String get resumo {
    final fixed = pontos.where((p) => p.fixStatus == 'RTK_FIXED').length;
    final float = pontos.where((p) => p.fixStatus == 'RTK_FLOAT').length;
    return '$totalPontos pts · $fixed fixed · $float float';
  }

  // Serialização para JSON (persistência local)
  Map<String, dynamic> toJson() => {
        'id': id,
        'nome': nome,
        'descricao': descricao,
        'dataInicio': dataInicio.toIso8601String(),
        'dataFim': dataFim?.toIso8601String(),
        'pontos': pontos.map((p) => p.toJson()).toList(),
      };

  factory Projeto.fromJson(Map<String, dynamic> j) => Projeto(
        id: j['id'] as String,
        nome: j['nome'] as String,
        descricao: j['descricao'] as String? ?? '',
        dataInicio: DateTime.parse(j['dataInicio'] as String),
        dataFim: j['dataFim'] != null
            ? DateTime.parse(j['dataFim'] as String)
            : null,
        pontos: (j['pontos'] as List<dynamic>)
            .map((e) => PontoColetado.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  // Exportações
  String toCsv() {
    final buf = StringBuffer();
    buf.writeln('ID,Codigo,Nome,Categoria,Descricao,Latitude,Longitude,'
        'Altitude,Precisao,FixStatus,Timestamp,Projeto');
    for (final p in pontos) {
      buf.writeln('${p.toCSV()},$nome');
    }
    return buf.toString();
  }

  String toGpx() {
    final buf = StringBuffer();
    buf.writeln('<?xml version="1.0" encoding="UTF-8"?>');
    buf.writeln('<gpx version="1.1" creator="RoraiGeo RTK"');
    buf.writeln('  xmlns="http://www.topografix.com/GPX/1/1">');
    buf.writeln('  <metadata>');
    buf.writeln('    <name>${_esc(nome)}</name>');
    buf.writeln('    <desc>${_esc(descricao)}</desc>');
    buf.writeln('    <time>${dataInicio.toIso8601String()}</time>');
    buf.writeln('  </metadata>');
    for (final p in pontos) {
      buf.write(p.toGPX());
    }
    buf.writeln('</gpx>');
    return buf.toString();
  }

  String toKml() {
    final buf = StringBuffer();
    buf.writeln('<?xml version="1.0" encoding="UTF-8"?>');
    buf.writeln('<kml xmlns="http://www.opengis.net/kml/2.2">');
    buf.writeln('<Document>');
    buf.writeln('  <name>${_esc(nome)}</name>');
    buf.writeln('  <description>${_esc(descricao)}</description>');
    for (final p in pontos) {
      buf.write(p.toKML());
    }
    buf.writeln('</Document></kml>');
    return buf.toString();
  }

  String toShp() {
    // Shapefile em formato WKT (compatível com QGIS via CSV+WKT)
    final buf = StringBuffer();
    buf.writeln(
        'WKT,ID,Codigo,Nome,Categoria,Altitude,Precisao,FixStatus,Timestamp');
    for (final p in pontos) {
      buf.writeln(
          '"POINT (${p.lon.toStringAsFixed(8)} ${p.lat.toStringAsFixed(8)})",'
          '${p.id},${p.codigo},${p.nome},${p.categoria.nome},'
          '${p.alt.toStringAsFixed(3)},${p.precisao.toStringAsFixed(3)},'
          '${p.fixStatus},${p.timestamp.toIso8601String()}');
    }
    return buf.toString();
  }

  String _esc(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');
}
