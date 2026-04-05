import 'dart:async';
import 'dart:convert';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

const String kServiceUuid = "12345678-1234-1234-1234-123456789abc";
const String kCharConfigUuid = "12345678-1234-1234-1234-123456789001";
const String kCharStatusUuid = "12345678-1234-1234-1234-123456789002";
const String kCharLogUuid = "12345678-1234-1234-1234-123456789003";

enum BleEstado { desconectado, escaneando, conectando, conectado, erro }

class BleService {
  // Estado publico
  BleEstado estado = BleEstado.desconectado;
  String erroMsg = "";

  // Callbacks
  void Function(bool conectado)? onConnectionChanged;
  void Function(Map<String, dynamic> map)? onStatusReceived;
  void Function(List<Map<String, dynamic>> snr)? onSnrReceived;
  void Function(String log)? onLogReceived;
  void Function(BleEstado estado, String msg)? onEstadoChanged;

  // Privado
  BluetoothDevice? _device;
  BluetoothCharacteristic? _charConfig;
  BluetoothCharacteristic? _charStatus;
  BluetoothCharacteristic? _charLog;

  StreamSubscription? _subScan;
  StreamSubscription? _subConexao;
  StreamSubscription? _subStatus;
  StreamSubscription? _subLog;

  bool _cancelado = false;
  bool _reconectando = false;
  Timer? _timerReconexao;

  bool get conectado => _device != null && (_device?.isConnected ?? false);

