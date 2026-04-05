import 'package:flutter/material.dart';

class LogScreen extends StatefulWidget {
  final List<String> logs;
  final void Function() onLimpar;

  const LogScreen({
    super.key,
    required this.logs,
    required this.onLimpar,
  });

  @override
  State<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> {
  final ScrollController _scroll = ScrollController();

  @override
  void didUpdateWidget(covariant LogScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.logs.length != oldWidget.logs.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(
            _scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              Text("${widget.logs.length} linhas",
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const Spacer(),
              TextButton.icon(
                onPressed: widget.onLimpar,
                icon: const Icon(Icons.delete_outline, size: 16),
                label: const Text("Limpar"),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            itemCount: widget.logs.length,
            itemBuilder: (_, i) {
              final log = widget.logs[i];
              Color color = Colors.white70;
              if (log.contains("ACK OK")) color = Colors.greenAccent;
              if (log.contains("NACK")) color = Colors.redAccent;
              if (log.contains("[TX]")) color = Colors.lightBlueAccent;
              if (log.contains("[LORA]")) color = Colors.purpleAccent;
              if (log.contains("[BASE]")) color = Colors.orangeAccent;
              if (log.contains("[ROVER]")) color = Colors.tealAccent;
              if (log.contains("SVIN concluido")) color = Colors.greenAccent;
              if (log.contains("RTK FIXED")) color = Colors.greenAccent;
              return Text(
                log,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  color: color,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
