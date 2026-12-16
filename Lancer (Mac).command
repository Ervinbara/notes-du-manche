#!/bin/bash
# Notes du manche : double-clique pour ouvrir l'app sur Mac.
cd "$(dirname "$0")" || exit 1
if /usr/bin/env python3 -c '' >/dev/null 2>&1; then
  exec python3 outils/serveur.py
else
  echo "Python 3 n'est pas installé : l'app s'ouvre directement depuis le fichier (le dossier imports ne sera pas lu)."
  open index.html
fi
