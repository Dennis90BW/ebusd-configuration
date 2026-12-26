#!/usr/bin/env python3
"""Passt die erzeugte 15.21481.csv an die eigene Anzeige an (nur bartl/config, nicht die Quelle):
Abfragehäufigkeit, ein Circuit je Displaybereich, Namen "Code Bezeichnung" und deutsche Statustexte."""
import csv, io, os, re, sys
here = os.path.dirname(os.path.abspath(__file__))
path = os.path.join(here, "config/tem/15.21481.csv")
AREAS = [("Ehp", "Wärmepumpe"), ("Zh", "Zusatzheizung"), ("Hwc", "Warmwasser"),
         ("Hc", "Heizkreis"), ("Hm", "Wärmemanager"), ("Global", "Globalfunktionen")]
# Statustexte, die mehrere Listen gemeinsam haben
COMMON = dict(off="Abgeschaltet", auto="Automatik", heating="Heizbetrieb", cooling="Kühlbetrieb", fault="Störung",
  manual_heating="Handbetrieb Heizen", heating_prerun="Vorlauf Heizbetrieb", externally_locked="Extern gesperrt",
  cooling_prerun="Vorlaufzeit Kühlbetrieb", defrost_prerun="Vorlaufzeit Abtaubetrieb", defrost="Abtaubetrieb",
  dripping="Abtropfen", defrost_lockout="Abtausperrzeit", dt_monitoring="dT Überwachung",
  defrost_preheating="Abtau Vorheizung", defrost_1="Abtauen 1", defrost_2="Abtauen 2", defrost_3="Abtauen 3",
  minimum_off_time="Minimale Auszeit", bivalence_shutdown="Bivalenzabschaltung", forced_throttling="Energie Reduktion",
  alarm="Alarm", fault_2="Störung 2", blocked="Blockiert", flow_temp_max_shutdown="Abschaltung Vorlauf Maximum",
  flow_temp_setpoint_shutdown="Abschaltung Vorlauf Sollwert", source_inlet_temp_max_shutdown="Abschaltung Quelleneintritt Maximum",
  source_outlet_temp_min_shutdown="Abschaltung Quellenaustritt Minimum", hot_water_charging_lock="Warmwasser Ladesperre",
  minimum_on_time="Minimale Einzeit", passive_cooling="Passivkühlung", heating_requested="Heizbetrieb angefordert",
  cooling_requested="Kühlbetrieb angefordert")
STATES = {
  "EhpOperatingState": {}, "ZhOperatingState": {},
  "EhpOperatingMode": dict(off="Aus", source_pump="Wärmequellenpumpe"), "ZhOperatingMode": dict(off="Aus"),
  "HwcOperatingState": dict(normal_charging="Normal Ladebetrieb", comfort_charging="Komfort Ladebetrieb",
    forced_charging="Zwangsladung"),
  "HwcOperatingMode": dict(no_charging="Keine Ladung", normal_temp="Normaltemperatur"),
  "HcOperatingState": dict(normal_heating="Normal Heizbetrieb", reduced_heating="Spar Heizbetrieb",
    frost_protection="Frostschutzbetrieb", forced_consumption="Zwangsabnahme", holiday="Ferienbetrieb", party="Partybetrieb",
    normal_cooling="Normal Kühlbetrieb", reduced_cooling="Spar Kühlbetrieb", manual="Handbetrieb",
    protective_cooling="Schutz Kühlbetrieb", party_cooling="Partybetrieb Kühlen", drying_heat_up="Austrocknung Aufheizphase",
    drying_hold="Austrocknung Stationärphase", drying_cool_down="Austrocknung Abkühlphase", drying_end="Austrocknung Endphase"),
  "HcOperatingMode": dict(standby="Standbybetrieb", auto_1="Automatikbetrieb 1", auto_2="Automatikbetrieb 2",
    auto_3="Automatikbetrieb 3", normal="Normalbetrieb", reduced="Sparbetrieb", standby_hw_enabled="Standbybetrieb WW frei"),
  "HmOperatingState": dict(heating="Heizen", cooling="Kühlen"),
  "GlobalOperatingState": dict(normal="Normalbetrieb"),
}
FAULTS = dict(none="Keine Störung", source_pressure="Wasserdruck Wärmequelle",
  source_frost_protection="Frostschutz Wärmequelle", source_pump_motor_protection="Motorschutz Wärmequellenpumpe",
  low_pressure="Niederdruck", high_pressure="Hochdruck", heat_generator_flow_sensor_6="Vorlauffühler Wärmeerzeuger",
  condenser_frost_protection="Frostschutz Kondensator", defrost="Abtaubetrieb", compressor_motor_protection="Motorschutz Verdichter",
  phase_monitoring="Phasenüberwachung", hot_water_frost_protection="Frostschutz Warmwasser", hot_gas="Heissgas",
  exhaust_gas_pressure="Abgasdruck", low_pressure_sensor="Niederdruck durch Sensor", high_pressure_sensor="Hochdruck durch Sensor",
  flow_rate="Durchflussstörung", pressure_switch="Druckschalter", bus_remote_control="Busstörung Fernbedienung",
  flow_temp_deviation_1="Abweichung Vorlauf", flow_temp_deviation_2="Abweichung Vorlauf 2",
  hot_water_temp_deviation="Abweichung Warmwasser", no_heat_generator_flow="Kein Durchfluss Wärmeerzeuger",
  external_heat_pump="Externe Störung Wärmepumpe", external_heat_generator="Externe Störung Wärmeerzeugerpumpe",
  heat_generator_flow_sensor="Vorlauffühler Wärmeerzeuger", hot_water_sensor="Fühler Warmwasser", outside_sensor="Aussenfühler",
  heating_flow_sensor="Vorlauffühler Heizung", system_sensor="Anlagenfühler", buffer_off_sensor="Abschaltfühler Puffer",
  room_sensor="Raumfühler", heat_generator_return_sensor="Rücklauffühler Wärmeerzeuger", source_flow_sensor="Vorlauffühler Wärmequelle",
  source_return_sensor="Rücklauffühler Wärmequelle", suction_gas_sensor="Sauggasfühler", evaporator_sensor="Verdampferfühler",
  condenser_sensor="Kondensatorfühler", hot_gas_sensor="Heissgasfühler", evaporator_sensor_water="Verdampferfühler Wasser",
  free_cooling_flow_sensor="Vorlauffühler Freecooling", heat_generator_flow_rate_sensor="Durchflussfühler Wärmeerzeuger")
