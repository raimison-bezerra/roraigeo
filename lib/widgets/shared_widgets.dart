import 'package:flutter/material.dart';

// ── Card com titulo, icone e lista de linhas ──────────────────
class CardSecao extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String titulo;
  final List<Widget> linhas;

  const CardSecao({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.titulo,
    required this.linhas,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, color: iconColor, size: 18),
              const SizedBox(width: 8),
              Text(titulo,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.bold)),
            ]),
            const Divider(height: 16),
            ...linhas,
          ],
        ),
      ),
    );
  }
}

// ── Linha label/valor ─────────────────────────────────────────
class StatusRow extends StatelessWidget {
  final String label;
  final String value;

  const StatusRow(this.label, this.value, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// ── Card simples com icone ────────────────────────────────────
class CardIcone extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  const CardIcone({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: iconColor, size: 32),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
      ),
    );
  }
}

// ── Chip de info (icone + texto) ──────────────────────────────
class InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const InfoChip(this.icon, this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, size: 13, color: Colors.grey),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontSize: 11, color: Colors.white70)),
    ]);
  }
}

// ── Toggle RTCM ───────────────────────────────────────────────
class RtcmToggle extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const RtcmToggle(this.label, this.value, this.onChanged, {super.key});

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(label, style: const TextStyle(fontSize: 13)),
      value: value,
      onChanged: onChanged,
      dense: true,
      contentPadding: EdgeInsets.zero,
    );
  }
}

// ── Marcador da base no mapa ──────────────────────────────────
class MarcadorBase extends StatelessWidget {
  const MarcadorBase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.blue.shade700,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: const [
              BoxShadow(color: Colors.black45, blurRadius: 6, spreadRadius: 1),
            ],
          ),
          child: const Icon(Icons.cell_tower, color: Colors.white, size: 20),
        ),
        Container(width: 2, height: 8, color: Colors.blue),
      ],
    );
  }
}

// ── Marcador do rover no mapa ─────────────────────────────────
class MarcadorRover extends StatelessWidget {
  final Color cor;
  const MarcadorRover({super.key, required this.cor});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: cor.withValues(alpha: 0.9),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const [
              BoxShadow(color: Colors.black45, blurRadius: 6),
            ],
          ),
          child: const Icon(Icons.navigation, color: Colors.white, size: 18),
        ),
        Container(width: 2, height: 8, color: Colors.green),
      ],
    );
  }
}
