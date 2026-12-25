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
python3 bartl/localize.py
