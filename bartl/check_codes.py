#!/usr/bin/env python3
"""Vergleicht den Display-Code, den die Regelung in jeder Antwort mitschickt (Feld tem_p),
mit dem Code in der Konfiguration. Liest nur, schreibt nichts an die Anlage.

Aufruf: python3 check_codes.py [HOST] [PORT] [CIRCUIT]"""
import csv, os, re, socket, sys, time
host = sys.argv[1] if len(sys.argv) > 1 else "127.0.0.1"
port = int(sys.argv[2]) if len(sys.argv) > 2 else 8888
circuit = sys.argv[3] if len(sys.argv) > 3 else "15"
path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "config/tem/15.21481.csv")
expected = {}
for row in csv.reader(open(path, encoding="utf-8")):
    if len(row) < 12 or row[0].startswith("*") or not re.fullmatch(r"(\[.*\])?r\d?", row[0]):
        continue
    code = re.search(r"\b(\d\d-\d{3})\b", row[4])
    if code and row[9] == "tem_p":
        expected.setdefault(row[3], []).append((code.group(1), row[4]))
sock = socket.create_connection((host, port), 10)
sock.settimeout(30)
stream = sock.makefile("rw", encoding="utf-8", newline="\n")
def ask(cmd):
    stream.write(cmd + "\n"); stream.flush()
    lines = []
    while True:
        line = stream.readline()
        if not line:
            sys.exit("Verbindung zu ebusd wurde beendet")
        if not line.strip():
            return " ".join(lines)
        lines.append(line.strip())
ok, wrong, failed = 0, [], []
for name, codes in expected.items():
    got = ask(f"read -m 300 -c {circuit} {name} tem_p")
    if not re.fullmatch(r"\d\d-\d{3}", got):
        failed.append((name, got))
    elif got in [c for c, _ in codes]:
        ok += 1
    else:
        wrong.append((name, codes[0][1], got, ask(f"read -m 300 -v -c {circuit} {name}")))
    time.sleep(0.1)
print(f"{ok} richtig, {len(wrong)} falsch zugeordnet, {len(failed)} ohne Antwort")
for name, comment, got, value in wrong:
    print(f"FALSCH  {name}: erwartet '{comment}', Anlage meldet {got}: {value}")
for name, err in failed:
    print(f"OHNE    {name}: {err}")
