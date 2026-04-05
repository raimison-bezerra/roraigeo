import 'package:flutter/material.dart';
import '../../services/ble_service.dart';
import '../../widgets/shared_widgets.dart';

class BaseStatusScreen extends StatelessWidget {
  final Map<String, dynamic> status;
  final bool conectado;
  final bool escaneando;
  final VoidCallback onEscanear;
  final BleService ble;

  const BaseStatusScreen({
    super.key,
    required this.status,
    required this.conectado,
    required this.escaneando,
    required this.onEscanear,
    required this.ble,
  });

  @override
  Widget build(BuildContext context) {
    final svinCompleto = status["svinCompleto"] == true;
    final svinAtivo = status["svinAtivo"] == true;
    final lat = status["lat"]?.toString() ?? "—";
    final lon = status["lon"]?.toString() ?? "—";
    final alt = status["alt"]?.toString() ?? "—";
    final sats = status["sats"]?.toString() ?? "—";
    final rtcm = status["rtcmEnv"]?.toString() ?? "—";
    final bytes = status["bytesEnv"]?.toString() ?? "—";
    final svinSeg = status["svinSeg"]?.toString() ?? "0";
    final svinAcc = status["svinAccM"]?.toString() ?? "—";
    final svinPct = (status["svinPct"] as num?)?.toInt() ?? 0;
    final ecefDisp = status["ecefDisponivel"] == true;
    final ecefX = status["ecefX"]?.toString() ?? "";
    final ecefY = status["ecefY"]?.toString() ?? "";
    final ecefZ = status["ecefZ"]?.toString() ?? "";

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildCardSVIN(
              context, svinCompleto, svinAtivo, svinSeg, svinAcc, svinPct),
          if (svinCompleto && ecefDisp) ...[
            const SizedBox(height: 12),
            _buildCardFixed(context, ecefX, ecefY, ecefZ),
          ],
          const SizedBox(height: 12),
          CardSecao(
            icon: Icons.location_on,
            iconColor: Colors.greenAccent,
            titulo: "Posicao da Base",
            linhas: [
              StatusRow("Latitude", lat),
              StatusRow("Longitude", lon),
              StatusRow("Altitude", "$alt m"),
              StatusRow("Satelites", sats),
            ],
          ),
          const SizedBox(height: 12),
          CardSecao(
            icon: Icons.cell_tower,
            iconColor: Colors.purpleAccent,
            titulo: "Transmissao LoRa",
            linhas: [
              StatusRow("Msgs RTCM enviadas", rtcm),
              StatusRow("Bytes enviados", "$bytes B"),
              StatusRow(
                  "Precisao EPE_H",
                  svinAcc != "—" && svinAcc != "0.00"
                      ? "${double.tryParse(svinAcc)?.toStringAsFixed(2) ?? svinAcc}m"
                      : "—"),
            ],
          ),
          if (status["firmware"] != null &&
              status["firmware"].toString().isNotEmpty) ...[
            const SizedBox(height: 12),
            CardIcone(
              icon: Icons.memory,
              iconColor: Colors.tealAccent,
              title: "Firmware: ${status["firmware"]}",
              subtitle: "LC29H BS — Quectel",
            ),
          ],
          if (!conectado) ...[
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: escaneando ? null : onEscanear,
              icon: const Icon(Icons.bluetooth_searching),
              label: Text(
                  escaneando ? "Buscando BASE-RTK..." : "Conectar a BASE-RTK"),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCardFixed(
      BuildContext context, String ex, String ey, String ez) {
    final modoFixed = status["cfgSvinMode"] == 2 ||
        (status["ecefDisponivel"] == true && status["svinCompleto"] == true);

    if (modoFixed) {
      // Base ja esta em Fixed — mostra info + botao Refazer SVIN
      return CardSecao(
        icon: Icons.lock,
        iconColor: Colors.greenAccent,
        titulo: "Modo Fixed Ativo",
        linhas: [
          StatusRow("ECEF X", ex),
          StatusRow("ECEF Y", ey),
          StatusRow("ECEF Z", ez),
          const SizedBox(height: 6),
          const Text(
            "Base transmitindo correcoes RTK com posicao fixa.",
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: conectado
                ? () => ble.enviarComando('{"voltarSVIN":true}')
                : null,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text("Refazer SVIN"),
          ),
        ],
      );
    } else {
      // SVIN concluido mas Fixed nao ativado — mostra botao Ativar Fixed
      return CardSecao(
        icon: Icons.push_pin,
        iconColor: Colors.lightBlueAccent,
        titulo: "Posicao Calculada — Pronta para Fixed",
        linhas: [
          StatusRow("ECEF X", ex),
          StatusRow("ECEF Y", ey),
          StatusRow("ECEF Z", ez),
          const SizedBox(height: 6),
          const Text(
            "Ative o modo Fixed para usar esta posicao permanentemente.",
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: conectado
                    ? () => ble.enviarComando('{"ativarFixed":true}')
                    : null,
                icon: const Icon(Icons.lock, size: 16),
                label: const Text("Ativar Modo Fixed"),
                style: FilledButton.styleFrom(backgroundColor: Colors.blue),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: conectado
                  ? () => ble.enviarComando('{"voltarSVIN":true}')
                  : null,
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text("Refazer SVIN"),
            ),
          ]),
        ],
      );
    }
  }

  Widget _buildCardSVIN(BuildContext context, bool completo, bool ativo,
      String seg, String acc, int pct) {
    final cor = completo
        ? Colors.greenAccent
        : (ativo ? Colors.orangeAccent : Colors.grey);
    final titulo = completo
        ? "BASE FIXO — SVIN Concluido"
        : (ativo ? "SVIN em progresso..." : "Aguardando SVIN");
    String epeStr = "—";
    final epeVal = double.tryParse(acc) ?? 0;
    if (epeVal > 0) {
      epeStr = epeVal >= 1000
          ? "${(epeVal / 1000).toStringAsFixed(1)}km"
          : "${epeVal.toStringAsFixed(1)}m";
    }
    final subtitulo = completo
        ? "Correcoes RTCM sendo transmitidas via LoRa"
        : (ativo
            ? "EPE_H: $epeStr  |  ${seg}s decorridos"
            : "Leve ao ar livre — aguardando satelites");

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(
                completo
                    ? Icons.check_circle
                    : (ativo ? Icons.radar : Icons.hourglass_empty),
                color: cor,
                size: 28,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(subtitulo,
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
              if (ativo && !completo) ...[
                Text("$pct%",
                    style: TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold, color: cor)),
              ],
            ]),
            if (ativo || completo) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: pct / 100.0,
                  minHeight: 10,
                  backgroundColor: Colors.white12,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    completo
                        ? Colors.greenAccent
                        : (pct > 66
                            ? Colors.greenAccent
                            : pct > 33
                                ? Colors.orangeAccent
                                : Colors.redAccent),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("0s",
                      style: TextStyle(fontSize: 10, color: Colors.grey)),
                  Text(completo ? "Concluido!" : "${seg}s",
                      style: TextStyle(fontSize: 10, color: cor)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
