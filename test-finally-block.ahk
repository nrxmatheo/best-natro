#Requires AutoHotkey v2.0
#SingleInstance Force

; ============================================================================
; TEST REEL de la correction "Jumps cannot exit a FINALLY block."
;
; Lance ce fichier avec AutoHotkey v2 :
;   - il s'execute tout seul (aucune fenetre),
;   - il ecrit le detail dans test-result.log (a cote de ce fichier),
;   - il se termine avec le code de sortie 0 si tout passe, 1 sinon.
;
; Les 3 verifications rejouent le motif corrige de fix-finally-block.ahk,
; avec nm_HandleStickerStackInterrupt remplace par un "journal" qui note
; ses appels, pour pouvoir verifier que le finally s'execute bien.
; ============================================================================

GatherStartTime := 0
InterruptCalls := ""
ClickSimule := false
Checks := 0
Failures := 0
LogPath := A_ScriptDir . "\test-result.log"

try FileDelete(LogPath)
WriteLog("=== Test du bloc finally corrige ===")

RunAllTests()

; Les definitions de fonctions sont en dessous : en AutoHotkey, les
; fonctions sont chargees avant la section auto-execute, on peut donc
; les appeler ci-dessus.

RunAllTests()
{
    global Checks, Failures

    ; --- Test 1 : le motif corrige (Return apres le finally) ---
    TestRetourApresFinally()
    Check(GatherStartTime = 0, "Test 1 : GatherStartTime remis a 0 dans le finally")
    Check(InterruptCalls = "1,1,1;", "Test 1 : nm_HandleStickerStackInterrupt(1,1,1) appele une fois")
    Check(ClickSimule = false, "Test 1 : Click simule NON atteint apres le Return")

    ; --- Test 2 : un Return dans le try execute quand meme le finally ---
    TestReturnDansTry()
    Check(GatherStartTime = 0, "Test 2 : finally execute malgre le Return dans le try")
    Check(InterruptCalls = "1,1,1;", "Test 2 : nm_HandleStickerStackInterrupt(1,1,1) appele une fois")

    ; --- Test 3 : variante avec drapeau (Click atteint si pas de retour) ---
    TestVarianteDrapeau()
    Check(GatherStartTime = 0, "Test 3 : GatherStartTime remis a 0 dans le finally")
    Check(InterruptCalls = "1,1,1;", "Test 3 : nm_HandleStickerStackInterrupt(1,1,1) appele une fois")
    Check(ClickSimule = true, "Test 3 : Click simule atteint quand aucun retour demande")

    WriteLog("Resultat : " . Checks . " verifications, " . Failures . " echec(s).")
    WriteLog(Failures = 0 ? "TOUS LES TESTS PASSENT" : "DES TESTS ONT ECHOUE")
    ExitApp(Failures > 0 ? 1 : 0)
}

; ----------------------------------------------------------------------------
; Test 1 : copie du motif corrige de fix-finally-block.ahk.
; Le Return est APRES le bloc finally -> autorise.
; ----------------------------------------------------------------------------
TestRetourApresFinally()
{
    global GatherStartTime, InterruptCalls, ClickSimule
    GatherStartTime := 12345
    InterruptCalls := ""
    ClickSimule := false

    try {
        placeholder := 1        ; corps du try (remplace ton code d'origine)
    } catch {
        WriteLog("FAIL inattendu : exception attrapee par le catch du test 1")
    } finally {
        GatherStartTime := 0
        nm_HandleStickerStackInterrupt(1, 1, 1)
    }

    ; Le Return sort de la fonction avant la fin du bloc : c'est pour
    ; cela que Click("Up") (ligne d'origine) n'est jamais atteint.
    ; Ne pas remettre de code apres ce Return : AutoHotkey v2 refuse
    ; de charger un script contenant du code inaccessible.
    Return
}

; ----------------------------------------------------------------------------
; Test 2 : un Return dans le try est autorise, le finally s'execute avant.
; ----------------------------------------------------------------------------
TestReturnDansTry()
{
    global GatherStartTime, InterruptCalls
    GatherStartTime := 999
    InterruptCalls := ""

    try {
        Return
    } finally {
        GatherStartTime := 0
        nm_HandleStickerStackInterrupt(1, 1, 1)
    }

    GatherStartTime := -1       ; jamais atteint
}

; ----------------------------------------------------------------------------
; Test 3 : variante avec variable drapeau (voir fix-finally-block.ahk).
; ----------------------------------------------------------------------------
TestVarianteDrapeau()
{
    global GatherStartTime, InterruptCalls, ClickSimule
    GatherStartTime := 555
    InterruptCalls := ""
    ClickSimule := false
    doitRetourner := false

    try {
        placeholder := 1        ; aucun retour demande cette fois
    } catch {
        doitRetourner := true
    } finally {
        GatherStartTime := 0
        nm_HandleStickerStackInterrupt(1, 1, 1)
    }

    if (doitRetourner)
        Return

    ClickSimule := true         ; simule Click("Up") : atteint ici
}

; ----------------------------------------------------------------------------
; Faux nm_HandleStickerStackInterrupt : note chaque appel dans InterruptCalls
; au lieu d'agir sur le jeu.
; ----------------------------------------------------------------------------
nm_HandleStickerStackInterrupt(a, b, c)
{
    global InterruptCalls
    InterruptCalls .= a . "," . b . "," . c . ";"
}

Check(condition, label)
{
    global Checks, Failures
    Checks += 1
    if (condition)
        WriteLog("PASS : " . label)
    else {
        Failures += 1
        WriteLog("FAIL : " . label)
    }
}

WriteLog(text)
{
    global LogPath
    FileAppend(text . "`n", LogPath, "UTF-8")
}