  // Permissoes
  Future<bool> pedirPermissoes() async {
    final r = await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.bluetoothAdvertise,
      Permission.location,
    ].request();
    return r.values.every(
        (s) => s == PermissionStatus.granted || s == PermissionStatus.limited);
  }

  // Escanear
  Future<void> escanear(String nomeAlvo) async {
    _cancelado = false;
    _setEstado(BleEstado.escaneando, "Buscando $nomeAlvo...");

    await FlutterBluePlus.stopScan();
    await Future.delayed(const Duration(milliseconds: 500));

    final adapterState = await FlutterBluePlus.adapterState.first;
    if (adapterState != BluetoothAdapterState.on) {
      _setEstado(BleEstado.erro, "Bluetooth desligado");
      return;
    }

    // Filtra por nome desde o inicio — evita resultados em cache de outros dispositivos
    await FlutterBluePlus.startScan(
      timeout: const Duration(seconds: 20),
      androidUsesFineLocation: true,
      withNames: [nomeAlvo], // filtra APENAS o dispositivo alvo
    );

    bool achou = false;
    _subScan?.cancel();
    _subScan = FlutterBluePlus.onScanResults.listen((results) async {
      if (achou || _cancelado) return;
      for (final r in results) {
        final nome = r.device.platformName;

        // Verificação estrita: nome EXATO + RSSI minimo (-90dBm)
        // RSSI muito baixo = dispositivo em cache, nao presente fisicamente
        final nomeOk = nome == nomeAlvo;
        final rssiOk = r.rssi > -95; // dispositivo deve estar presente
        final uuids = r.advertisementData.serviceUuids
            .map((u) => u.toString().toLowerCase())
            .toList();
        final uuidOk = uuids.any((u) => u.contains("123456789abc"));

        if (nomeOk && rssiOk && uuidOk) {
          achou = true;
          await FlutterBluePlus.stopScan();
          _subScan?.cancel();
          _log("[BLE] Encontrado $nomeAlvo RSSI:${r.rssi}dBm");
          await _conectar(r.device);
          return;
        } else if (nomeOk && !rssiOk) {
          _log(
              "[BLE] $nomeAlvo encontrado em cache (RSSI:${r.rssi}dBm) — aguardando sinal real...");
        }
      }
    });

    FlutterBluePlus.cancelWhenScanComplete(_subScan!);

    await FlutterBluePlus.isScanning
        .where((s) => !s)
        .first
        .timeout(const Duration(seconds: 22), onTimeout: () => false);

    if (!conectado && !_cancelado && !achou) {
      _setEstado(BleEstado.erro,
          "$nomeAlvo nao encontrado — verifique se esta ligado");
    }
  }

  // Conectar com retry
  Future<void> _conectar(BluetoothDevice dev) async {
    if (_cancelado) return;
    _setEstado(BleEstado.conectando, "Conectando a ${dev.platformName}...");

    const max = 4;
    for (int i = 1; i <= max; i++) {
      if (_cancelado) return;
      try {
        _log("[BLE] Tentativa $i/$max...");

        if (dev.isConnected) {
          await dev.disconnect();
          await Future.delayed(const Duration(milliseconds: 600));
        }

        await dev.connect(
          timeout: const Duration(seconds: 12),
          autoConnect: false,
        );

        await Future.delayed(const Duration(milliseconds: 600));
        await _configurarServicos(dev);
        return;
      } catch (e) {
        _log("[BLE] Tentativa $i falhou: ${_traduzir(e.toString())}");
        if (i < max) {
          final wait = i * 2;
          _log("[BLE] Aguardando ${wait}s...");
          await Future.delayed(Duration(seconds: wait));
        } else {
          _setEstado(BleEstado.erro, "Falha apos $max tentativas");
          onConnectionChanged?.call(false);
        }
      }
    }
  }

  // Configurar servicos apos conexao
  Future<void> _configurarServicos(BluetoothDevice dev) async {
    _device = dev;

    // discoverServices com retry
    List<BluetoothService> services = [];
    for (int i = 0; i < 3; i++) {
      try {
        services = await dev.discoverServices();
        if (services.isNotEmpty) break;
      } catch (_) {}
      await Future.delayed(const Duration(milliseconds: 800));
    }

    _charConfig = null;
    _charStatus = null;
    _charLog = null;

    for (final svc in services) {
      if (svc.uuid.toString().toLowerCase().contains("123456789abc")) {
        for (final c in svc.characteristics) {
          final uuid = c.uuid.toString().toLowerCase();
          if (uuid.contains("123456789001")) _charConfig = c;
          if (uuid.contains("123456789002")) _charStatus = c;
          if (uuid.contains("123456789003")) _charLog = c;
        }
      }
    }

    if (_charStatus == null) {
      throw Exception("Servico RTK nao encontrado");
    }

    await _inscreverNotificacoes();

    // Monitor de desconexao com reconexao automatica
    _subConexao?.cancel();
    _subConexao = dev.connectionState.listen((state) async {
      if (state == BluetoothConnectionState.disconnected && !_cancelado) {
        _setEstado(BleEstado.desconectado, "Conexao perdida");
        onConnectionChanged?.call(false);
        _limparNotificacoes();

        if (!_reconectando) {
          _reconectando = true;
          _log("[BLE] Reconectando em 3s...");
          _timerReconexao?.cancel();
          _timerReconexao = Timer(const Duration(seconds: 3), () async {
            _reconectando = false;
            if (!_cancelado && !conectado) {
              await _conectar(dev);
            }
          });
        }
      }
    });

    _setEstado(BleEstado.conectado, "Conectado");
    onConnectionChanged?.call(true);
    _log("[BLE] Conectado e servicos configurados!");
  }

  // Inscrever notificacoes
  Future<void> _inscreverNotificacoes() async {
    if (_charStatus != null) {
      try {
        await _charStatus!.setNotifyValue(true);
        _subStatus?.cancel();
        _subStatus = _charStatus!.onValueReceived.listen((val) {
          try {
            final map = jsonDecode(utf8.decode(val)) as Map<String, dynamic>;
            if (map.containsKey('snr')) {
              final list = (map['snr'] as List)
                  .map((e) => e as Map<String, dynamic>)
                  .toList()
                ..sort(
                    (a, b) => (a['id'] as String).compareTo(b['id'] as String));
              onSnrReceived?.call(list);
            } else {
              onStatusReceived?.call(map);
            }
          } catch (_) {}
        });
      } catch (e) {
        _log("[BLE] Erro ao inscrever status: $e");
      }
    }

    if (_charLog != null) {
      try {
        await _charLog!.setNotifyValue(true);
        _subLog?.cancel();
        _subLog = _charLog!.onValueReceived.listen((val) {
          try {
            onLogReceived?.call(utf8.decode(val));
          } catch (_) {}
        });
      } catch (e) {
        _log("[BLE] Erro ao inscrever log: $e");
      }
    }
  }

  // Enviar
  Future<void> enviarConfig(Map<String, dynamic> config) async {
    await _enviar(jsonEncode(config));
  }

  Future<void> enviarComando(String json) async {
    await _enviar(json);
  }

  Future<void> _enviar(String dados) async {
    if (_charConfig == null || !conectado) return;
    try {
      await _charConfig!.write(utf8.encode(dados), withoutResponse: true);
    } catch (e) {
      _log("[BLE] Erro ao enviar: $e");
    }
  }

  // Desconectar manualmente
  Future<void> desconectar() async {
    _cancelado = true;
    _timerReconexao?.cancel();
    _subConexao?.cancel();
    _limparNotificacoes();
    try {
      await _device?.disconnect();
    } catch (_) {}
    _device = null;
    _setEstado(BleEstado.desconectado, "Desconectado");
    onConnectionChanged?.call(false);
  }

  void _limparNotificacoes() {
    _subStatus?.cancel();
    _subStatus = null;
    _subLog?.cancel();
    _subLog = null;
  }

  void dispose() {
    _cancelado = true;
    _timerReconexao?.cancel();
    _subScan?.cancel();
    _subConexao?.cancel();
    _limparNotificacoes();
    onConnectionChanged = null;
    onStatusReceived = null;
    onSnrReceived = null;
    onLogReceived = null;
    onEstadoChanged = null;
  }

  void _log(String msg) => onLogReceived?.call(msg);

  void _setEstado(BleEstado s, String msg) {
    estado = s;
    erroMsg = msg;
    onEstadoChanged?.call(s, msg);
    onLogReceived?.call(msg);
  }

  String _traduzir(String e) {
    if (e.contains('62') || e.contains('CONNECTION_FAILED')) {
      return "Falha de conexao (aproxime o dispositivo)";
    }
    if (e.contains('133')) {
      return "Dispositivo nao respondeu";
    }
    if (e.contains('timeout')) {
      return "Timeout";
    }
    if (e.contains('already connected')) {
      return "Ja conectado";
    }
    return e.length > 80 ? "${e.substring(0, 80)}..." : e;
  }
}
