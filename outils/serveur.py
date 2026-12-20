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


# ---------- Rappels de séance ----------
TITRES = {"matin": "Séance du matin", "apresmidi": "Séance de l'après-midi", "soir": "Séance du soir"}
MESSAGE = "C'est l'heure de prendre ta guitare : ton programme t'attend."
MARQUE_CRON = "# notes-du-manche-rappel"
AGENTS = os.path.expanduser("~/Library/LaunchAgents")


def afficher_rappel(seance):
    """Lancé à l'heure du rappel : propose d'ouvrir l'app."""
    titre = TITRES.get(seance, "Ta séance de guitare")
    commencer = False
    if sys.platform == "darwin":
        script = (f'display dialog "{MESSAGE}" with title "{titre}" '
                  'buttons {"Plus tard", "Commencer"} default button "Commencer" giving up after 900')
        r = subprocess.run(["osascript", "-e", script], capture_output=True, text=True)
        commencer = "Commencer" in r.stdout
    elif shutil.which("zenity"):
        r = subprocess.run(["zenity", "--question", f"--title={titre}", f"--text={MESSAGE}",
                            "--ok-label=Commencer", "--cancel-label=Plus tard"])
        commencer = r.returncode == 0
    elif shutil.which("notify-send"):
        subprocess.run(["notify-send", "-a", "Notes du manche", titre, MESSAGE])
    if commencer:
        main()


def programmer_rappels(cfg):
    """Programme (ou retire) un rappel quotidien par séance, pour l'utilisateur seulement."""
    seances = (([("matin", cfg["m"])] + ([("apresmidi", cfg["a"])] if cfg.get("a") else []) + [("soir", cfg["s"])]) if cfg.get("s") else [("seance", cfg["m"])]) if cfg.get("on") else []
    commande = [sys.executable, os.path.abspath(__file__), "--rappel"]
    if sys.platform == "darwin":
        import glob
        import plistlib
        uid = str(os.getuid())
        for ancien in glob.glob(os.path.join(AGENTS, "fr.notesdumanche.rappel-*.plist")):
            subprocess.run(["launchctl", "bootout", f"gui/{uid}", ancien], capture_output=True)
            os.remove(ancien)
        os.makedirs(AGENTS, exist_ok=True)
        for nom, heure in seances:
            h, m = (int(x) for x in heure.split(":"))
            chemin = os.path.join(AGENTS, f"fr.notesdumanche.rappel-{nom}.plist")
            with open(chemin, "wb") as f:
                plistlib.dump({"Label": f"fr.notesdumanche.rappel-{nom}", "ProgramArguments": commande + [nom],
                               "StartCalendarInterval": {"Hour": h, "Minute": m}}, f)
            r = subprocess.run(["launchctl", "bootstrap", f"gui/{uid}", chemin], capture_output=True)
            if r.returncode != 0:
                subprocess.run(["launchctl", "load", chemin], capture_output=True)
    elif sys.platform.startswith("linux"):
        import shlex
        if not shutil.which("crontab"):
            raise RuntimeError("crontab introuvable")
        r = subprocess.run(["crontab", "-l"], capture_output=True, text=True)
        lignes = [l for l in (r.stdout if r.returncode == 0 else "").splitlines() if MARQUE_CRON not in l]
        uid = os.getuid()
        env = (f"DISPLAY={os.environ.get('DISPLAY', ':0')} WAYLAND_DISPLAY={os.environ.get('WAYLAND_DISPLAY', 'wayland-0')} "
               f"XDG_RUNTIME_DIR=/run/user/{uid} DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/{uid}/bus")
        for nom, heure in seances:
            h, m = (int(x) for x in heure.split(":"))
            lignes.append(f"{m} {h} * * * {env} {' '.join(shlex.quote(x) for x in commande + [nom])} {MARQUE_CRON}")
        subprocess.run(["crontab", "-"], input="\n".join(lignes) + "\n", text=True, check=True)
    else:
        raise RuntimeError("sur Windows, ouvre l'app avec son lanceur Windows")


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
        if self.path.split("?")[0] == "/__sauvegarde":
            self.sauvegarde_lire()
            return
        super().do_GET()

    # Copie automatique de la progression dans le dossier de l'app (sauvegardes/), réservée à l'app (en-tête X-NDM).
    def repondre_json(self, code, corps):
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(corps)))
        self.end_headers()
        self.wfile.write(corps)

    def sauvegarde_lire(self):
        fic = os.path.join(RACINE, "sauvegardes", "progression.json")
        if self.headers.get("X-NDM") != "1":
            self.send_error(403)
        elif not os.path.exists(fic):
            self.repondre_json(404, b"{}")
        else:
            from datetime import datetime, timezone
            date = datetime.fromtimestamp(os.path.getmtime(fic), timezone.utc).isoformat()
            with open(fic, "rb") as f:
                self.repondre_json(200, b'{"date":"' + date.encode() + b'","data":' + f.read() + b"}")

    def sauvegarde_ecrire(self):
        import glob
        import shutil as sh
        try:
            corps = self.rfile.read(int(self.headers.get("Content-Length") or 0))
            if len(corps) > 30 * 1024 * 1024 or not corps.lstrip().startswith(b'{"v":1,'):
                raise ValueError("contenu invalide")
            dos = os.path.join(RACINE, "sauvegardes")
            os.makedirs(dos, exist_ok=True)
            fic = os.path.join(dos, "progression.json")
            with open(fic + ".tmp", "wb") as f:
                f.write(corps)
            os.replace(fic + ".tmp", fic)
            sh.copyfile(fic, os.path.join(dos, time.strftime("progression-%Y-%m-%d.json")))
            for vieux in sorted(glob.glob(os.path.join(dos, "progression-*.json")), reverse=True)[14:]:
                os.remove(vieux)
            self.repondre_json(200, b'{"ok":true}')
        except Exception:
            self.repondre_json(200, b'{"ok":false}')

    def do_POST(self):
        dernier[0] = time.time()
        if self.path.split("?")[0] == "/__sauvegarde" and self.headers.get("X-NDM") == "1":
            self.sauvegarde_ecrire()
            return
        if self.path.split("?")[0] != "/__rappels" or self.headers.get("X-NDM") != "1":
            self.send_error(403)
            return
        import json
        import re
        try:
            cfg = json.loads(self.rfile.read(int(self.headers.get("Content-Length") or 0)) or b"{}")
            heure = re.compile(r"([01]\d|2[0-3]):[0-5]\d")
            if not heure.fullmatch(str(cfg.get("m", ""))) or any(cfg.get(k) and not heure.fullmatch(str(cfg[k])) for k in ("a", "s")):
                raise ValueError("heure invalide")
            programmer_rappels(cfg)
            rep = {"ok": True}
        except Exception as e:
            rep = {"ok": False, "err": str(e)[:120]}
        corps = json.dumps(rep, ensure_ascii=False).encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(corps)))
        self.end_headers()
        self.wfile.write(corps)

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
    if len(sys.argv) > 2 and sys.argv[1] == "--rappel":
        afficher_rappel(sys.argv[2])
    else:
        main()
