import 'package:flutter/material.dart';
import '../../models/ponto_coletado.dart';

class RoverPontosScreen extends StatelessWidget {
  final List<PontoColetado> pontos;
  final void Function(PontoColetado) onRemover;
  final VoidCallback onLimpar;

  const RoverPontosScreen({
    super.key,
    required this.pontos,
    required this.onRemover,
    required this.onLimpar,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(
            children: [
              Text("${pontos.length} pontos coletados",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14)),
              const Spacer(),
              if (pontos.isNotEmpty) ...[
                PopupMenuButton<String>(
                  icon: const Icon(Icons.upload_file),
                  tooltip: "Exportar",
                  onSelected: (fmt) => _exportar(context, fmt),
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                        value: "csv",
                        child: ListTile(
                            leading: Icon(Icons.table_chart),
                            title: Text("Exportar CSV"),
                            dense: true)),
                    PopupMenuItem(
                        value: "gpx",
                        child: ListTile(
                            leading: Icon(Icons.map),
                            title: Text("Exportar GPX"),
                            dense: true)),
                    PopupMenuItem(
                        value: "kml",
                        child: ListTile(
                            leading: Icon(Icons.public),
                            title: Text("Exportar KML"),
                            dense: true)),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.delete_sweep, color: Colors.red),
                  tooltip: "Limpar todos",
                  onPressed: () => showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text("Limpar pontos?"),
                      content:
                          Text("Remover todos os ${pontos.length} pontos?"),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text("Cancelar")),
                        FilledButton(
                          onPressed: () {
                            onLimpar();
                            Navigator.pop(context);
                          },
                          style: FilledButton.styleFrom(
                              backgroundColor: Colors.red),
                          child: const Text("Limpar"),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: pontos.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_location_alt,
                          size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text("Nenhum ponto coletado",
                          style: TextStyle(color: Colors.grey)),
                      SizedBox(height: 8),
                      Text("Use o botao Marcar Ponto na aba Status",
                          style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: pontos.length,
                  itemBuilder: (_, i) {
                    final p = pontos[pontos.length - 1 - i];
                    return Dismissible(
                      key: Key("ponto_${p.id}"),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.red.shade900,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) => onRemover(p),
                      child: ListTile(
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: p.categoria.cor.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: p.categoria.cor.withValues(alpha: 0.5)),
                          ),
                          child: Center(
                            child: Text(p.categoria.emoji,
                                style: const TextStyle(fontSize: 18)),
                          ),
                        ),
                        title: Row(children: [
                          Text(p.codigo,
                              style: TextStyle(
                                  fontSize: 11,
                                  color: p.categoria.cor,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(p.nome,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis),
                          ),
                        ]),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.coordStr,
                                style: const TextStyle(
                                    fontSize: 11, fontFamily: "monospace")),
                            Row(children: [
                              Text("Alt: ${p.alt.toStringAsFixed(2)}m",
                                  style: const TextStyle(fontSize: 11)),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: (p.fixStatus == "RTK_FIXED"
                                          ? Colors.green
                                          : p.fixStatus == "RTK_FLOAT"
                                              ? Colors.orange
                                              : Colors.grey)
                                      .withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  p.fixStatus,
                                  style: TextStyle(
                                      fontSize: 10,
                                      color: p.fixStatus == "RTK_FIXED"
                                          ? Colors.greenAccent
                                          : p.fixStatus == "RTK_FLOAT"
                                              ? Colors.orangeAccent
                                              : Colors.grey),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text("${p.precisao.toStringAsFixed(3)}m",
                                  style: const TextStyle(
                                      fontSize: 11, color: Colors.grey)),
                            ]),
                            if (p.descricao.isNotEmpty)
                              Text(p.descricao,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey,
                                      fontStyle: FontStyle.italic),
                                  overflow: TextOverflow.ellipsis),
                          ],
                        ),
                        isThreeLine: p.descricao.isNotEmpty,
                        trailing: Text(
                          "${p.timestamp.hour.toString().padLeft(2, "0")}:"
                          "${p.timestamp.minute.toString().padLeft(2, "0")}",
                          style:
                              const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _exportar(BuildContext context, String formato) {
    final ts = DateTime.now();
    final pref = "rover_${ts.year}"
        "${ts.month.toString().padLeft(2, "0")}"
        "${ts.day.toString().padLeft(2, "0")}";

    String conteudo;
    String nomeArq;

    if (formato == "csv") {
      conteudo =
          "id,codigo,nome,categoria,descricao,lat,lon,alt,precisao,fix,data\n"
          "${pontos.map((p) => p.toCSV()).join("\n")}";
      nomeArq = "$pref.csv";
    } else if (formato == "gpx") {
      conteudo = '<?xml version="1.0" encoding="UTF-8"?>\n'
          '<gpx version="1.1" creator="RoraiGeo RTK">\n'
          '${pontos.map((p) => p.toGPX()).join()}'
          '</gpx>';
      nomeArq = "$pref.gpx";
    } else {
      conteudo = '<?xml version="1.0" encoding="UTF-8"?>\n'
          '<kml xmlns="http://www.opengis.net/kml/2.2">\n'
          '  <Document>\n'
          '    <n>RoraiGeo RTK - $pref</n>\n'
          '${pontos.map((p) => p.toKML()).join()}'
          '  </Document>\n'
          '</kml>';
      nomeArq = "$pref.kml";
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Exportar $nomeArq"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("${pontos.length} pontos — copie o conteudo:"),
            const SizedBox(height: 8),
            Container(
              height: 200,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SingleChildScrollView(
                child: SelectableText(conteudo,
                    style:
                        const TextStyle(fontFamily: "monospace", fontSize: 10)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Fechar")),
        ],
      ),
    );
  }
}
