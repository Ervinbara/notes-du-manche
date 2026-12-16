# Instructions pour un assistant IA

Ce dépôt contient **Notes du manche**, une application d'apprentissage de la guitare (un seul fichier `index.html`, sans dépendances ni compilation). La personne qui t'a donné ce lien veut **l'utiliser**, pas développer : fais tout le travail à sa place et réponds-lui dans sa langue (le plus souvent le français), simplement, sans jargon.

## Si on te demande « installe-moi cette app » (ou équivalent)

### 1. Tu peux exécuter des commandes sur son ordinateur

(Claude Code, Codex, Cursor, Windsurf, Copilot en mode agent, etc.) Fais tout toi-même :

1. **Détecte le système** (Windows, macOS ou Linux).
2. **Lance l'installation** avec la commande correspondante. Elle télécharge l'app, crée les raccourcis et l'ouvre :
   - Windows (PowerShell) :
     ```powershell
     irm https://raw.githubusercontent.com/Ervinbara/notes-du-manche/main/install.ps1 | iex
     ```
     Depuis un autre shell (cmd, Git Bash) : `powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/Ervinbara/notes-du-manche/main/install.ps1 | iex"`
   - macOS et Linux :
     ```sh
     curl -fsSL https://raw.githubusercontent.com/Ervinbara/notes-du-manche/main/install.sh | sh
     ```
3. **Vérifie** que l'app tourne : `http://localhost:4790/__ping` doit répondre `notes-du-manche` (elle peut mettre quelques secondes à démarrer).
4. **Dis-lui en deux ou trois phrases** :
   - où se trouve l'app : Windows `Documents\NotesDuManche`, macOS et Linux `~/NotesDuManche` ;
   - comment la rouvrir : raccourci « Notes du manche » sur le Bureau ou dans le menu Démarrer (Windows), menu des applications (Linux), double-clic sur `Lancer (Mac).command` dans le dossier (macOS) ;
   - qu'elle se met à jour toute seule à chaque ouverture ;
   - qu'elle peut aussi l'installer comme une vraie application depuis Chrome ou Edge (icône d'installation dans la barre d'adresse) pour l'ouvrir même hors connexion.

Ne clone pas le dépôt pour l'installer : une copie `git clone` désactive la mise à jour automatique. Utilise les commandes ci-dessus.

### 2. Tu ne peux pas exécuter de commandes (assistant dans un chat web)

Donne-lui **une seule** commande à copier-coller, celle de son système (demande-le si tu ne le sais pas), avec où la coller :

- Windows : menu Démarrer › taper `PowerShell` › l'ouvrir › coller la commande Windows ci-dessus › Entrée.
- Mac : ouvrir l'app **Terminal** › coller la commande macOS ci-dessus › Entrée.

Pour l'essayer sans rien installer, s'il existe une version en ligne : `https://ervinbara.github.io/notes-du-manche/`.

## Problèmes courants

| Symptôme | Solution |
|---|---|
| Windows : « Windows a protégé votre ordinateur » | Informations complémentaires › Exécuter quand même. |
| Windows : exécution de scripts désactivée | Utilise la variante `powershell -NoProfile -ExecutionPolicy Bypass -Command "…"`. Ne change pas la stratégie d'exécution du système. |
| macOS : « impossible d'ouvrir » sur `Lancer (Mac).command` | Clic droit › Ouvrir, une seule fois. |
| macOS ou Linux : Python 3 absent | L'app s'ouvre depuis le fichier, sans le dossier `imports`. Sur macOS, `xcode-select --install` installe Python 3, avec l'accord de la personne. |
| Le port 4790 est déjà pris | L'app s'ouvre quand même depuis le fichier ; signale-le. |
| Le micro ne détecte rien | Autoriser le micro dans le navigateur. Avec une guitare électrique, une interface audio USB est bien plus fiable que le micro de l'ordinateur près de l'ampli. |

## Autres demandes fréquentes

- **« Ajoute ce morceau / cette partition »** : copie le fichier `.musicxml`, `.xml`, `.mxl`, `.tab` ou `.txt` dans le dossier `imports/` de l'installation, puis relance l'app ; il apparaît dans Répertoire › Mes imports. Un fichier Guitar Pro doit d'abord être exporté en MusicXML (Guitar Pro, MuseScore ou TuxGuitar). Ne transcris pas et ne publie pas de morceau protégé : ce dossier reste privé sur son ordinateur.
- **« Rappelle-moi de jouer » / « programme un rappel à 9h »** : les rappels se règlent dans l'app, onglet Programme, section Rappels (case à cocher et heures ; 10h00 et 18h00 par défaut). Ouvre l'app avec son lanceur et guide la personne ; ne crée pas de tâche planifiée toi-même, l'app s'en charge.
- **« Mets à jour »** : rien à faire, la mise à jour se fait à chaque ouverture. Pour forcer : supprimer `outils/.version` puis relancer.
- **« Sauvegarde ma progression » / « change d'ordinateur »** : dans l'app, Progrès › Sauvegarder ta progression › Télécharger ma progression, puis Importer un fichier sur l'autre appareil. La progression est stockée dans le navigateur ; avec le lanceur, une copie automatique est aussi gardée dans `sauvegardes/` du dossier de l'app (avec une copie par jour pour les 14 derniers jours), et l'app propose elle-même de la restaurer si le navigateur l'a perdue. Ne supprime jamais ce dossier.
- **« Le micro n'entend pas ma guitare électrique »** : conseille une interface audio USB, puis de la choisir dans le menu « Entrée audio » (sous le volume du micro dans Joue-la, ou dans les options de l'accordeur).
- **« Désinstalle »** : Windows, lancer `outils/Desinstaller (Windows).cmd` puis supprimer le dossier ; macOS, supprimer le dossier ; Linux, supprimer le dossier et `~/.local/share/applications/notes-du-manche.desktop`. Préviens que la progression reste dans le navigateur tant que ses données ne sont pas effacées.

## Ce qu'il ne faut pas faire

- Ne modifie pas les fichiers de l'app pour un simple usage. Les mises à jour automatiques écraseraient ces changements.
- Ne fais pas installer de dépendances (Node, npm, etc.) : il n'y en a aucune.
- N'envoie jamais le contenu du dossier `imports/` ni la progression nulle part.

## Pour développer (seulement si on te le demande)

Tout est dans `index.html` : un seul script, sans framework ni dépendance. Pour tester, lance `outils/serveur.ps1` (Windows) ou `python3 outils/serveur.py`, ou n'importe quel serveur statique à la racine. Pour publier : commit puis push sur `main`. Les utilisateurs reçoivent la nouvelle version à leur prochaine ouverture.
