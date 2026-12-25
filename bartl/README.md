# ebusd für Bartl WP Eco 6 LI-C/HG (TEM, Geräte-ID 21481)

- `config/` fertige CSV-Dateien für ebusd, erzeugt aus `src/tem/15.22090.tsp`
- `mqtt-hassio.cfg` MQTT-Discovery für Home Assistant mit fester Nachrichtenliste
- `docker-compose.example.yaml` Vorlage für den Container
- `check_codes.py` prüft die Zuordnung an der laufenden Anlage
- `update-config.sh` erzeugt `config/` neu. Das übernimmt auf GitHub der Workflow `build-bartl.yml` nach jeder Änderung in `src/`

**Stand:** in ebusd 26.1 geladen und mit simuliertem Gerät geprüft, noch nicht an der Anlage.

## Grundlage

Die Quelle baut auf [PR #630](https://github.com/john30/ebusd-configuration/pull/630) von rellla auf. Dort wird jeder Wert
direkt über den Display-Code gelesen, nicht über die Position im Menü. Eigene Ergänzungen:

- Status Wärmepumpe: 10 Abtausperrzeit, 13 Abtauen 2, 14 Abtauen 3, 28 Minimale Auszeit
- "Energie Reduktion" statt "Zwangsdrosselung"
- 00-017 Anlagenrücklauf und 21-000 Vorlauf Energiemessung (beide Namen vermutet)

Der Branch `tem-21481` enthält nur diese Quelländerungen und eignet sich als Beitrag zum PR.
Die Quelldatei heißt nach der Geräte-ID des PR-Autors (22090), `config/tem/15.21481.csv` ist dieselbe Definition unter der eigenen ID.

## Vor dem Umstieg

1. Alte Konfiguration und Container-Einstellungen sichern.
2. Geräte-ID prüfen: `docker exec ebusd ebusctl scan result`. Nur bei `ID=21481` wird die Datei geladen.
3. Die Nachrichten heißen neu (Thema `ebusd/15/...`). Verlauf, Dashboards und Automationen hängen an den alten Entitäten.

Schreibbefehle sind nicht als Home-Assistant-Entitäten freigegeben (`filter-direction = r|u`).

## Zuordnung prüfen

    python3 check_codes.py <ebusd-Host>

Vergleicht den Display-Code jeder Antwort mit der Konfiguration und liest nur.

## Am Display prüfen

| Code | Offene Frage |
|---|---|
| 00-017, 21-000 | Wie heißen die Werte? |
| 02-040, 02-041 | Gemeldet werden 0 kW im Heizbetrieb und -100 kW. Zeigt das Display dasselbe? |
| 02-053 | Heißt Status 10 "Abtausperrzeit"? |
