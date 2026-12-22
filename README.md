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
