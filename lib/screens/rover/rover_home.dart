import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../../services/ble_service.dart';
import '../../models/ponto_coletado.dart';
import '../selecao_screen.dart';
import 'rover_status_screen.dart';
import 'rover_mapa_screen.dart';
import 'rover_pontos_screen.dart';
import '../projetos/projetos_screen.dart';
import '../base/base_satelites_screen.dart';
import '../base/base_log_screen.dart';

class RoverHomePage extends StatefulWidget {
  const RoverHomePage({super.key});

  @override
  State<RoverHomePage> createState() => _RoverHomePageState();
}

class _RoverHomePageState extends State<RoverHomePage> {
  // Cada instância cria seu próprio BleService — zero compartilhamento
  late final BleService _ble;

  int _tabIndex = 0;
  bool _conectado = false;
  bool _escaneando = false;

  late Map<String, dynamic> _status;
  late List<Map<String, dynamic>> _snrData;
  late List<String> _logs;
  late Set<int> _abasVisitadas;

  // Dados exclusivos do rover
  late List<PontoColetado> _pontos;
  late List<LatLng> _trajeto;
  int _proximoId = 1;
  static const int _maxTrajeto = 500;

  @override
  void initState() {
    super.initState();
    // Inicializa tudo do zero — isolamento total
    _ble = BleService();
    _status = {};
    _snrData = [];
    _logs = [];
    _abasVisitadas = {0};
    _pontos = [];
    _trajeto = [];
    _proximoId = 1;

    _ble.pedirPermissoes();

    _ble.onConnectionChanged = (c) {
      if (!mounted) return;
      setState(() {
        _conectado = c;
        if (c) {
          _logs.clear();
          _status = {};
          _snrData = [];
          _logs.add('[${_ts()}] === Conectado a ROVER-RTK ===');
        } else {
          _logs.add('[${_ts()}] === Desconectado ===');
        }
      });
    };

    _ble.onStatusReceived = (map) {
      if (!mounted) return;
      // Atualiza trajeto
      final lat = double.tryParse(map['lat']?.toString() ?? '0') ?? 0.0;
      final lon = double.tryParse(map['lon']?.toString() ?? '0') ?? 0.0;
      if (lat != 0.0 && lon != 0.0) {
        final pt = LatLng(lat, lon);
        // Filtro adaptativo por qualidade do fix
        // Fixed: 0.000001° (~11cm) | Float: 0.00001° (~1.1m) | GPS: 0.00005° (~5.5m)
        final fix = map['fixQuality']?.toString() ?? '0';
        final limiar = fix == '4'
            ? 0.000001
            : fix == '5'
                ? 0.00002
                : 0.00005;
        if (_trajeto.isEmpty ||
            (_trajeto.last.latitude - lat).abs() > limiar ||
            (_trajeto.last.longitude - lon).abs() > limiar) {
          _trajeto.add(pt);
          if (_trajeto.length > _maxTrajeto) _trajeto.removeAt(0);
        }
      }
      setState(() => _status = map);
    };

    _ble.onSnrReceived = (list) {
      if (!mounted) return;
      if (_tabIndex == 3 || _snrData.isEmpty) {
        // aba Satelites = indice 3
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
      await _ble.escanear('ROVER-RTK');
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

  void _adicionarPonto(PontoColetado p) {
    setState(() {
      _pontos.add(p);
      _proximoId++;
    });
  }

  @override
  Widget build(BuildContext context) {
    _abasVisitadas.add(_tabIndex);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ROVER RTK'),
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
                  tooltip:
                      _escaneando ? 'Buscando...' : 'Conectar ao ROVER-RTK',
                ),
        ],
      ),
      body: Stack(children: [
        if (_abasVisitadas.contains(0))
          Offstage(
            offstage: _tabIndex != 0,
            child: RoverStatusScreen(
              status: _status,
              conectado: _conectado,
              escaneando: _escaneando,
              onEscanear: _escanear,
              proximoId: _proximoId,
              onMarcarPonto: _adicionarPonto,
            ),
          ),
        if (_abasVisitadas.contains(1))
          Offstage(
            offstage: _tabIndex != 1,
            child: RoverMapaScreen(
              status: _status,
              trajeto: _trajeto,
              pontos: _pontos,
              onLimparTrajeto: () => setState(() => _trajeto.clear()),
            ),
          ),
        if (_abasVisitadas.contains(2))
          Offstage(
            offstage: _tabIndex != 2,
            child: RoverPontosScreen(
              pontos: _pontos,
              onRemover: (p) => setState(() => _pontos.remove(p)),
              onLimpar: () => setState(() => _pontos.clear()),
            ),
          ),
        if (_abasVisitadas.contains(3))
          Offstage(
            offstage: _tabIndex != 3,
            child: ProjetosScreen(
              pontosAtivos: _pontos,
              onPontosLimpos: () => setState(() {
                _pontos.clear();
                _trajeto.clear();
                _proximoId = 1;
              }),
            ),
          ),
        if (_abasVisitadas.contains(4))
          Offstage(
            offstage: _tabIndex != 4,
            child: SatelitesScreen(snrData: _snrData),
          ),
        if (_abasVisitadas.contains(5))
          Offstage(
            offstage: _tabIndex != 5,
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
          NavigationDestination(icon: Icon(Icons.list_alt), label: 'Pontos'),
          NavigationDestination(icon: Icon(Icons.folder), label: 'Projetos'),
          NavigationDestination(
              icon: Icon(Icons.satellite_alt), label: 'Satelites'),
          NavigationDestination(icon: Icon(Icons.terminal), label: 'Log'),
        ],
      ),
    );
  }
}
