#!/bin/sh
# Notes du manche : installation Mac et Linux en une commande.
#   curl -fsSL https://raw.githubusercontent.com/Ervinbara/notes-du-manche/main/install.sh | sh
# Télécharge l'app dans ~/NotesDuManche et l'ouvre.
set -e
DEPOT="Ervinbara/notes-du-manche"
DEST="$HOME/NotesDuManche"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
echo "Téléchargement de Notes du manche..."
SHA="$(curl -fsSL -H 'Accept: application/vnd.github.sha' "https://api.github.com/repos/$DEPOT/commits/HEAD")"
curl -fsSL "https://codeload.github.com/$DEPOT/tar.gz/$SHA" | tar -xz -C "$TMP"
SRC="$(find "$TMP" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
mkdir -p "$DEST/imports"
# Tout copier sauf tes partitions personnelles du dossier imports
(cd "$SRC" && find . -type f ! -path './imports/*' -print) | while IFS= read -r f; do
  mkdir -p "$DEST/$(dirname "$f")"; cp "$SRC/$f" "$DEST/$f"
done
cp "$SRC/imports/LISEZMOI.md" "$DEST/imports/" 2>/dev/null || true
chmod +x "$DEST/Lancer (Mac).command" "$DEST/lancer-linux.sh" "$DEST/outils/serveur.py"
printf '%s\n' "$SHA" > "$DEST/outils/.version"
if [ "$(uname)" = "Linux" ]; then
  mkdir -p "$HOME/.local/share/applications"
  cat > "$HOME/.local/share/applications/notes-du-manche.desktop" <<DESK
[Desktop Entry]
Type=Application
Name=Notes du manche
Comment=Apprendre le manche de la guitare
Exec=sh "$DEST/lancer-linux.sh"
Icon=$DEST/icones/icone-512.png
Terminal=false
Categories=Education;Music;
DESK
  echo "Installé dans $DEST (l'app est aussi dans ton menu d'applications)."
  nohup sh "$DEST/lancer-linux.sh" >/dev/null 2>&1 &
else
  echo "Installé dans $DEST. La prochaine fois, double-clique sur « Lancer (Mac).command » dans ce dossier."
  "$DEST/Lancer (Mac).command" >/dev/null 2>&1 &
fi
