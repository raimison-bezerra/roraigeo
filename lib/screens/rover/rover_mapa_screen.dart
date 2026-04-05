import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../models/ponto_coletado.dart';
import '../../widgets/shared_widgets.dart';

class RoverMapaScreen extends StatefulWidget {
  final Map<String, dynamic> status;
  final List<LatLng> trajeto;
  final List<PontoColetado> pontos;
  final VoidCallback onLimparTrajeto;

  const RoverMapaScreen({
    super.key,
    required this.status,
    required this.trajeto,
    required this.pontos,
    required this.onLimparTrajeto,
  });

  @override
  State<RoverMapaScreen> createState() => _RoverMapaScreenState();
}

class _RoverMapaScreenState extends State<RoverMapaScreen> {
  final MapController _map = MapController();
  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final latStr = widget.status["lat"]?.toString() ?? "0";
    final lonStr = widget.status["lon"]?.toString() ?? "0";
    final fix = widget.status["fixQuality"]?.toString() ?? "0";
    final lat = double.tryParse(latStr) ?? 0.0;
    final lon = double.tryParse(lonStr) ?? 0.0;
    final tem = lat != 0.0 && lon != 0.0;
    final corRover = fix == "4"
        ? Colors.greenAccent
        : fix == "5"
            ? Colors.orangeAccent
            : Colors.grey;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: Colors.black26,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              InfoChip(
                  Icons.gps_fixed,
                  fix == "4"
                      ? "FIXED"
                      : fix == "5"
                          ? "FLOAT"
                          : "NO FIX"),
              InfoChip(
                  Icons.satellite_alt, "${widget.status["sats"] ?? "—"} sats"),
              InfoChip(Icons.radar,
                  "${double.tryParse(widget.status["svinAccM"]?.toString() ?? "0")?.toStringAsFixed(2) ?? "—"}m"),
              InfoChip(Icons.timeline, "${widget.trajeto.length} pts"),
            ],
          ),
        ),
        Expanded(
          child: tem
              ? Stack(children: [
                  FlutterMap(
                    mapController: _map,
                    options: MapOptions(
                      initialCenter: LatLng(lat, lon),
                      initialZoom: 18,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                        userAgentPackageName: "com.example.roraigeo",
                      ),
                      if (widget.trajeto.length > 1)
                        PolylineLayer(polylines: [
                          Polyline(
                            points: widget.trajeto,
                            color: (fix == '4'
                                    ? Colors.greenAccent
                                    : fix == '5'
                                        ? Colors.orangeAccent
                                        : Colors.blueGrey)
                                .withValues(alpha: 0.8),
                            strokeWidth: fix == '4' ? 3.5 : 2.5,
                          ),
                        ]),
                      // Marcadores dos pontos
                      MarkerLayer(
                        markers: widget.pontos
                            .map((p) => Marker(
                                  point: LatLng(p.lat, p.lon),
                                  width: 36,
                                  height: 36,
                                  child: GestureDetector(
                                    onTap: () {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                              "${p.categoria.emoji} ${p.nome} — ${p.coordStr}"),
                                          duration: const Duration(seconds: 3),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: p.categoria.cor
                                            .withValues(alpha: 0.9),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                            color: Colors.white, width: 1.5),
                                      ),
                                      child: Center(
                                        child: Text(p.categoria.emoji,
                                            style:
                                                const TextStyle(fontSize: 14)),
                                      ),
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),
                      // Posicao rover
                      MarkerLayer(markers: [
                        Marker(
                          point: LatLng(lat, lon),
                          width: 48,
                          height: 48,
                          child: MarcadorRover(cor: corRover),
                        ),
                      ]),
                    ],
                  ),
                  Positioned(
                    bottom: 72,
                    right: 16,
                    child: FloatingActionButton.small(
                      heroTag: "centerRover",
                      onPressed: () => _map.move(LatLng(lat, lon), 18),
                      child: const Icon(Icons.my_location),
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    right: 16,
                    child: FloatingActionButton.small(
                      heroTag: "clearTrack",
                      onPressed: widget.onLimparTrajeto,
                      backgroundColor: Colors.red.shade800,
                      child: const Icon(Icons.delete_outline),
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fix == "4"
                                ? "ROVER - RTK FIXED"
                                : fix == "5"
                                    ? "ROVER - RTK FLOAT"
                                    : "ROVER - SEM FIX",
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: corRover),
                          ),
                          Text(
                            "${lat.toStringAsFixed(7)}, ${lon.toStringAsFixed(7)}",
                            style: const TextStyle(
                                fontSize: 10, color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ),
                ])
              : const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.navigation, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text("Aguardando posicao do rover...",
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

// ── Rover Pontos ──────────────────────────────────────────────
