import 'package:flutter/material.dart';
import '../../models/projeto.dart';
import '../../models/ponto_coletado.dart';
import '../../services/projeto_service.dart';

class ProjetosScreen extends StatefulWidget {
  final List<PontoColetado> pontosAtivos;
  final VoidCallback onPontosLimpos;

  const ProjetosScreen({
    super.key,
    required this.pontosAtivos,
    required this.onPontosLimpos,
  });

  @override
  State<ProjetosScreen> createState() => _ProjetosScreenState();
}

class _ProjetosScreenState extends State<ProjetosScreen> {
  List<Projeto> _projetos = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final lista = await ProjetoService.carregar();
    if (mounted) {
      setState(() {
        _projetos = lista;
        _carregando = false;
      });
    }
  }

  Future<void> _salvarProjeto() async {
    if (widget.pontosAtivos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Nenhum ponto coletado para salvar'),
        backgroundColor: Colors.orange,
      ));
      return;
    }
    final ctrlNome =
        TextEditingController(text: 'Projeto ${_projetos.length + 1}');
    final ctrlDesc = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Salvar projeto'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: ctrlNome,
            decoration: const InputDecoration(
              labelText: 'Nome do projeto',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: ctrlDesc,
            decoration: const InputDecoration(
              labelText: 'Descricao (opcional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Text('${widget.pontosAtivos.length} pontos serao salvos',
              style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Salvar')),
        ],
      ),
    );
    if (ok != true || !mounted) {
      return;
    }
    final proj = Projeto(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      nome: ctrlNome.text.trim().isEmpty ? 'Projeto' : ctrlNome.text.trim(),
      descricao: ctrlDesc.text.trim(),
      dataInicio: DateTime.now(),
      pontos: List.from(widget.pontosAtivos),
    );
    _projetos.insert(0, proj);
    await ProjetoService.salvar(_projetos);
    widget.onPontosLimpos();
    if (mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Projeto "${proj.nome}" salvo!'),
        backgroundColor: Colors.green.shade800,
      ));
    }
  }

  Future<void> _exportar(Projeto proj) async {
    final fmt = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Compartilhar como'),
        children: [
          _opt(ctx, 'CSV', 'csv', Icons.table_chart, 'Excel / QGIS'),
          _opt(ctx, 'GPX', 'gpx', Icons.gps_fixed, 'GPS generico'),
          _opt(ctx, 'KML', 'kml', Icons.map, 'Google Earth'),
          _opt(ctx, 'SHP(WKT)', 'shp', Icons.layers, 'Shapefile QGIS'),
        ],
      ),
    );
    if (fmt == null || !mounted) {
      return;
    }
    try {
      await ProjetoService.exportarECompartilhar(proj, fmt);
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erro: $e'), backgroundColor: Colors.red));
    }
  }

  SimpleDialogOption _opt(BuildContext ctx, String label, String fmt,
          IconData icon, String sub) =>
      SimpleDialogOption(
        onPressed: () => Navigator.pop(ctx, fmt),
        child: Row(children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            Text(sub, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ]),
        ]),
      );

  Future<void> _excluir(Projeto proj) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir projeto'),
        content: Text('Excluir "${proj.nome}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (ok != true) {
      return;
    }
    _projetos.remove(proj);
    await ProjetoService.salvar(_projetos);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : Column(children: [
              if (widget.pontosAtivos.isNotEmpty)
                Container(
                  margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: Colors.blue.withValues(alpha: 0.4)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.pending_actions,
                        color: Colors.blue, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${widget.pontosAtivos.length} pontos na sessao atual',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: _salvarProjeto,
                      icon: const Icon(Icons.save, size: 16),
                      label: const Text('Salvar'),
                    ),
                  ]),
                ),
              Expanded(
                child: _projetos.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.folder_open,
                                size: 64, color: Colors.grey.shade600),
                            const SizedBox(height: 12),
                            Text('Nenhum projeto salvo',
                                style: TextStyle(color: Colors.grey.shade500)),
                            const SizedBox(height: 4),
                            Text('Colete pontos e salve como projeto',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey.shade600)),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(12),
                        itemCount: _projetos.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) => _buildCard(_projetos[i]),
                      ),
              ),
            ]),
    );
  }

  Widget _buildCard(Projeto proj) {
    final fixed = proj.pontos.where((p) => p.fixStatus == 'RTK_FIXED').length;
    final float = proj.pontos.where((p) => p.fixStatus == 'RTK_FLOAT').length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.folder, color: Colors.blue, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(proj.nome,
                    style: const TextStyle(
                        fontWeight: FontWeight.w500, fontSize: 15)),
              ),
              Text(proj.dataInicio.toString().substring(0, 10),
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ]),
            if (proj.descricao.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(proj.descricao,
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
            const SizedBox(height: 8),
            Row(children: [
              _badge('${proj.totalPontos} pts', Colors.blue),
              const SizedBox(width: 6),
              if (fixed > 0) _badge('$fixed fixed', Colors.green),
              const SizedBox(width: 6),
              if (float > 0) _badge('$float float', Colors.orange),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.share, size: 20),
                tooltip: 'Compartilhar',
                onPressed: () => _exportar(proj),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    size: 20, color: Colors.red),
                tooltip: 'Excluir',
                onPressed: () => _excluir(proj),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _badge(String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 11, color: color, fontWeight: FontWeight.w500)),
      );
}
