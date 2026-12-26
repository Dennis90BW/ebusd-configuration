# ebusd für Bartl WP Eco 6 LI-C/HG (TEM, Geräte-ID 21481)

- `config/` fertige CSV-Dateien für ebusd, erzeugt aus `src/tem/15.22090.tsp`
- `mqtt-hassio.cfg` MQTT-Discovery für Home Assistant mit fester Nachrichtenliste
- `docker-compose.example.yaml` Vorlage für den Container
- `check_codes.py` prüft die Zuordnung an der laufenden Anlage
- `update-config.sh` erzeugt `config/` neu. Das übernimmt auf GitHub der Workflow `build-bartl.yml` nach jeder Änderung in `src/`

**Stand 25.12.2026:** läuft an der Anlage (ID 21481, SW 0594, HW 0102) mit ebusd 26.1. Auf Zugangslevel "User" melden 83 von 88
Werten den erwarteten Display-Code. 02-062, 02-063, 02-064 und 03-013
antworten erst auf Zugangslevel "Expert", 01-086 gibt es an der Anlage nicht (Antwort 31-127). Auf Level "Expert" melden 118 von
139 weiteren Werten den erwarteten Code, 21 gibt es nicht. Keiner ist vertauscht.

## Grundlage

Die Quelle baut auf [PR #630](https://github.com/john30/ebusd-configuration/pull/630) von rellla auf. Dort wird jeder Wert
direkt über den Display-Code gelesen, nicht über die Position im Menü. Eigene Ergänzungen:

- Status Wärmepumpe: 10 Abtausperrzeit, 13 Abtauen 2, 14 Abtauen 3, 28 Minimale Auszeit
- "Energie Reduktion" statt "Zwangsdrosselung"
- 21-000, 21-001, 02-047, bei der Zusatzheizung 23-006 und 23-013 (Namen vom Display)
- 05-004 Legionellenschutztemperatur ohne Nachkommastelle (60 statt 6,0 °C)
- Relaisausgänge in Prozent statt Ein/Aus: 01-020, 01-022, 01-076, 01-077
- neu vom Display: 01-040, 01-064, 01-078, 01-082, 01-126, 05-069, 05-086, 10-076, 15-000
- auf Zugangslevel "User" lesbar statt nur "Expert": 01-022, 01-077, 03-002, 07-031 und bei der Zusatzheizung 09-007, 09-020, 09-075
- 00-017 Anlagenrücklauf (Name vermutet, erscheint nicht am Display)

Der Branch `tem-wp-eco-6-li-c` enthält nur diese Quelländerungen und eignet sich als Beitrag zum PR.
Die Quelldatei heißt nach der Geräte-ID des PR-Autors (22090), `config/tem/15.21481.csv` ist dieselbe Definition unter der eigenen ID.

## Vor dem Umstieg

1. Alte Konfiguration und Container-Einstellungen sichern.
2. Geräte-ID prüfen: `docker exec ebusd ebusctl scan result`. Nur bei `ID=21481` wird die Datei geladen.
3. Die Nachrichten heißen neu (Thema `ebusd/<Bereich>/...`, z. B. `ebusd/Waermepumpe/EhpHotGasTemp`). Verlauf, Dashboards und Automationen hängen an den alten Entitäten.

Schreibbefehle sind nicht als Home-Assistant-Entitäten freigegeben (`filter-direction = r|u`).

## Namen in Home Assistant

`localize.py` passt die erzeugte CSV an: ein Gerät je Displaybereich, Namen wie "00-072 Heissgastemperatur" und deutsche Statustexte.
Die Quelle in `src/` bleibt englisch, damit sie zum PR passt. Der Feldkommentar von `value` und `hours` enthält den Gerätenamen,
weil ebusd im Circuit keine Umlaute erlaubt.

Betriebsstunden kommen als Stunden und Minuten vom Bus. Die cfg rechnet sie zu Dezimalstunden zusammen (15050 h 22 min = 15050,37 h).

## Schreiben

Nur 62 unkritische Schreibbefehle sind aktiv (Liste `WRITE` in `localize.py`), 137 stehen auskommentiert in der CSV: Fachmann-Werte,
Applikationstypen, Wärmeerzeuger, Passwort und Legionellenschutz. An der Anlage ist noch kein Schreibbefehl getestet.

## Abfragehäufigkeit

ebusd fragt alle Werte der Nachrichtenliste selbst ab, eine Automation mit `/get` ist nicht nötig. Die Stufen stehen in
`poll-priority.txt`, alles Übrige hat Stufe 9 (`filter-seen` in `mqtt-hassio.cfg`). 
Stufe 0 ist die schnelle Gruppe: Alle acht Werte kommen direkt hintereinander in festem Takt. Das kann nur ebusd aus
[Dennis90BW/ebusd](https://github.com/Dennis90BW/ebusd/tree/fast-poll-group) (Image `ghcr.io/dennis90bw/ebusd:26.1-fastpoll`) mit
`EBUSD_FASTPOLLGROUPINTERVAL=15` und `EBUSD_POLLINTERVAL=2`. Das normale ebusd lädt die CSV auch, fragt Stufe 0 aber nur selten ab.
Dort in `poll-priority.txt` und CSV wieder Stufe 1 (`r1`) eintragen und `EBUSD_POLLINTERVAL=1` setzen.

## Zuordnung prüfen

    python3 check_codes.py <ebusd-Host>

Vergleicht den Display-Code jeder Antwort mit der Konfiguration und liest nur.

## Am Display geprüft (25.12.2026)

Alle Soll-/Ist-Werte von Wärmepumpe, Zusatzheizung, Warmwasser, Heizkreis, Wärmemanager und Globalfunktionen stimmen mit dem
Display überein. 02-040 und 02-041 zeigen auch dort -100 kW.

Ebenso verglichen: Einstellungen, Konfiguration und Relaisausgänge aller sechs Bereiche. Bei den Zeitprogrammen wurde 03-061 (Mo bis Fr)
verglichen, die übrigen haben denselben Aufbau. Der Kaskadenmanager (00-009, 01-009, 02-055, 11-076) zeigt nur Platzhalter und ist nicht enthalten.

Die neuen und umgestellten Werte sind mit ebusd 26.1 simuliert, an der Anlage aber noch nicht gelesen.

Offen: 00-017 (Name), die Texte 1 bis 3 von 02-047, der Text von 02-053 Status 10. Die Einstellungen der Fachmann-Ebene sind bis auf 05-004
nicht mit dem Display verglichen, ihre Nachkommastellen passen aber zu den Angaben der Regelung.

## Störungsspeicher

`02-090 Störung 1` bis `3` zeigen Datum, Uhrzeit und Störung (1 ist die neueste), die Messwerte dazu stehen als Attribute am Sensor.
Der Aufbau ist am Display geprüft (26.12.2026). Die Bezeichnungen der Störcodes stammen aus der TEM-Fachmannanleitung SE 6024 WPC,
Kapitel 5.21, das Display selbst zeigt nur die Nummer.
