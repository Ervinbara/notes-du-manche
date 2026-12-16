#!/bin/sh
# Notes du manche : lance l'app sur Linux (./lancer-linux.sh).
cd "$(dirname "$0")" || exit 1
if command -v python3 >/dev/null 2>&1; then
  exec python3 outils/serveur.py
else
  echo "Python 3 introuvable : l'app s'ouvre directement depuis le fichier (le dossier imports ne sera pas lu)."
  xdg-open index.html
fi
