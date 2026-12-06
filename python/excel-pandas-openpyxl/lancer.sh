#!/bin/sh
# Lance l'exemple sous Linux / macOS. Prérequis : Python 3.10 ou plus récent.
cd "$(dirname "$0")"
if [ ! -x .venv/bin/python ]; then
  python3 -m venv .venv && .venv/bin/python -m pip install -q -r requirements.txt || exit 1
fi
.venv/bin/python lire_ecrire_excel.py
