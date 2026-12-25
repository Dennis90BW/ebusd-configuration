#!/bin/sh
# CSV aus src/tem/15.22090.tsp neu erzeugen und nach bartl/config kopieren
set -e
cd "$(dirname "$0")/.."
npm install
npm run compile-de
G=outcsv.de/@ebusd/ebus-typespec
cp "$G/broadcast.csv" bartl/config/
cp "$G/tem/broadcast.csv" bartl/config/tem/
# gleiche Definition, Dateiname nach der eigenen Geräte-ID
cp "$G/tem/15.22090.csv" bartl/config/tem/15.21481.csv
# Abfragehäufigkeit eintragen (r -> r1 bis r9)
while read -r prio name; do
  case "$prio" in \#*|"") continue;; esac
  grep -q "^r,15,,$name," bartl/config/tem/15.21481.csv || { echo "unbekannt: $name" >&2; exit 1; }
  sed -i "s/^r,15,,$name,/r$prio,15,,$name,/" bartl/config/tem/15.21481.csv
done < bartl/poll-priority.txt
