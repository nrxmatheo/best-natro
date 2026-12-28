# Installer Rustify sur Windows

Guide pour **Rustify v0.2.2** (version officielle publiée le 28 décembre 2026),
installation Windows par téléchargement direct — aucune compilation à faire.

> Rustify est un client Spotify indépendant (non affilié à Spotify AB).
> Il te faudra un compte Spotify pour te connecter dans l'application.

## Ce qu'il te faut

- Un PC **Windows 10 ou 11, 64 bits (x86_64)**
- Une connexion Internet
- Un compte Spotify
- ~46 Mo à télécharger

## Étape 1 — Télécharger Rustify

Choisis **une seule** des deux versions :

### Option A (recommandée) : l'installateur Setup

📥 [Télécharger Rustify-0.2.2-windows-x86_64-Setup.exe](https://github.com/Davidonchik/rustify/releases/download/v0.2.2/Rustify-0.2.2-windows-x86_64-Setup.exe)

- 48 208 912 octets (~46 Mo)
- Installe l'application pour ton compte utilisateur
- Ajoute Rustify au menu Démarrer et, par défaut, un raccourci sur le bureau

### Option B : la version portable

📥 [Télécharger Rustify-0.2.2-windows-x86_64.exe](https://github.com/Davidonchik/rustify/releases/download/v0.2.2/Rustify-0.2.2-windows-x86_64.exe)

- Même taille, mais **aucune installation** : double-clique sur le fichier pour lancer l'app
- Utile sur une clé USB ou pour essayer sans installer
- Depuis la version portable, **Paramètres → Install Rustify** permet de l'installer ensuite

Page de la version (autres systèmes, checksums) :
https://github.com/Davidonchik/rustify/releases/tag/v0.2.2

## Étape 2 (optionnel mais recommandé) — Vérifier le téléchargement

Si tu veux t'assurer que le fichier n'a pas été corrompu :

1. Ouvre PowerShell (`Win + R`, tape `powershell`, Entrée).

   ⚠️ PowerShell s'ouvre par défaut dans `C:\WINDOWS\system32` : il ne trouvera pas
   le fichier tant que tu ne lui donnes pas le bon dossier. Si tu obtiens une erreur
   « Impossible de trouver le chemin d'accès », c'est normal — passe à l'étape 2.
2. Va dans ton dossier Téléchargements et vérifie que le fichier y est bien :

```powershell
cd $env:USERPROFILE\Downloads
ls *Rustify*
```

   Tu dois voir `Rustify-0.2.2-windows-x86_64-Setup.exe` dans la liste.
   *(Si la liste est vide : re-télécharge le fichier avec le lien de l'étape 1.)*
3. Lance ensuite :

```powershell
Get-FileHash .\Rustify-0.2.2-windows-x86_64-Setup.exe -Algorithm SHA256
```

   💡 Astuce — cette commande marche depuis n'importe quel dossier, sans le `cd` :

```powershell
Get-FileHash "$env:USERPROFILE\Downloads\Rustify-0.2.2-windows-x86_64-Setup.exe" -Algorithm SHA256
```

Résultat attendu pour le Setup (et `e2d98b3d…15ffdf1` pour le portable) :

```
5eea1763c4276bbee7058803420e14c15e99723e559e04080dc7c16a3e337864
```

Version portable :

```
e2d98b3d3ef4f29f2cba131ac6ebb59c8bb52314ba1779d7c5285684f15ffdf1
```

Si le hash ne correspond pas, re-télécharge le fichier depuis le lien ci-dessus.

## Étape 3 — Installer (option A)

1. Double-clique sur **`Rustify-0.2.2-windows-x86_64-Setup.exe`** dans Téléchargements.
2. Si Windows affiche SmartScreen (« Windows a protégé votre ordinateur ») :
   clique sur **Informations complémentaires**, puis **Exécuter quand même**.
   *(Ne fais ceci que si tu as téléchargé le fichier depuis le lien officiel ci-dessus
   et que le hash de l'étape 2 correspond.)*
3. Laisse le dossier par défaut : `%LOCALAPPDATA%\Programs\Rustify`
   (bouton **Browse** pour changer, indicateur d'espace libre possible).
4. Coche le raccourci bureau si tu le souhaites, puis lance l'installation.
5. À la fin, l'installateur propose d'ouvrir Rustify automatiquement : laisse coché.

💡 Une seule copie peut tourner à la fois : si Rustify est déjà ouvert,
lancer à nouveau l'application ramène simplement la fenêtre existante au premier plan.
Réinstaller ferme d'abord l'ancienne fenêtre.

## Étape 4 — Premier lancement et connexion

1. Au premier démarrage, Rustify choisit la langue de ton système (français si Windows est en français)
   et te fait choisir un thème : **Spotify**, **Liquid Glass** ou **Apple Music**
   (changeable ensuite sur la page **Themes**).
2. Connecte-toi avec ton compte Spotify via le flux de connexion à l'écran :
   l'app affiche un code / un lien à valider dans ton navigateur, puis autorisation Spotify.
   Reviens ensuite dans Rustify : la connexion se termine toute seule.
3. Lance un titre pour vérifier le son. Certaines fonctions (Spotify DJ, etc.)
   dépendent de l'éligibilité de ton compte (Premium).

Tes données locales (réglages, session) sont stockées dans `%LOCALAPPDATA%\rustify`.

## Mettre à jour

Rustify vérifie les nouvelles versions GitHub Releases tout seul :
une feuille de mise à jour s'affichera dans l'app (**Update Now / Not Now**),
avec téléchargement, pause possible et vérification SHA-256 intégrées.
La mise à jour remplace `Rustify.exe` sur place.

## Désinstaller

**Paramètres Windows → Applications → Applications installées → Rustify → Désinstaller.**

La désinstallation conserve tes données locales et ta session.
Déconnecte-toi d'abord (**Settings → … sign out**) si tu veux aussi effacer la session enregistrée.

## En cas de problème

| Symptôme | Solution |
| --- | --- |
| Double-clic sans rien | Rustify tourne peut-être déjà : regarde la barre des tâches / le menu Démarrer et relance le raccourci |
| SmartScreen / antivirus bloque | Re-télécharge depuis le lien de l'étape 1, vérifie le hash (étape 2), puis « Exécuter quand même » |
| Page de connexion qui n'aboutit pas | Vérifie ta connexion Internet ; si tu utilises un VPN/proxy, règle-le dans **Settings → Proxy** puis **Apply and reconnect** |
| Pas de son | Vérifie le périphérique de sortie Windows et le volume dans Rustify |
| Tout casser et repartir proprement | Désinstalle (ci-dessus), supprime `%LOCALAPPDATA%\rustify`, réinstalle |

## Sources

- Version officielle : https://github.com/Davidonchik/rustify/releases/tag/v0.2.2
- Checksums : https://github.com/Davidonchik/rustify/releases/download/v0.2.2/SHA256SUMS.txt
