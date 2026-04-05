import 'package:flutter/material.dart';

enum CategoriaPonto {
  geral,
  arvore,
  cerca,
  poco,
  edificacao,
  divisa,
  amostra,
  outro,
}

extension CategoriaPontoExt on CategoriaPonto {
  String get nome => switch (this) {
        CategoriaPonto.geral => "Geral",
        CategoriaPonto.arvore => "Arvore",
        CategoriaPonto.cerca => "Cerca",
        CategoriaPonto.poco => "Poco",
        CategoriaPonto.edificacao => "Edificacao",
        CategoriaPonto.divisa => "Divisa",
        CategoriaPonto.amostra => "Amostra",
        CategoriaPonto.outro => "Outro",
      };

  String get emoji => switch (this) {
        CategoriaPonto.geral => "📍",
        CategoriaPonto.arvore => "🌳",
        CategoriaPonto.cerca => "🚧",
        CategoriaPonto.poco => "💧",
        CategoriaPonto.edificacao => "🏠",
        CategoriaPonto.divisa => "📐",
        CategoriaPonto.amostra => "🔬",
        CategoriaPonto.outro => "📌",
      };

  Color get cor => switch (this) {
        CategoriaPonto.geral => Colors.blue,
        CategoriaPonto.arvore => Colors.green,
        CategoriaPonto.cerca => Colors.orange,
        CategoriaPonto.poco => Colors.cyan,
        CategoriaPonto.edificacao => Colors.brown,
        CategoriaPonto.divisa => Colors.purple,
        CategoriaPonto.amostra => Colors.teal,
        CategoriaPonto.outro => Colors.grey,
      };
}

class PontoColetado {
  final int id;
  final String nome;
  final String descricao;
  final CategoriaPonto categoria;
  final double lat;
  final double lon;
  final double alt;
  final double precisao;
  final String fixStatus;
  final DateTime timestamp;

  PontoColetado({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.categoria,
    required this.lat,
    required this.lon,
    required this.alt,
    required this.precisao,
    required this.fixStatus,
    required this.timestamp,
  });

  String get codigo => "P${id.toString().padLeft(4, "0")}";

  Map<String, dynamic> toJson() => {
        'id': id,
        'nome': nome,
        'descricao': descricao,
        'categoria': categoria.index,
        'lat': lat,
        'lon': lon,
        'alt': alt,
        'precisao': precisao,
        'fixStatus': fixStatus,
        'timestamp': timestamp.toIso8601String(),
      };

  factory PontoColetado.fromJson(Map<String, dynamic> j) => PontoColetado(
        id: j['id'] as int,
        nome: j['nome'] as String,
        descricao: j['descricao'] as String? ?? '',
        categoria: CategoriaPonto.values[j['categoria'] as int],
        lat: (j['lat'] as num).toDouble(),
        lon: (j['lon'] as num).toDouble(),
        alt: (j['alt'] as num).toDouble(),
        precisao: (j['precisao'] as num).toDouble(),
        fixStatus: j['fixStatus'] as String,
        timestamp: DateTime.parse(j['timestamp'] as String),
      );

  String get coordStr => "${lat.toStringAsFixed(7)}, ${lon.toStringAsFixed(7)}";

  String toCSV() => "$id,$codigo,$nome,${categoria.nome},$descricao,"
      "${lat.toStringAsFixed(8)},${lon.toStringAsFixed(8)},"
      "${alt.toStringAsFixed(3)},${precisao.toStringAsFixed(3)},"
      "$fixStatus,${timestamp.toIso8601String()}";

  String toGPX() =>
      '  <wpt lat="${lat.toStringAsFixed(8)}" lon="${lon.toStringAsFixed(8)}">\n'
      '    <ele>${alt.toStringAsFixed(3)}</ele>\n'
      '    <n>$codigo - $nome</n>\n'
      '    <desc>$descricao | ${categoria.nome} | fix:$fixStatus | prec:${precisao.toStringAsFixed(3)}m</desc>\n'
      '    <time>${timestamp.toIso8601String()}</time>\n'
      '  </wpt>\n';

  String toKML() => '    <Placemark>\n'
      '      <n>$codigo - $nome</n>\n'
      '      <description>$descricao | ${categoria.nome} | fix:$fixStatus | prec:${precisao.toStringAsFixed(3)}m</description>\n'
      '      <Point><coordinates>${lon.toStringAsFixed(8)},${lat.toStringAsFixed(8)},${alt.toStringAsFixed(3)}</coordinates></Point>\n'
      '    </Placemark>\n';
}
