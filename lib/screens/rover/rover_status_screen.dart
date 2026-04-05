import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../../models/ponto_coletado.dart';
import '../../widgets/shared_widgets.dart';

class RoverStatusScreen extends StatelessWidget {
  final Map<String, dynamic> status;
  final bool conectado;
  final bool escaneando;
  final VoidCallback onEscanear;
  final int proximoId;
  final void Function(PontoColetado) onMarcarPonto;

  const RoverStatusScreen({
    super.key,
    required this.status,
    required this.conectado,
    required this.escaneando,
    required this.onEscanear,
    required this.proximoId,
    required this.onMarcarPonto,
  });

  @override
  Widget build(BuildContext context) {
    final lat = status["lat"]?.toString() ?? "—";
    final lon = status["lon"]?.toString() ?? "—";
    final alt = status["alt"]?.toString() ?? "—";
    final sats = status["sats"]?.toString() ?? "—";
    final epe = status["epeH"]?.toString() ?? "—";
    final fix = status["fixQuality"]?.toString() ?? "0";
    final rtcmRecv =
        status.containsKey("rtcmRecv") ? status["rtcmRecv"].toString() : "—";

    final (rtkLabel, rtkCor, rtkIcon) = switch (fix) {
      "4" => ("RTK FIXED", Colors.greenAccent, Icons.gps_fixed),
      "5" => ("RTK FLOAT", Colors.orangeAccent, Icons.gps_not_fixed),
      "2" => ("DGPS", Colors.lightBlueAccent, Icons.gps_not_fixed),
      "1" => ("GPS", Colors.grey, Icons.gps_off),
      _ => ("SEM FIX", Colors.red, Icons.gps_off),
    };

    // Distancia ate a base
    final latD = double.tryParse(lat) ?? 0.0;
    final lonD = double.tryParse(lon) ?? 0.0;
    final baseLat =
        double.tryParse(status["baseLat"]?.toString() ?? "0") ?? 0.0;
    final baseLon =
        double.tryParse(status["baseLon"]?.toString() ?? "0") ?? 0.0;
    String distStr = "—";
    if (latD != 0.0 && baseLat != 0.0) {
      final dist = const Distance()
          .as(LengthUnit.Meter, LatLng(latD, lonD), LatLng(baseLat, baseLon));
      distStr = dist < 1000
          ? "${dist.toStringAsFixed(1)}m"
          : "${(dist / 1000).toStringAsFixed(3)}km";
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Card RTK status
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Icon(rtkIcon, color: rtkCor, size: 40),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(rtkLabel,
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: rtkCor)),
                      Text(
                        fix == "4"
                            ? "Precisao centimetrica ativa"
                            : fix == "5"
                                ? "Convergindo para Fixed..."
                                : "Aguardando correcoes RTK",
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                if (fix == "4" || fix == "5")
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: rtkCor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: rtkCor.withValues(alpha: 0.5)),
                    ),
                    child: Text(
                      "${double.tryParse(epe)?.toStringAsFixed(3) ?? "—"}m",
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: rtkCor),
                    ),
                  ),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          CardSecao(
            icon: Icons.location_on,
            iconColor: Colors.greenAccent,
            titulo: "Posicao do Rover",
            linhas: [
              StatusRow("Latitude", lat),
              StatusRow("Longitude", lon),
              StatusRow("Altitude", "$alt m"),
              StatusRow("Satelites", sats),
            ],
          ),
          const SizedBox(height: 12),
          CardSecao(
            icon: Icons.social_distance,
            iconColor: Colors.purpleAccent,
            titulo: "Referencia",
            linhas: [
              StatusRow("Distancia ate a base", distStr),
              StatusRow("Precisao EPE", () {
                final v = double.tryParse(epe) ?? 0.0;
                if (v <= 0.0) return "—";
                return "${v.toStringAsFixed(3)}m";
              }()),
              StatusRow("Msgs RTCM recebidas", rtcmRecv),
              if (status.containsKey("rtcmAge"))
                StatusRow("Ultimo RTCM ha", "${status["rtcmAge"]}s"),
            ],
          ),
          const SizedBox(height: 12),
          // Botao marcar ponto
          FilledButton.icon(
            onPressed: latD != 0.0 ? () => _mostrarDialogPonto(context) : null,
            icon: const Icon(Icons.add_location_alt),
            label: const Text("Marcar Ponto Aqui"),
            style:
                FilledButton.styleFrom(backgroundColor: Colors.green.shade700),
          ),
          if (!conectado) ...[
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: escaneando ? null : onEscanear,
              icon: const Icon(Icons.bluetooth_searching),
              label: Text(escaneando
                  ? "Buscando ROVER-RTK..."
                  : "Conectar ao ROVER-RTK"),
            ),
          ],
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  void _mostrarDialogPonto(BuildContext context) {
    final lat = double.tryParse(status["lat"]?.toString() ?? "0") ?? 0.0;
    final lon = double.tryParse(status["lon"]?.toString() ?? "0") ?? 0.0;
    final alt = double.tryParse(status["alt"]?.toString() ?? "0") ?? 0.0;
    final prec = double.tryParse(status["svinAccM"]?.toString() ?? "0") ?? 0.0;
    final fix = status["fixQuality"]?.toString() ?? "0";

    final ctrlNome = TextEditingController(
        text: "Ponto ${proximoId.toString().padLeft(3, "0")}");
    final ctrlDesc = TextEditingController();
    CategoriaPonto catSel = CategoriaPonto.geral;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Row(children: [
            Icon(Icons.add_location),
            SizedBox(width: 8),
            Text("Marcar Ponto"),
          ]),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: (fix == "4"
                            ? Colors.green
                            : fix == "5"
                                ? Colors.orange
                                : Colors.red)
                        .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(children: [
                    Icon(
                      fix == "4" ? Icons.gps_fixed : Icons.gps_not_fixed,
                      size: 14,
                      color:
                          fix == "4" ? Colors.greenAccent : Colors.orangeAccent,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      fix == "4"
                          ? "RTK FIXED — ${prec.toStringAsFixed(3)}m"
                          : fix == "5"
                              ? "RTK FLOAT — ${prec.toStringAsFixed(3)}m"
                              : "GPS — precisao baixa",
                      style: const TextStyle(fontSize: 12),
                    ),
                  ]),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ctrlNome,
                  decoration: const InputDecoration(
                    labelText: "Nome do ponto",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.label),
                  ),
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ctrlDesc,
                  decoration: const InputDecoration(
                    labelText: "Descricao (opcional)",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.notes),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                const Text("Categoria",
                    style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: CategoriaPonto.values.map((cat) {
                    final sel = cat == catSel;
                    return GestureDetector(
                      onTap: () => setDlg(() => catSel = cat),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: sel
                              ? cat.cor.withValues(alpha: 0.3)
                              : Colors.white10,
                          borderRadius: BorderRadius.circular(20),
                          border:
                              Border.all(color: sel ? cat.cor : Colors.white24),
                        ),
                        child: Text(
                          "${cat.emoji} ${cat.nome}",
                          style: TextStyle(
                              fontSize: 12,
                              color: sel ? cat.cor : Colors.white60),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: fix == "4"
                        ? Colors.green.withValues(alpha: 0.15)
                        : fix == "5"
                            ? Colors.orange.withValues(alpha: 0.15)
                            : Colors.white10,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: fix == "4"
                          ? Colors.greenAccent
                          : fix == "5"
                              ? Colors.orangeAccent
                              : Colors.white24,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Icon(
                          fix == "4" ? Icons.gps_fixed : Icons.gps_not_fixed,
                          size: 14,
                          color: fix == "4"
                              ? Colors.greenAccent
                              : fix == "5"
                                  ? Colors.orangeAccent
                                  : Colors.grey,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          fix == "4"
                              ? "RTK FIXED — precisao centimetrica"
                              : fix == "5"
                                  ? "RTK FLOAT — precisao ~0.3-1.0m"
                                  : "GPS — precisao ~2-5m",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: fix == "4"
                                ? Colors.greenAccent
                                : fix == "5"
                                    ? Colors.orangeAccent
                                    : Colors.grey,
                          ),
                        ),
                      ]),
                      const SizedBox(height: 4),
                      Text(
                        "${lat.toStringAsFixed(7)}, ${lon.toStringAsFixed(7)}   Alt: ${alt.toStringAsFixed(2)}m",
                        style: const TextStyle(
                            fontSize: 11, color: Colors.white54),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Cancelar"),
            ),
            FilledButton.icon(
              onPressed: () {
                final ponto = PontoColetado(
                  id: proximoId,
                  nome: ctrlNome.text.trim().isEmpty
                      ? "Ponto $proximoId"
                      : ctrlNome.text.trim(),
                  descricao: ctrlDesc.text.trim(),
                  categoria: catSel,
                  lat: lat,
                  lon: lon,
                  alt: alt,
                  precisao: prec,
                  fixStatus: fix == "4"
                      ? "RTK_FIXED"
                      : fix == "5"
                          ? "RTK_FLOAT"
                          : "GPS",
                  timestamp: DateTime.now(),
                );
                onMarcarPonto(ponto);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content:
                        Text("${catSel.emoji} Ponto marcado: ${ponto.nome}"),
                    backgroundColor: Colors.green.shade800,
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              icon: const Icon(Icons.add_location),
              label: const Text("Marcar"),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Rover Mapa ────────────────────────────────────────────────
