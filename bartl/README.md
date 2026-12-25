# ebusd für Bartl WP Eco 6 LI-C/HG (TEM, Geräte-ID 21481)

- `config/` fertige CSV-Dateien für ebusd, erzeugt aus `src/tem/15.21481.tsp`
- `mqtt-hassio.cfg` MQTT-Discovery für Home Assistant mit fester Nachrichtenliste
- `docker-compose.example.yaml` Vorlage für den Container
- `check_codes.py` prüft die Zuordnung an der laufenden Anlage
- `update-config.sh` erzeugt `config/` neu. Das übernimmt auf GitHub der Workflow `build-bartl.yml` nach jeder Änderung in `src/`

**Stand:** in ebusd 26.1 geladen und mit simuliertem Scan geprüft, noch nicht an der Anlage.

## Vor dem Umstieg

1. Alte Konfiguration und Container-Einstellungen sichern.
2. Geräte-ID prüfen: `docker exec ebusd ebusctl scan result`. Nur bei `ID=21481` passt die Datei.
3. Die Nachrichten heißen neu. In Home Assistant entstehen dadurch neue Entitäten; Verlauf, Dashboards und
   Automationen hängen an den alten.

Schreibbefehle sind nicht als Home-Assistant-Entitäten freigegeben (`filter-direction = r|u`).

## Zuordnung automatisch prüfen

Die Regelung schickt in den meisten Antworten den Display-Code mit (Feld `tem_p`, z. B. `00-074`). Nach dem Umstieg:

    python3 check_codes.py <ebusd-Host> 8888

Das Skript liest nur und listet jede Nachricht, deren Code nicht zur Konfiguration passt.

## An der Anlage bestätigt (25.12.2026, Zugangslevel "User Level")

Alte und bisherige Fassung hatten mehrere Listenplätze falsch. Die Codes unten hat die Regelung selbst gemeldet.

| ID | Vorher | Richtig |
|---|---|---|
| `7a810010` | 01-097 | 00-017, vermutlich Anlagenrücklauf |
| `7a820010` | 00-107 | 01-097 |
| `7a830010` | 01-107 | 00-107 Anlagetemperatur |
| `7a840010` | 02-040 | 01-107 Anlagetemperatur Sollwert |
| `7a850010` | 02-041 | 02-040 Heizleistung Heizbetrieb |
| `7a860010` | 02-054 | 02-041 Heizleistung Warmwasser |
| `7d850002` | 00-072 | 00-074 Verdampfer |
| `7d8b0002` | 21-004 | 21-000, Bedeutung offen |
| `78820000` | 00-007 | 00-004 Warmwasser |
| `78870000` | 00-107 | 00-074 Verdampfer |

Im Kommentar mit "Platz aus dem Wert erschlossen" oder "Platz vermutet" markierte Nachrichten prüft `check_codes.py`.

## Am Display prüfen

| Code | Offene Frage |
|---|---|
| 00-017 | Wie heißt der Wert? |
| 21-000 | Wie heißt der Wert? |
| 02-040, 02-041 | Leistung: gemeldet werden 0 kW im Heizbetrieb und -100 kW |
| 15-037 | Alte Datei teilte durch 2, die neue nicht |
| 05-081, 05-082 | In der Quelle als "Prüfen!" markiert |
