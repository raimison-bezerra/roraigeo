import 'package:flutter/material.dart';

class SobreScreen extends StatelessWidget {
  const SobreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sobre'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Center(
              child: Column(children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.lightBlueAccent.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: Colors.lightBlueAccent.withValues(alpha: 0.3)),
                  ),
                  child: const Icon(Icons.satellite_alt,
                      size: 48, color: Colors.lightBlueAccent),
                ),
                const SizedBox(height: 16),
                const Text('RoraiGeo',
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2)),
                const SizedBox(height: 4),
                const Text('Sistema RTK GNSS',
                    style: TextStyle(fontSize: 14, color: Colors.white54)),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.lightBlueAccent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: Colors.lightBlueAccent.withValues(alpha: 0.3)),
                  ),
                  child: const Text('v1.0.0',
                      style: TextStyle(
                          fontSize: 12, color: Colors.lightBlueAccent)),
                ),
              ]),
            ),

            const SizedBox(height: 32),

            // Hardware Base
            _secao('Estacao Base', Icons.cell_tower, Colors.greenAccent),
            _item('Modulo GNSS', 'Quectel LC29H(BS)'),
            _item('Bandas', 'L1 + L5 dual-band'),
            _item('Sistemas', 'GPS, BeiDou, GLONASS, Galileo, QZSS'),
            _item('Precisao pos. fixo', '< 1.5m CEP (autonomo)'),
            _item('Firmware', 'LC29HBSNR11A01S'),
            _item('Microcontrolador', 'Heltec WiFi LoRa 32 V3'),
            _item('Processador', 'ESP32-S3 dual-core 240MHz'),
            _item('Link RTCM', 'LoRa 915MHz SX1262'),
            _item('Conectividade app', 'BLE 5.0'),

            const SizedBox(height: 20),

            // Hardware Rover
            _secao('Rover', Icons.gps_fixed, Colors.lightBlueAccent),
            _item('Modulo GNSS', 'Quectel LC29H(DA)'),
            _item('Bandas', 'L1 + L5 dual-band'),
            _item('Sistemas', 'GPS, BeiDou, GLONASS, Galileo, QZSS'),
            _item('Precisao RTK Fixed', '< 1.5cm CEP + 1ppm'),
            _item('Precisao RTK Float', '< 0.6m CEP'),
            _item('Convergencia', 'Tipicamente < 10s em ceu aberto'),
            _item('Microcontrolador', 'Heltec WiFi LoRa 32 V3'),
            _item('Processador', 'ESP32-S3 dual-core 240MHz'),
            _item('Link RTCM', 'LoRa 915MHz SX1262'),
            _item('Conectividade app', 'BLE 5.0'),
            _item('LED status', 'Vermelho=sem fix  Azul=Float  Verde=Fixed'),

            const SizedBox(height: 20),

            // Comunicacao
            _secao(
                'Comunicacao LoRa', Icons.wifi_tethering, Colors.orangeAccent),
            _item('Frequencia', '915 MHz (faixa ISM Brasil)'),
            _item('Chip', 'Semtech SX1262'),
            _item('Modulacao', 'LoRa SF7 BW125kHz'),
            _item('Potencia TX', '14 dBm'),
            _item('Alcance tipico', '2-5 km campo aberto'),
            _item('Payload maximo', '255 bytes'),
            _item('Mensagens RTCM',
                '1005, 1019, 1020, 1042, 1046,\n1074, 1084, 1094, 1114, 1124'),

            const SizedBox(height: 20),

            // App
            _secao('Aplicativo', Icons.phone_android, Colors.purpleAccent),
            _item('Plataforma', 'Flutter (Android / iOS)'),
            _item('Mapa', 'OpenStreetMap via flutter_map'),
            _item('Exportacao', 'CSV, GPX, KML, SHP (WKT)'),
            _item('Armazenamento', 'Local — funciona offline'),
            _item('Sistema de coord.', 'WGS84 (EPSG:4326)'),

            const SizedBox(height: 20),

            // Sobre
            _secao('Desenvolvimento', Icons.code, Colors.white54),
            _item('Projeto', 'RoraiGeo RTK'),
            _item('Localizacao', 'Boa Vista, Roraima — Brasil'),
            _item('Tecnologias',
                'Arduino/ESP-IDF, Flutter/Dart,\nLoRa, BLE, RTCM 3.x, NMEA 0183'),

            const SizedBox(height: 40),

            const Center(
              child: Text(
                'Precisao centimetrica ao alcance de todos',
                style: TextStyle(
                    fontSize: 12,
                    color: Colors.white24,
                    fontStyle: FontStyle.italic),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _secao(String titulo, IconData icone, Color cor) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(children: [
          Icon(icone, size: 16, color: cor),
          const SizedBox(width: 8),
          Text(titulo,
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600, color: cor)),
        ]),
      );

  Widget _item(String chave, String valor) => Padding(
        padding: const EdgeInsets.only(bottom: 8, left: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 150,
              child: Text(chave,
                  style: const TextStyle(fontSize: 13, color: Colors.white54)),
            ),
            Expanded(
              child: Text(valor,
                  style: const TextStyle(fontSize: 13, color: Colors.white)),
            ),
          ],
        ),
      );
}
