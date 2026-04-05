import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class SatelitesScreen extends StatelessWidget {
  final List<Map<String, dynamic>> snrData;
  const SatelitesScreen({super.key, required this.snrData});

  @override
  Widget build(BuildContext context) {
    if (snrData.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.satellite_alt, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text("Aguardando dados de satelites...",
                style: TextStyle(color: Colors.grey)),
            SizedBox(height: 8),
            Text("Conecte-se e aguarde sinal GPS",
                style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      );
    }

    final maxSnr =
        snrData.map((e) => (e["snr"] as int)).reduce((a, b) => a > b ? a : b);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("${snrData.length} satelites visiveis",
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              Row(children: [
                _legenda(Colors.green, "Bom (>=30)"),
                const SizedBox(width: 12),
                _legenda(Colors.orange, "Fraco (<30)"),
              ]),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 16, 32),
            child: BarChart(
              BarChartData(
                maxY: (maxSnr + 5).toDouble(),
                minY: 0,
                gridData: FlGridData(
                  show: true,
                  horizontalInterval: 10,
                  getDrawingHorizontalLine: (v) => const FlLine(
                    color: Colors.white12,
                    strokeWidth: 1,
                  ),
                  drawVerticalLine: false,
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 10,
                      reservedSize: 28,
                      getTitlesWidget: (v, _) => Text(
                        v.toInt().toString(),
                        style:
                            const TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (value, _) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= snrData.length) {
                          return const SizedBox();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            snrData[idx]["id"]
                                .toString()
                                .replaceAll("GP", "")
                                .replaceAll("GL", "")
                                .replaceAll("GA", "")
                                .replaceAll("GB", ""),
                            style: const TextStyle(
                                fontSize: 8, color: Colors.grey),
                          ),
                        );
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                barGroups: List.generate(snrData.length, (i) {
                  final snr = (snrData[i]["snr"] as int).toDouble();
                  final cor = snr >= 30 ? Colors.green : Colors.orange;
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: snr,
                        color: cor,
                        width: snrData.length > 20 ? 8 : 14,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(3)),
                      ),
                    ],
                  );
                }),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, _, rod, __) {
                      final sat = snrData[group.x]["id"];
                      return BarTooltipItem(
                        "$sat\n${rod.toY.toInt()} dB-Hz",
                        const TextStyle(color: Colors.white, fontSize: 12),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _legenda(Color cor, String label) {
    return Row(children: [
      Container(width: 12, height: 12, color: cor),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
    ]);
  }
}
