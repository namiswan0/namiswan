#!/bin/sh
# Rigenera circuito.json, esegue i controlli e crea la pagina 3D con i dati incorporati.
set -e
cd "$(dirname "$0")"
python3 progetto.py
python3 simula.py
python3 -c "
import json;s=open('pagina.html').read();d=open('../circuito.json').read()
open('../porta-segreta-3d.html','w').write(s.replace('/*DATA*/null',d.replace('</','<\\\\/')))"
echo 'pagina: ../porta-segreta-3d.html'
