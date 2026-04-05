import 'package:flutter/material.dart';
import 'base/base_home.dart';
import 'rover/rover_home.dart';
import 'sobre_screen.dart';

class SelecaoScreen extends StatelessWidget {
  const SelecaoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: Colors.white54),
            tooltip: 'Sobre',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SobreScreen()),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D1B2A), Color(0xFF1B2838)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 2),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white24),
                ),
                child: const Icon(Icons.satellite_alt,
                    size: 64, color: Colors.lightBlueAccent),
              ),
              const SizedBox(height: 24),
              const Text('RTK GNSS',
                  style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 4)),
              const SizedBox(height: 8),
              const Text('Selecione o modo do dispositivo',
                  style: TextStyle(color: Colors.white54, fontSize: 14)),
              const Spacer(flex: 2),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: _BotaoModo(
                  icone: Icons.cell_tower,
                  titulo: 'BASE',
                  subtitulo:
                      'Estacao de referencia fixa\nTransmite correcoes RTCM via LoRa',
                  cor: Colors.blue.shade700,
                  onTap: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const BaseHomePage()),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: _BotaoModo(
                  icone: Icons.navigation,
                  titulo: 'ROVER',
                  subtitulo:
                      'Receptor movel de alta precisao\nRecebe correcoes RTK via LoRa',
                  cor: Colors.green.shade700,
                  onTap: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const RoverHomePage()),
                  ),
                ),
              ),
              const Spacer(flex: 2),
              const Text('Heltec WiFi LoRa 32 V3 + LC29H',
                  style: TextStyle(color: Colors.white24, fontSize: 11)),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _BotaoModo extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String subtitulo;
  final Color cor;
  final VoidCallback onTap;

  const _BotaoModo({
    required this.icone,
    required this.titulo,
    required this.subtitulo,
    required this.cor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cor.withValues(alpha: 0.6), width: 1.5),
          ),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cor.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(icone, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo,
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 2)),
                  const SizedBox(height: 4),
                  Text(subtitulo,
                      style:
                          const TextStyle(fontSize: 12, color: Colors.white60)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: cor, size: 16),
          ]),
        ),
      ),
    );
  }
}
