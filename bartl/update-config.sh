#!/bin/sh
# CSV aus src/tem/15.21481.tsp neu erzeugen und nach bartl/config kopieren
set -e
cd "$(dirname "$0")/.."
npm install
npm run compile-de
G=outcsv.de/@ebusd/ebus-typespec
cp "$G/broadcast.csv" bartl/config/
cp "$G/tem/broadcast.csv" "$G/tem/15.21481.csv" bartl/config/tem/
