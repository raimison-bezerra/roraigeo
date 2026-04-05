import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../widgets/shared_widgets.dart';

class BaseMapaScreen extends StatefulWidget {
  final Map<String, dynamic> status;
  const BaseMapaScreen({super.key, required this.status});

  @override
  State<BaseMapaScreen> createState() => _BaseMapaScreenState();
}

class _BaseMapaScreenState extends State<BaseMapaScreen> {
  final MapController _map = MapController();
  bool _mapaIniciado = false;

  @override
  void didUpdateWidget(covariant BaseMapaScreen old) {
    super.didUpdateWidget(old);
    final lat = double.tryParse(widget.status["lat"]?.toString() ?? "0") ?? 0.0;
    final lon = double.tryParse(widget.status["lon"]?.toString() ?? "0") ?? 0.0;
    if (lat != 0.0 && lon != 0.0 && _mapaIniciado) {
      try {
        _map.move(LatLng(lat, lon), 17);
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final latStr = widget.status["lat"]?.toString() ?? "0";
    final lonStr = widget.status["lon"]?.toString() ?? "0";
    final altStr = widget.status["alt"]?.toString() ?? "0";
    final sats = widget.status["sats"]?.toString() ?? "0";
    final epe = widget.status["svinAccM"]?.toString() ?? "0";
    final fixo = widget.status["svinCompleto"] == true;
    final lat = double.tryParse(latStr) ?? 0.0;
    final lon = double.tryParse(lonStr) ?? 0.0;
    final tem = lat != 0.0 && lon != 0.0;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: Colors.black26,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              InfoChip(Icons.satellite_alt, "$sats sats"),
              InfoChip(Icons.height,
                  "${double.tryParse(altStr)?.toStringAsFixed(1) ?? "—"}m"),
              InfoChip(Icons.radar,
                  "${double.tryParse(epe)?.toStringAsFixed(1) ?? "—"}m EPE"),
              InfoChip(fixo ? Icons.check_circle : Icons.hourglass_bottom,
                  fixo ? "FIXO" : "SVIN"),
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
                      initialZoom: 17,
                      onMapReady: () => _mapaIniciado = true,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                        userAgentPackageName: "com.example.roraigeo",
                      ),
                      MarkerLayer(markers: [
                        Marker(
                          point: LatLng(lat, lon),
                          width: 56,
                          height: 56,
                          child: const MarcadorBase(),
                        ),
                      ]),
                    ],
                  ),
                  Positioned(
                    bottom: 16,
                    right: 16,
                    child: FloatingActionButton.small(
                      heroTag: "centerBase",
                      onPressed: () => _map.move(LatLng(lat, lon), 17),
                      child: const Icon(Icons.my_location),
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
                            fixo ? "BASE RTK — FIXO" : "BASE RTK — SVIN",
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: fixo
                                    ? Colors.greenAccent
                                    : Colors.orangeAccent),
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
                      Icon(Icons.map_outlined, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text("Aguardando posicao GPS...",
                          style: TextStyle(color: Colors.grey)),
                      SizedBox(height: 8),
                      Text("Leve a base ao ar livre",
                          style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}
