import 'package:flutter/material.dart';
import '../../services/ble_service.dart';
import '../selecao_screen.dart';
import 'base_status_screen.dart';
import 'base_mapa_screen.dart';
import 'base_config_screen.dart';
import 'base_satelites_screen.dart';
import 'base_log_screen.dart';

class BaseHomePage extends StatefulWidget {
  const BaseHomePage({super.key});

  @override
  State<BaseHomePage> createState() => _BaseHomePageState();
}

class _BaseHomePageState extends State<BaseHomePage> {
  // Cada instância cria seu próprio BleService — zero compartilhamento
  late final BleService _ble;

  int _tabIndex = 0;
  bool _conectado = false;
  bool _escaneando = false;

  late Map<String, dynamic> _status;
  late List<Map<String, dynamic>> _snrData;
  late List<String> _logs;
  late Set<int> _abasVisitadas;

  @override
  void initState() {
    super.initState();
    // Inicializa tudo do zero — isolamento total
    _ble = BleService();
    _status = {};
    _snrData = [];
    _logs = [];
    _abasVisitadas = {0};

    _ble.pedirPermissoes();

    _ble.onConnectionChanged = (c) {
      if (!mounted) return;
      setState(() {
        _conectado = c;
        if (c) {
          _logs.clear();
          _status = {};
          _snrData = [];
          _logs.add('[${_ts()}] === Conectado a BASE-RTK ===');
        } else {
          _logs.add('[${_ts()}] === Desconectado ===');
        }
      });
    };

    _ble.onStatusReceived = (map) {
      if (!mounted) return;
      setState(() => _status = map);
    };

    _ble.onSnrReceived = (list) {
      if (!mounted) return;
      if (_tabIndex == 3 || _snrData.isEmpty) {
        setState(() => _snrData = list);
      } else {
        _snrData = list;
      }
    };

    _ble.onLogReceived = (log) {
      if (!mounted) return;
      setState(() {
        _logs.add('[${_ts()}] $log');
        if (_logs.length > 300) _logs.removeAt(0);
      });
    };

    _ble.onEstadoChanged = (estado, msg) {
      if (!mounted) return;
      setState(() {
        _escaneando =
            estado == BleEstado.escaneando || estado == BleEstado.conectando;
      });
    };
  }

  @override
  void dispose() {
    _ble.dispose();
    super.dispose();
  }

  String _ts() {
    final t = DateTime.now();
    return '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}:'
        '${t.second.toString().padLeft(2, '0')}';
  }

  Future<void> _escanear() async {
    setState(() => _escaneando = true);
    try {
      await _ble.escanear('BASE-RTK');
    } on Exception catch (e) {
      if (!mounted) return;
      final msg = _ble.erroMsg.isNotEmpty ? _ble.erroMsg : e.toString();
      setState(() => _logs.add('[${_ts()}] $msg'));
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor: Colors.orange.shade800,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(label: 'Tentar novamente', onPressed: _escanear),
      ));
    } finally {
      if (mounted) setState(() => _escaneando = false);
    }
  }

  Future<void> _voltarSelecao() async {
    if (_escaneando) setState(() => _escaneando = false);
    if (_ble.conectado) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Desconectando...'),
          duration: Duration(milliseconds: 800),
        ));
      }
      await _ble.desconectar();
      await Future.delayed(const Duration(milliseconds: 600));
    }
    _ble.dispose();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const SelecaoScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    _abasVisitadas.add(_tabIndex);

    return Scaffold(
      appBar: AppBar(
        title: const Text('BASE RTK'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.swap_horiz),
          tooltip: 'Trocar modo',
          onPressed: _voltarSelecao,
        ),
        actions: [
          _conectado
              ? IconButton(
                  icon: const Icon(Icons.bluetooth_connected,
                      color: Colors.greenAccent),
                  onPressed: _ble.desconectar,
                  tooltip: 'Desconectar',
                )
              : IconButton(
                  icon: _escaneando
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.bluetooth_searching),
                  onPressed: _escaneando ? null : _escanear,
                  tooltip: _escaneando ? 'Buscando...' : 'Conectar a BASE-RTK',
                ),
        ],
      ),
      body: Stack(children: [
        if (_abasVisitadas.contains(0))
          Offstage(
            offstage: _tabIndex != 0,
            child: BaseStatusScreen(
              status: _status,
              conectado: _conectado,
              escaneando: _escaneando,
              onEscanear: _escanear,
              ble: _ble,
            ),
          ),
        if (_abasVisitadas.contains(1))
          Offstage(
            offstage: _tabIndex != 1,
            child: BaseMapaScreen(status: _status),
          ),
        if (_abasVisitadas.contains(2))
          Offstage(
            offstage: _tabIndex != 2,
            child: BaseConfigScreen(
              status: _status,
              conectado: _conectado,
              ble: _ble,
            ),
          ),
        if (_abasVisitadas.contains(3))
          Offstage(
            offstage: _tabIndex != 3,
            child: SatelitesScreen(snrData: _snrData),
          ),
        if (_abasVisitadas.contains(4))
          Offstage(
            offstage: _tabIndex != 4,
            child: LogScreen(
              logs: _logs,
              onLimpar: () => setState(() => _logs.clear()),
            ),
          ),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() {
          _tabIndex = i;
          _abasVisitadas.add(i);
        }),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Status'),
          NavigationDestination(icon: Icon(Icons.map), label: 'Mapa'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Config'),
          NavigationDestination(
              icon: Icon(Icons.satellite_alt), label: 'Satelites'),
          NavigationDestination(icon: Icon(Icons.terminal), label: 'Log'),
        ],
      ),
    );
  }
}
