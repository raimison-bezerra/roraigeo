# RoraiGeo App

Aplicativo Android para o sistema RTK GNSS de baixo custo **RoraiGeo**. Controla a estação base e o rover via BLE, exibe posição em tempo real, coleta pontos com precisão centimétrica e gerencia projetos de levantamento.

---

## Screenshots

| Seleção | Base Fixed | Rover Fixed | Projetos |
|---|---|---|---|
| Tela inicial com Base/Rover | ECEF + LoRa TX stats | RTK Fixed + distância base | Lista com exportação |

---

## Funcionalidades

### Estação Base
- Monitoramento do Survey-In (SVIN) com barra de progresso e EPE_H em tempo real
- Ativação do modo Fixed com coordenadas ECEF
- Estatísticas de transmissão LoRa (msgs enviadas, bytes, EPE)
- Mapa com posição da base (OpenStreetMap)
- Configuração de AccLimit e MinDur do SVIN
- Gráfico SNR por satélite
- Log em tempo real com cores por tipo de mensagem

### Rover
- Status RTK com badge colorido: GPS / RTK FLOAT / RTK FIXED
- Posição em tempo real com 7 casas decimais
- Distância até a base calculada via parser RTCM 1005
- Coleta de pontos com 8 categorias e qualidade do fix registrada
- Mapa com trajeto adaptativo por qualidade (Fixed=verde, Float=laranja)
- Projetos com persistência local e exportação
- Satélites e gráfico SNR

### Projetos
- Salva sessões de coleta com nome e descrição
- Exporta em **CSV**, **GPX**, **KML** e **SHP (WKT)**
- Compartilha via share sheet do Android (WhatsApp, Drive, Gmail, etc.)

---

## Tecnologias

| Pacote | Versão | Uso |
|---|---|---|
| `flutter_blue_plus` | ^1.32.12 | Comunicação BLE com Base e Rover |
| `flutter_map` | ^7.0.2 | Mapa OpenStreetMap |
| `latlong2` | ^0.9.1 | Cálculo de distâncias |
| `fl_chart` | ^0.68.0 | Gráfico SNR satélites |
| `path_provider` | ^2.1.2 | Armazenamento local de projetos |
| `share_plus` | ^9.0.0 | Compartilhamento de arquivos exportados |

---

## Estrutura do projeto

```
lib/
├── main.dart
├── models/
│   ├── ponto_coletado.dart     # Modelo de ponto com serialização JSON
│   └── projeto.dart            # Modelo de projeto + exportações
├── services/
│   ├── ble_service.dart        # BLE robusto com retry e reconexão
│   └── projeto_service.dart    # Persistência e exportação de projetos
└── screens/
    ├── selecao_screen.dart     # Tela inicial Base/Rover + botão Sobre
    ├── sobre_screen.dart       # Informações do sistema e hardware
    ├── base/
    │   ├── base_home.dart      # 5 abas: Status/Mapa/Config/Satélites/Log
    │   ├── base_status_screen.dart
    │   ├── base_mapa_screen.dart
    │   ├── base_config_screen.dart
    │   ├── base_satelites_screen.dart
    │   └── base_log_screen.dart
    ├── rover/
    │   ├── rover_home.dart     # 6 abas: Status/Mapa/Pontos/Projetos/Satélites/Log
    │   ├── rover_status_screen.dart
    │   ├── rover_mapa_screen.dart
    │   ├── rover_pontos_screen.dart
    │   ├── rover_satelites_screen.dart
    │   └── rover_log_screen.dart
    └── projetos/
        └── projetos_screen.dart
```

---

## Instalação

### Pré-requisitos

- Flutter SDK `>=3.0.0`
- Android SDK (API 21+)
- Dispositivo Android com BLE 5.0

### Passos

```bash
# Clone o repositório
git clone https://github.com/seu-usuario/roraigeo-app.git
cd roraigeo-app

# Instale as dependências
flutter pub get

# Execute em modo debug
flutter run

# Gere o APK de release
flutter build apk --release
```

### Permissões Android

O app requer as seguintes permissões (já declaradas no `AndroidManifest.xml`):

```xml
<uses-permission android:name="android.permission.BLUETOOTH_SCAN" />
<uses-permission android:name="android.permission.BLUETOOTH_CONNECT" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
```

---

## UUIDs BLE

O app conecta automaticamente aos dispositivos `BASE-RTK` e `ROVER-RTK` usando os UUIDs:

| Característica | UUID |
|---|---|
| Service | `12345678-1234-1234-1234-123456789abc` |
| Config (write) | `12345678-1234-1234-1234-123456789001` |
| Status (notify) | `12345678-1234-1234-1234-123456789002` |
| Log (notify) | `12345678-1234-1234-1234-123456789003` |

---

## Formatos de exportação

| Formato | Extensão | Compatível com |
|---|---|---|
| CSV | `.csv` | Excel, QGIS, LibreOffice |
| GPX | `.gpx` | Garmin, OsmAnd, qualquer receptor GPS |
| KML | `.kml` | Google Earth, Google My Maps |
| SHP (WKT) | `.csv` | QGIS via importação CSV+WKT |

---

## Hardware compatível

Este app foi desenvolvido e testado exclusivamente com:

- **Base:** Heltec WiFi LoRa 32 V3 + Quectel LC29H (BS)
- **Rover:** Heltec WiFi LoRa 32 V3 + Quectel LC29H (DA)
- **Link:** LoRa 915 MHz — faixa ISM Brasil

---

## Resultados

- RTK Fixed comprovado em campo em Boa Vista/RR
- Precisão centimétrica (<2cm) com 28–36 satélites visíveis
- Distância até a base calculada via parser RTCM 1005 (ECEF → WGS84)
- Exportação e compartilhamento validados com QGIS e Google Earth

---

## Licença

---

## Licença

**Creative Commons Atribuição-NãoComercial 4.0 Internacional (CC BY-NC 4.0)**

Copyright © 2026 Raimison Bezerra de Almeida — Boa Vista, Roraima, Brasil.

Você pode:
- ✅ Compartilhar — copiar e redistribuir em qualquer formato
- ✅ Adaptar — remixar, transformar e criar a partir do material

Desde que:
- 📌 **Atribuição** — deve dar crédito ao autor original (Raimison Bezerra de Almeida)
- 🚫 **NãoComercial** — não pode usar para fins comerciais sem autorização prévia

Para uso comercial, entre em contato com o autor.

[![CC BY-NC 4.0](https://licensebuttons.net/l/by-nc/4.0/88x31.png)](https://creativecommons.org/licenses/by-nc/4.0/deed.pt_BR)

> Este projeto foi desenvolvido como Trabalho de Conclusão de Curso (TCC).  
> Uma versão comercial aprimorada está em desenvolvimento separado.---

## Autor

**Raimison Bezerra de Almeida**  
Boa Vista, Roraima — Brasil  
Ano: 2026

> Projeto desenvolvido como TCC — Sistema RTK GNSS de baixo custo para regiões remotas.