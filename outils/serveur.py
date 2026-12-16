#!/usr/bin/env python3
"""Notes du manche : petit serveur local pour Mac et Linux.

Sert le dossier de l'app sur http://localhost:4790/, ouvre l'app,
puis s'arrête tout seul quelques minutes après la fermeture de l'app.
"""
import functools
import http.server
import os
import shutil
import subprocess
import sys
import threading
import time
import urllib.request
import webbrowser

INACTIF = 180  # secondes sans nouvelle de l'app avant l'arrêt
RACINE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# Port personnel facultatif (outils/port.txt, jamais publié) : garde la même adresse, donc la même progression.
try:
    PORT = int(open(os.path.join(RACINE, "outils", "port.txt")).read().strip())
except Exception:
    PORT = 4790
URL = f"http://localhost:{PORT}/"
dernier = [time.time()]


def deja_lance():
    try:
        with urllib.request.urlopen(URL + "__ping", timeout=2) as r:
            return r.read() == b"notes-du-manche"
    except Exception:
        return False


def ouvrir(url):
    """Ouvre l'app dans sa propre fenêtre si Chrome, Chromium ou Edge est là, sinon dans le navigateur."""
    if sys.platform == "darwin":
        for app in ("Google Chrome", "Microsoft Edge", "Chromium", "Brave Browser"):
            if os.path.isdir(f"/Applications/{app}.app"):
                subprocess.Popen(["open", "-na", app, "--args", f"--app={url}"])
                return
    else:
        for exe in ("google-chrome", "google-chrome-stable", "chromium", "chromium-browser", "microsoft-edge", "brave-browser"):
            chemin = shutil.which(exe)
            if chemin:
                subprocess.Popen([chemin, f"--app={url}"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                return
    webbrowser.open(url)


def mettre_a_jour():
    """Mise à jour automatique depuis GitHub (dépôt indiqué dans outils/depot.txt).
    Ignorée pour une copie git (là, c'est « git pull ») et sans connexion. Le dossier imports n'est jamais touché."""
    import io
    import re
    import zipfile
    if os.path.isdir(os.path.join(RACINE, ".git")):
        return
    try:
        with open(os.path.join(RACINE, "outils", "depot.txt"), encoding="utf-8") as f:
            depot = f.read().strip()
        if not re.fullmatch(r"[\w.-]+/[\w.-]+", depot):
            return
        tete = {"User-Agent": "notes-du-manche"}
        req = urllib.request.Request(f"https://api.github.com/repos/{depot}/commits/HEAD",
                                     headers={**tete, "Accept": "application/vnd.github.sha"})
        with urllib.request.urlopen(req, timeout=4) as r:
            sha = r.read().decode("ascii").strip()
        if not re.fullmatch(r"[0-9a-f]{40}", sha):
            return
        marque = os.path.join(RACINE, "outils", ".version")
        if os.path.exists(marque) and open(marque).read().strip() == sha:
            return
        req = urllib.request.Request(f"https://codeload.github.com/{depot}/zip/{sha}", headers=tete)
        with urllib.request.urlopen(req, timeout=60) as r:
            z = zipfile.ZipFile(io.BytesIO(r.read()))
        noms = [n for n in z.namelist() if not n.endswith("/")]
        prefixe = noms[0].split("/")[0] + "/"
        if prefixe + "index.html" not in noms:
            return
        for n in noms:
            rel = n[len(prefixe):]
            if not rel or ".." in rel.split("/"):
                continue
            if rel.startswith("imports/") and rel != "imports/LISEZMOI.md":
                continue
            dst = os.path.join(RACINE, *rel.split("/"))
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            with open(dst, "wb") as out:
                out.write(z.read(n))
            if rel.endswith((".sh", ".command", ".py")):
                os.chmod(dst, 0o755)
        with open(marque, "w") as f:
            f.write(sha)
    except Exception:
        pass


class Gestion(http.server.SimpleHTTPRequestHandler):
    extensions_map = {
        **http.server.SimpleHTTPRequestHandler.extensions_map,
        ".webmanifest": "application/manifest+json",
        ".js": "text/javascript",
        ".musicxml": "application/xml",
        ".mxl": "application/octet-stream",
    }

    def do_GET(self):
        dernier[0] = time.time()
        if self.path.split("?")[0] == "/__ping":
            corps = b"notes-du-manche"
            self.send_response(200)
            self.send_header("Content-Type", "text/plain; charset=utf-8")
            self.send_header("Content-Length", str(len(corps)))
            self.end_headers()
            self.wfile.write(corps)
            return
        super().do_GET()

    def end_headers(self):
        self.send_header("Cache-Control", "no-cache")
        super().end_headers()

    def log_message(self, *args):
        pass


def main():
    if deja_lance():
        ouvrir(URL)
        return
    mettre_a_jour()
    try:
        serveur = http.server.ThreadingHTTPServer(("localhost", PORT), functools.partial(Gestion, directory=RACINE))
    except OSError:
        print(f"Le port {PORT} est déjà pris : l'app s'ouvre depuis le fichier (le dossier imports ne sera pas lu).")
        webbrowser.open("file://" + os.path.join(RACINE, "index.html"))
        return

    def surveiller():
        while True:
            time.sleep(5)
            if time.time() - dernier[0] > INACTIF:
                serveur.shutdown()
                return

    threading.Thread(target=surveiller, daemon=True).start()
    ouvrir(URL + f"?t={int(time.time())}")
    print("Notes du manche est ouvert. Cette fenêtre peut rester en arrière-plan :")
    print("le serveur s'arrête tout seul quelques minutes après la fermeture de l'app.")
    serveur.serve_forever()


if __name__ == "__main__":
    main()
