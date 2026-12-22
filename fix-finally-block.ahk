#Requires AutoHotkey v2.0

; ============================================================================
; Correction : "Error: Jumps cannot exit a FINALLY block."
;
; Cause : le `Return` de la ligne 072 est DANS le bloc `finally`.
; En AutoHotkey v2, aucun saut (Return, Break, Continue, Goto) ne peut
; sortir d'un bloc `finally` : le programme refuse de démarrer.
;
; Correction : déplacer le `Return` juste APRES le `}` du finally.
; ============================================================================


; ---------- AVANT (cassé, ne compile pas) ----------
; try {
;     ; ... ton code d'origine ...
; } catch {
;     ; ... gestion d'erreur ...
; } finally {
;     GatherStartTime := 0
;     nm_HandleStickerStackInterrupt(1, 1, 1)
;     Return            ; <-- ligne 072 : INTERDIT ici
; }
; Click("Up")           ; <-- ligne 074


; ---------- APRES (corrigé) ----------
; Copie ce bloc dans ton script, à la place de ton ancien try/finally.

; Quand CE fichier est lance seul, AutoHotkey charge le script (ce qui
; verifie la syntaxe, dont l'erreur FINALLY) puis se termine tout de
; suite avec le code 0. NE COPIE PAS cette ligne dans ton script :
; copie uniquement le bloc corrige dans CorrigerExemple() ci-dessous.
ExitApp(0)

CorrigerExemple()
{
    GatherStartTime := 0

    try {
        ; Ton code d'origine ici.
        ; Un Return dans le `try` ou dans le `catch` est AUTORISE :
        ; le bloc `finally` sera exécuté d'abord, puis le Return aura lieu.
    } catch {
        ; Ton code de gestion d'erreur ici.
    } finally {
        GatherStartTime := 0
        nm_HandleStickerStackInterrupt(1, 1, 1)
        ; NE PAS mettre de Return / Break / Continue / Goto ici.
    }

    ; Le Return a été déplacé ici, APRES le bloc finally (apres le `}`).
    Return

    ; Click("Up") d'origine (ligne 074) :
    ; il n'est plus atteint, puisque le Return ci-dessus sort de la fonction.
    ; Si Click("Up") doit quand même s'exécuter, supprime le Return
    ; ci-dessus au lieu de le déplacer (voir la variante ci-dessous).
}

; --- Bouchon pour que ce fichier puisse etre lance tel quel -------------
; AutoHotkey v2 refuse de charger un script qui appelle une fonction
; inexistante, meme dans une fonction jamais appelee. Cette version
; vide permet donc de lancer ce fichier seul pour verifier qu'il
; demarre sans erreur.
; NE COPIE PAS ce bouchon dans ton script si tu as deja la vraie
; fonction nm_HandleStickerStackInterrupt (doublon interdit).
nm_HandleStickerStackInterrupt(a, b, c)
{
    Return
}


; ---------- Variante : sortir seulement dans certains cas ----------
; Si le Return ne doit se faire que parfois (et que Click("Up") doit
; s'exécuter le reste du temps), utilise une variable drapeau :
;
; doitRetourner := false
;
; try {
;     ; ... ton code ...
;     ; Pour sortir plus tard : doitRetourner := true   (au lieu de Return)
; } catch {
;     doitRetourner := true
; } finally {
;     GatherStartTime := 0
;     nm_HandleStickerStackInterrupt(1, 1, 1)
; }
;
; if (doitRetourner)
;     Return
;
; Click("Up")   ; atteint seulement si doitRetourner = false
;
; Même principe pour Break / Continue dans une boucle :
; pose un drapeau dans le finally, puis teste-le après le bloc.
; ============================================================================
