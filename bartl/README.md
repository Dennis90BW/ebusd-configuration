# ebusd für Bartl WP Eco 6 LI-C/HG (TEM, Geräte-ID 21481)

- `config/` fertige CSV-Dateien für ebusd, erzeugt aus `src/tem/15.21481.tsp`
- `mqtt-hassio.cfg` MQTT-Discovery für Home Assistant mit fester Nachrichtenliste
- `docker-compose.example.yaml` Vorlage für den Container
- `update-config.sh` erzeugt `config/` nach Änderungen an den `.tsp`-Dateien neu

**Stand:** in ebusd 26.1 geladen und mit simuliertem Scan geprüft, noch nicht an der Anlage.

## Vor dem Umstieg

1. Alte Konfiguration und Container-Einstellungen sichern.
2. Geräte-ID prüfen: `docker exec ebusd ebusctl scan result`. Nur bei `ID=21481` passt die Datei.
3. Die Nachrichten heißen neu. In Home Assistant entstehen dadurch neue Entitäten; Verlauf, Dashboards und
   Automationen hängen an den alten.

Schreibbefehle sind nicht als Home-Assistant-Entitäten freigegeben (`filter-direction = r|u`).

## Am Display prüfen

| Nachricht | Code | Offene Frage |
|---|---|---|
| `EhpEvaporatorTemp` | 00-074 | Verdampfertemperatur statt Heissgas (00-072) |
| `GlobalHotGasTemp` | 00-072 | Zeigt es wirklich Heissgas oder auch den Verdampfer? |
| `HmHwSystemFlowSolltemp` | 01-097 | Eine Nachkommastelle richtig? |
| `EhpLowPressureErrorDelay15037` | 15-037 | Alte Datei teilte durch 2, die neue nicht |
| `HwcChargingTimeMax`, `HwcRechargingTimeMax` | 05-081, 05-082 | In der Quelle als "Prüfen!" markiert |
| `HcApplicationType` | 07-076 | 1 = Pumpenkreis ohne Kühlung |
