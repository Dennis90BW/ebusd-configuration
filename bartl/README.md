# ebusd für Bartl WP Eco 6 LI-C/HG (TEM, Geräte-ID 21481)

- `config/` fertige CSV-Dateien für ebusd, erzeugt aus `src/tem/15.22090.tsp`
- `mqtt-hassio.cfg` MQTT-Discovery für Home Assistant mit fester Nachrichtenliste
- `docker-compose.example.yaml` Vorlage für den Container
- `check_codes.py` prüft die Zuordnung an der laufenden Anlage
- `update-config.sh` erzeugt `config/` neu. Das übernimmt auf GitHub der Workflow `build-bartl.yml` nach jeder Änderung in `src/`

**Stand 25.12.2026:** läuft an der Anlage (ID 21481, SW 0594, HW 0102) mit ebusd 26.1. Auf Zugangslevel "User" melden 83 von 88
Werten den erwarteten Display-Code. Fünf gibt es an der Anlage nicht (Antwort 31-127): 01-086, 02-062, 02-063, 02-064, 03-013.

## Grundlage

Die Quelle baut auf [PR #630](https://github.com/john30/ebusd-configuration/pull/630) von rellla auf. Dort wird jeder Wert
direkt über den Display-Code gelesen, nicht über die Position im Menü. Eigene Ergänzungen:

- Status Wärmepumpe: 10 Abtausperrzeit, 13 Abtauen 2, 14 Abtauen 3, 28 Minimale Auszeit
- "Energie Reduktion" statt "Zwangsdrosselung"
- 21-000, 21-001, 02-047, bei der Zusatzheizung 23-006 und 23-013 (Namen vom Display)
- 00-017 Anlagenrücklauf (Name vermutet, erscheint nicht am Display)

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

## Am Display geprüft (25.12.2026)

Alle Soll-/Ist-Werte von Wärmepumpe, Zusatzheizung, Warmwasser, Heizkreis, Wärmemanager und Globalfunktionen stimmen mit dem
Display überein. 02-040 und 02-041 zeigen auch dort -100 kW.

Offen: 00-017 (Name), die Texte 1 bis 3 von 02-047, der Text von 02-053 Status 10 und alle Einstellungen der Fachmann-Ebene.
