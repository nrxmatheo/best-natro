# best-natro
test update

## Correction : `Jumps cannot exit a FINALLY block`

En AutoHotkey v2, un `Return` (ligne 72 du script d'origine) ne peut pas
être placé dans un bloc `finally`. Voir **`fix-finally-block.ahk`** pour la
version corrigée, prête à coller : le `Return` est déplacé juste après le
`}` du bloc `finally`.

### Tester la correction

- En local (Windows, AutoHotkey v2 installé) :
  `AutoHotkey64.exe test-finally-block.ahk` — le script s'exécute seul,
  écrit le détail dans `test-result.log` et rend le code de sortie `0`
  si tout passe, `1` sinon.
- Sur GitHub : onglet **Actions** → **Test AutoHotkey v2 (manuel)** →
  **Run workflow**. Il lance un vrai AutoHotkey v2 sous Windows
  (l'ancien code cassé doit échouer, le code corrigé doit passer).

## Macro Blue Hive optimisée (`macro-blue-hive.ahk`)

Macro AutoHotkey v2 pour une **Blue Hive** (rotation Blue Flower →
Bamboo → Pine Tree → Mountain Top → Coconut) :

- **F6** : démarrer/arrêter le farm · **F7** : catégorie **Fast Planteur**
  on/off · **F8** : pause · **F9** : quitter.
- **Fast Planteur** : les 3 planteurs (Blue Clay, Petal/Plenty,
  Hydroponic — les meilleurs pour les nectars bleus Refreshing/
  Comforting) sont posés pendant **une seule rotation**, aux champs
  Blue Flower, Bamboo et Pine Tree, **sans retour ruche entre les
  deux**. Le reset n’a lieu qu’en toute fin de rotation.
- **Scroll rapide** : délai entre crans réduit (35 ms, réglable via
  `ScrollDelayMs`) et scroll uniquement du delta utile dans le sens
  le plus court ; option `UseNumberKeys` pour sélectionner les slots
  directement au clavier (1-0), sans scroll.
- À calibrer selon ton perso : slots de la barre d’outils
  (`GatherSlot`, `PlanterByField`), trajets (`Routes`) et durées de
  récolte par champ (`GatherMsByField`) en haut du fichier.
- Vérification sans jouer : `AutoHotkey64.exe macro-blue-hive.ahk
  --selftest` (log dans `macro-selftest.log`, code de sortie 0 si
  tout passe) ; le workflow CI ci-dessus le lance aussi sous Windows.