for n in range(1, 9):
    FAULTS[f"bus_heat_generator_{n}"] = f"Busstörung Wärmeerzeuger {n}"
    FAULTS[f"heat_generator_{n}"] = f"Störung Wärmeerzeuger {n}"
for n in range(1, 4):
    STATES[f"GlobalFaultHistory{n}"] = FAULTS
# Nur diese Schreibbefehle bleiben aktiv, alle anderen stehen auskommentiert in der CSV.
# Bewusst gesperrt: Fachmann-Werte, Applikationstypen, Wärmeerzeuger, Passwort, Legionellenschutz.
WRITE = set("""HwcOperatingModeWrite HwcComfortTempSetpointWrite HcRoomProtectionTempWrite
  HcComfortHeatingThresholdTempWrite HcOperatingModeWrite HcComfortRoomTempSetpointWrite
  HcReducedRoomTempSetpointWrite HcComfortAdjustmentWrite
  HcHoliday1Write HcHoliday2Write HcHoliday3Write
  HwcCirculationPumpOperatingModeWrite""".split())
for n in ("HwcScheduleWritePart", "HwcCirculationScheduleWritePart",
          "HcSchedule1WritePart", "HcSchedule2WritePart", "HcSchedule3WritePart"):
    WRITE.update(n + str(i) for i in range(10))
# ohne die Bedingung Zugangslevel "Expert": ob die Regelung 05-006 auch bei geschlossenem Schloss annimmt, wird noch getestet
UNLOCKED = {"HwcCirculationPumpOperatingMode", "HwcCirculationPumpOperatingModeWrite"}
ONOFF = dict(off="Aus", on="Ein")
ASCII = str.maketrans({"ä": "ae", "ö": "oe", "ü": "ue"})  # ebusd erlaubt keine Umlaute im Circuit
def fail(msg): sys.exit("localize.py: " + msg)
prio = {}
for line in open(os.path.join(here, "poll-priority.txt"), encoding="utf-8"):
    if line.strip() and not line.startswith("#"):
        p, n = line.split(); prio[n] = p
rows = list(csv.reader(open(path, encoding="utf-8")))
found = set()
active = set()
for r in rows:
    m = re.fullmatch(r"((?:\[.*\])?)(r|w)\d?", r[0]) if r else None
    if not m or len(r) < 5:
        continue
    name = r[3]
    area = next((a for p, a in AREAS if name.startswith(p)), None) or fail("kein Bereich für " + name)
    r[1] = area.translate(ASCII)
    if name in UNLOCKED:
        r[0] = m[2]
    if m[2] == "r" and name in prio:
        r[0] = m[1] + "r" + prio[name]; found.add(name)
    c = re.fullmatch(r"(.*?) (\d\d-\d{3})(.*)", r[4])
    if c:
        text = (c[1] + c[3]).replace(" 2. Wärmeerzeuger", "").replace("ß", "ss")
        r[4] = c[2] + " " + text
    if m[2] == "r":  # der Feldkommentar liefert Home Assistant den Gerätenamen (%comment in mqtt-hassio.cfg)
        for i, x in enumerate(r):
            if i > 8 and x in ("value", "hours", "code") and i + 5 <= len(r) and r[i + 1] == "":
                r[i + 5:i + 6] = [area]
    base = name[:-5] if name.endswith("Write") else name
    for i, x in enumerate(r):
        if i < 9 or x not in ("value", "code") or i + 3 >= len(r) or "=" not in r[i + 3]:
            continue
        items = [v.split("=", 1) for v in r[i + 3].split(";")]
        if [v[1] for v in items] == ["off", "on"]:
            table = ONOFF
        elif base in STATES:
            table = {**COMMON, **STATES[base]}
        else:
            continue
        for v in items:
            if v[1] not in table: fail(f"kein deutscher Text für {name}: {v[1]}")
        # beim Störcode steht die Nummer mit im Text, weil das Display nur sie zeigt
        r[i + 3] = ";".join(f"{v[0]}={table[v[1]]}" + (f" ({v[0]})" if x == "code" and v[0] != "0" else "") for v in items)
if set(prio) - found: fail("unbekannt in poll-priority.txt: " + ", ".join(sorted(set(prio) - found)))
for r in rows:
    if r and re.fullmatch(r"(?:\[.*\])?w", r[0]):
        if r[3] in WRITE: active.add(r[3])
        else: r[0] = "#" + r[0]
if WRITE - active: fail("unbekannt in WRITE: " + ", ".join(sorted(WRITE - active)))
out = io.StringIO(); csv.writer(out, lineterminator="\n").writerows(rows)
open(path, "w", encoding="utf-8").write(out.getvalue())
