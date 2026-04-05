import 'package:flutter/material.dart';
import '../../services/ble_service.dart';
import '../../widgets/shared_widgets.dart';

class BaseConfigScreen extends StatefulWidget {
  final Map<String, dynamic> status;
  final bool conectado;
  final BleService ble;

  const BaseConfigScreen({
    super.key,
    required this.status,
    required this.conectado,
    required this.ble,
  });

  @override
  State<BaseConfigScreen> createState() => _BaseConfigScreenState();
}

class _BaseConfigScreenState extends State<BaseConfigScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _ctrlSvinDur;
  late TextEditingController _ctrlSvinAcc;
  late TextEditingController _ctrlLoraFreq;
  bool _rtcmMode = false;
  bool _rtcmARP = true;
  bool _rtcmEph = true;
  bool _configLido = false;
  bool _sincronizado = false;

  @override
  void initState() {
    super.initState();
    _ctrlSvinDur = TextEditingController(text: "3600");
    _ctrlSvinAcc = TextEditingController(text: "15.0");
    _ctrlLoraFreq = TextEditingController(text: "915000000");
  }

  @override
  void didUpdateWidget(covariant BaseConfigScreen old) {
    super.didUpdateWidget(old);
    if (!_sincronizado && widget.status.isNotEmpty) {
      if (widget.status.containsKey("cfgSvinDur")) {
        _ctrlSvinDur.text = widget.status["cfgSvinDur"].toString();
      }
      if (widget.status.containsKey("cfgSvinAcc")) {
        _ctrlSvinAcc.text = widget.status["cfgSvinAcc"].toString();
      }
      if (widget.status.containsKey("cfgLoraFreq")) {
        _ctrlLoraFreq.text = widget.status["cfgLoraFreq"].toString();
      }
      if (widget.status.containsKey("cfgRtcmMode")) {
        _rtcmMode = widget.status["cfgRtcmMode"] == 1;
      }
      setState(() {
        _configLido = true;
        _sincronizado = true;
      });
    }
  }

  @override
  void dispose() {
    _ctrlSvinDur.dispose();
    _ctrlSvinAcc.dispose();
    _ctrlLoraFreq.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;
    await widget.ble.enviarConfig({
      "svinMode": 1,
      "svinMinDur": int.parse(_ctrlSvinDur.text),
      "svinAccLimit": double.parse(_ctrlSvinAcc.text),
      "rtcmMode": _rtcmMode ? 1 : 0,
      "rtcmARP": _rtcmARP,
      "rtcmEph": _rtcmEph,
      "loraFreq": int.parse(_ctrlLoraFreq.text),
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Configuracao enviada!"),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_configLido) // ignore: curly_braces_in_flow_control_structures
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: Colors.greenAccent.withValues(alpha: 0.4)),
                ),
                child: const Row(children: [
                  Icon(Icons.download_done,
                      color: Colors.greenAccent, size: 18),
                  SizedBox(width: 8),
                  Text("Configuracao lida do modulo LC29H",
                      style:
                          TextStyle(color: Colors.greenAccent, fontSize: 12)),
                ]),
              ),
            const Text("Survey-In (SVIN)",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _ctrlSvinDur,
              decoration: const InputDecoration(
                labelText: "Amostras minimas (MinDur)",
                border: OutlineInputBorder(),
                helperText: "Ex: 3600 (recomendado)",
              ),
              keyboardType: TextInputType.number,
              validator: (v) =>
                  (int.tryParse(v ?? "") == null) ? "Invalido" : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ctrlSvinAcc,
              decoration: const InputDecoration(
                labelText: "Limite de precisao (metros)",
                border: OutlineInputBorder(),
                helperText: "15m = rapido | 5m = lento",
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: (v) =>
                  (double.tryParse(v ?? "") == null) ? "Invalido" : null,
            ),
            const SizedBox(height: 20),
            const Text("LoRa",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _ctrlLoraFreq,
              decoration: const InputDecoration(
                labelText: "Frequencia (Hz)",
                border: OutlineInputBorder(),
                helperText: "915000000 = BR | 868000000 = EU",
              ),
              keyboardType: TextInputType.number,
              validator: (v) =>
                  (int.tryParse(v ?? "") == null) ? "Invalido" : null,
            ),
            const SizedBox(height: 20),
            const Text("RTCM",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            RtcmToggle("Modo MSM7 — alta precisao (MSM4 se desligado)",
                _rtcmMode, (v) => setState(() => _rtcmMode = v)),
            RtcmToggle("Mensagem 1005 — Posicao da base (ARP)", _rtcmARP,
                (v) => setState(() => _rtcmARP = v)),
            RtcmToggle("Efemerides (1019/1020/1042/1044/1046)", _rtcmEph,
                (v) => setState(() => _rtcmEph = v)),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: widget.conectado ? _enviar : null,
              icon: const Icon(Icons.send),
              label: const Text("Enviar Configuracao para a Base"),
            ),
            if (!widget
                .conectado) // ignore: curly_braces_in_flow_control_structures
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  "Conecte-se via BLE para enviar a configuracao.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.orange),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
