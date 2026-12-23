#Requires AutoHotkey v2.0
#SingleInstance Force

; ============================================================================
; MACRO BLUE HIVE OPTIMISEE (Bee Swarm Simulator, AutoHotkey v2)
;
; Touches :
;   F6  Demarrer / arreter le farm (rotation sur les champs bleus)
;   F7  Categorie FAST PLANTEUR on/off (voir ci-dessous)
;   F8  Pause / reprise (Suspend)
;   F9  Quitter la macro
;
; FAST PLANTEUR (nouveaute) :
;   Avant : 1 planteur pose, puis reset pour aller poser le suivant
;           (3 resets pour 3 planteurs).
;   Maintenant : les 3 planteurs sont poses pendant UNE SEULE rotation
;   de recolte, aux champs definis dans PlanterByField, sans aucun
;   retour ruche entre les deux. Le seul "home" a lieu en toute fin
;   de rotation.
;   Pour la Blue Hive, les 3 planteurs par defaut sont :
;     - Blue Clay   -> Blue Flower (nectar Refreshing : convert bleu)
;     - Petal/Plenty-> Bamboo      (nectar Comforting : pollen bleu)
;     - Hydroponic  -> Pine Tree   (nectar Comforting, champ 100% bleu)
;   (slots de barre d'outils a adapter dans la config ci-dessous)
;
; SCROLL RAPIDE :
;   - delai entre crans de scroll reduit (ScrollDelayMs, 35 ms par defaut
;     au lieu des ~120 ms habituels) ;
;   - la macro connait le slot courant et ne scrolle QUE le delta utile,
;     dans le sens le plus court (la barre d'outils boucle) ;
;   - option UseNumberKeys : selection directe au clavier (touches 1-0),
;     aucun scroll du tout.
;
; A CALIBRER dans la config (ce sont les seuls reglages lies a ton perso) :
;   - les slots de ta barre d'outils (GatherSlot, PlanterByField) ;
;   - les trajets Routes (touches + durees entre les champs) ;
;   - les durees de recolte par champ (GatherMsByField).
;
; Verif rapide sans jouer : lance le script avec l'argument --selftest,
; il execute ses auto-tests, ecrit macro-selftest.log et se termine
; (code 0 si tout passe). Utile aussi en CI.
; ============================================================================

SendMode("Event")
SetKeyDelay(25, 25)
SetMouseDelay(15)

; ---------------- Configuration ----------------
GatherSlot := 1                      ; slot de l'outil de recolte
HotbarSize := 10                     ; nombre de slots (barre Roblox : 10)
ScrollDelayMs := 35                  ; delai entre crans de scroll (rapide)
ScrollSettleMs := 50                 ; pause apres le scroll, avant le clic
UseNumberKeys := false               ; true = selection directe 1-0 (pas de scroll)
PlanterClickMs := 120                ; duree du clic pour poser un planteur
DefaultGatherMs := 45000             ; duree de recolte par champ par defaut

; Rotation Blue Hive (ordre des champs, modifiable)
BlueFields := ["Blue Flower", "Bamboo", "Pine Tree", "Mountain Top", "Coconut"]

; Fast Planteur : champ -> slot du planteur a poser dans ce champ.
; Les 3 entrees ci-dessous = les 3 planteurs poses en 1 rotation.
PlanterByField := Map(
    "Blue Flower", 9,    ; Blue Clay Planter
    "Bamboo", 10,        ; Petal Planter (ou Planter of Plenty)
    "Pine Tree", 8       ; Hydroponic Planter
)

; Durees de recolte personnalisees (optionnel, sinon DefaultGatherMs)
GatherMsByField := Map(
    "Pine Tree", 60000
)

; Trajets depuis le spawn/ruche : sequences de touches maintenues.
; Durees INDICATIVES : calibre-les selon ta vitesse de deplacement.
Routes := Map(
    "Blue Flower", [["w", 800]],
    "Bamboo", [["w", 1500], ["d", 700], ["w", 1000]],
    "Pine Tree", [["w", 1800], ["a", 800], ["w", 1200]],
    "Mountain Top", [["w", 2000], ["d", 900], ["w", 2500]],
    "Coconut", [["w", 1600], ["a", 700], ["w", 1800]]
)

; Motif de souris pendant la recolte (boucle fermee : somme nulle,
; la souris revient au point de depart a chaque cycle)
GatherOffsets := [[80, 0], [0, 50], [-80, 0], [0, -50], [-40, -25], [40, 25]]

; ---------------- Etat ----------------
FarmActive := false
FarmRunning := false
FastPlanterOn := true                ; categorie Fast Planteur active par defaut
Paused := false
GatherStartTime := 0
StickerInterruptPending := false
CurrentSlot := 1                     ; slot actuellement selectionne (connu de la macro)
SelfChecks := 0
SelfFailures := 0
LogPathSelfTest := A_ScriptDir . "\macro-selftest.log"

; ---------------- Self-test (argument --selftest) ----------------
if (HasSelfTestArg()) {
    SelfTest()
}

; ---------------- Touches ----------------
F6:: {
    global FarmActive, FarmRunning
    FarmActive := !FarmActive
    if (FarmActive) {
        ShowStatus("Farm lance")
        if (!FarmRunning)
            SetTimer(FarmLoop, -10)
    } else {
        ShowStatus("Farm arrete")
    }
}

F7:: {
    global FastPlanterOn
    FastPlanterOn := !FastPlanterOn
    ShowStatus(FastPlanterOn ? "Fast Planteur : ON (3 planteurs / rotation, sans reset)" : "Fast Planteur : OFF")
}

#SuspendExempt true
F8:: {
    global Paused
    Paused := !Paused
    Suspend(Paused)
    ShowStatus(Paused ? "Pause" : "Reprise")
}
#SuspendExempt false

F9:: {
    ExitApp()
}

; ---------------- Fonctions utilitaires ----------------

HasSelfTestArg()
{
    for arg in A_Args {
        if (arg = "--selftest")
            return true
    }
    return false
}

MacroLog(text)
{
    global LogPathSelfTest
    FileAppend(text . "`n", LogPathSelfTest, "UTF-8")
}

AssertTrue(condition, label)
{
    global SelfChecks, SelfFailures
    SelfChecks += 1
    if (condition) {
        MacroLog("PASS : " . label)
    } else {
        SelfFailures += 1
        MacroLog("FAIL : " . label)
    }
}

ShowStatus(text)
{
    TrayTip(text, "Macro Blue Hive")
}

ListHas(list, value)
{
    for v in list {
        if (v = value)
            return true
    }
    return false
}

; Delta de scroll le plus court entre deux slots (la barre boucle).
; Positif = WheelDown, negatif = WheelUp, a egalite on part vers l'avant.
SlotDelta(fromSlot, toSlot, total)
{
    if (fromSlot = toSlot)
        return 0
    fwd := Mod(toSlot - fromSlot, total)
    if (fwd < 0)
        fwd += total
    back := fwd - total
    return (fwd <= -back) ? fwd : back
}

; Selectionne un slot de la barre d'outils, en scrollant le moins
; possible et le plus vite possible (ou directement au clavier).
ScrollToSlot(target)
{
    global CurrentSlot, HotbarSize, ScrollDelayMs, ScrollSettleMs, UseNumberKeys
    if (UseNumberKeys) {
        key := (target = 10) ? "0" : ("" . target)
        SendEvent(key)
        CurrentSlot := target
        Sleep(ScrollSettleMs)
        return
    }
    delta := SlotDelta(CurrentSlot, target, HotbarSize)
    if (delta > 0) {
        Loop delta {
            SendEvent("{WheelDown}")
            Sleep(ScrollDelayMs)
        }
    } else if (delta < 0) {
        Loop Abs(delta) {
            SendEvent("{WheelUp}")
            Sleep(ScrollDelayMs)
        }
    }
    CurrentSlot := target
    Sleep(ScrollSettleMs)
}

; ---------------- Deplacement ----------------

WalkKey(key, ms)
{
    global FarmActive
    SendEvent("{" . key . " Down}")
    try {
        elapsed := 0
        while (elapsed < ms && FarmActive) {
            Sleep(25)
            elapsed += 25
        }
    } finally {
        SendEvent("{" . key . " Up}")
    }
}

TravelTo(field)
{
    global Routes, FarmActive
    if (!Routes.Has(field))
        return false
    for seg in Routes[field] {
        if (!FarmActive)
            return false
        WalkKey(seg[1], seg[2])
    }
    return FarmActive
}

; ---------------- Actions de farm ----------------

; Pose le planteur du slot donne, puis revient a l'outil de recolte.
UsePlanter(slot)
{
    global PlanterClickMs, GatherSlot
    ScrollToSlot(slot)
    MouseDown("Left")
    Sleep(PlanterClickMs)
    MouseUp("Left")
    ScrollToSlot(GatherSlot)
}

GatherDuration(field)
{
    global GatherMsByField, DefaultGatherMs
    if (GatherMsByField.Has(field))
        return GatherMsByField[field]
    return DefaultGatherMs
}

GatherField(field, durationMs)
{
    global FarmActive, GatherOffsets
    MouseDown("Left")
    try {
        idx := 1
        elapsed := 0
        while (elapsed < durationMs && FarmActive) {
            o := GatherOffsets[idx]
            MouseMove(o[1], o[2], 0, "R")
            Sleep(60)
            elapsed += 60
            idx := Mod(idx, GatherOffsets.Length) + 1
        }
    } finally {
        MouseUp("Left")
    }
}

; Retour ruche via reset personnage (commande chat /reset).
; Alternative possible : bouton Reset du menu, a adapter si besoin.
GoHome()
{
    SendEvent("{Enter}")
    Sleep(150)
    SendEvent("/reset")
    Sleep(150)
    SendEvent("{Enter}")
    Sleep(2600)
}

; Interruption Sticker Stack (meme signature que dans ton script d'origine).
nm_HandleStickerStackInterrupt(a, b, c)
{
    global GatherStartTime, StickerInterruptPending
    GatherStartTime := 0
    StickerInterruptPending := false
}

; ---------------- Rotation ----------------

; Construit la rotation complete : pour chaque champ bleu, trajet,
; planteur eventuel (Fast Planteur), recolte. Le retour ruche n'est
; qu'en toute fin : les 3 planteurs sont donc poses en 1 rotation.
BuildRotationPlan()
{
    global BlueFields, FastPlanterOn, PlanterByField
    plan := []
    for field in BlueFields {
        plan.Push(["travel", field, 0])
        if (FastPlanterOn && PlanterByField.Has(field))
            plan.Push(["planter", field, PlanterByField[field]])
        plan.Push(["gather", field, 0])
    }
    plan.Push(["home", "", 0])
    return plan
}

FarmLoop()
{
    global FarmActive, FarmRunning, GatherStartTime, StickerInterruptPending
    FarmRunning := true
    while (FarmActive) {
        GatherStartTime := A_TickCount
        plan := BuildRotationPlan()
        for step in plan {
            if (!FarmActive)
                break
            action := step[1]
            field := step[2]
            if (action = "travel") {
                TravelTo(field)
            } else if (action = "planter") {
                UsePlanter(step[3])
            } else if (action = "gather") {
                GatherField(field, GatherDuration(field))
            } else if (action = "home") {
                GoHome()
            }
            if (action = "gather" && StickerInterruptPending) {
                nm_HandleStickerStackInterrupt(1, 1, 1)
            }
        }
    }
    FarmRunning := false
}

; ---------------- Self-test ----------------

SelfTest()
{
    global SelfChecks, SelfFailures, FastPlanterOn, BlueFields, PlanterByField
    global GatherSlot, ScrollDelayMs, LogPathSelfTest, GatherStartTime, StickerInterruptPending

    SelfChecks := 0
    SelfFailures := 0
    try FileDelete(LogPathSelfTest)
    MacroLog("=== Self-test macro-blue-hive ===")

    ; Scroll rapide : delta minimal dans le bon sens
    AssertTrue(SlotDelta(2, 9, 10) = -3, "SlotDelta 2->9 = -3 (scroll arriere, plus court)")
    AssertTrue(SlotDelta(9, 2, 10) = 3, "SlotDelta 9->2 = 3 (boucle avant)")
    AssertTrue(SlotDelta(5, 5, 10) = 0, "SlotDelta 5->5 = 0 (aucun scroll)")
    AssertTrue(SlotDelta(1, 10, 10) = -1, "SlotDelta 1->10 = -1")
    AssertTrue(SlotDelta(10, 1, 10) = 1, "SlotDelta 10->1 = 1")
    AssertTrue(SlotDelta(3, 7, 10) = 4, "SlotDelta 3->7 = 4")
    AssertTrue(SlotDelta(1, 6, 10) = 5, "SlotDelta 1->6 = 5 (egalite : avant)")
    AssertTrue(ScrollDelayMs <= 60, "Scroll rapide : delai entre crans <= 60 ms (config=" . ScrollDelayMs . " ms)")

    ; Fast Planteur ON : 3 planteurs en 1 rotation, home seulement a la fin
    FastPlanterOn := true
    plan := BuildRotationPlan()
    planterCount := 0
    travelCount := 0
    gatherCount := 0
    homeIdx := 0
    planterMaxIdx := 0
    planterFields := []
    for idx, step in plan {
        if (step[1] = "planter") {
            planterCount += 1
            planterMaxIdx := idx
            planterFields.Push(step[2])
        } else if (step[1] = "travel") {
            travelCount += 1
        } else if (step[1] = "gather") {
            gatherCount += 1
        } else if (step[1] = "home") {
            homeIdx := idx
        }
    }
    AssertTrue(planterCount = 3, "Fast Planteur ON : exactement 3 planteurs dans la rotation")
    AssertTrue(homeIdx > 0 && planterMaxIdx < homeIdx, "Les 3 planteurs sont poses avant le retour ruche (1 rotation, aucun reset entre eux)")
    AssertTrue(travelCount = BlueFields.Length && gatherCount = BlueFields.Length, "Rotation : 1 trajet + 1 recolte par champ bleu (" . BlueFields.Length . " champs)")
    fieldsOk := (planterFields.Length = PlanterByField.Count)
    for k, v in PlanterByField {
        if (!ListHas(planterFields, k))
            fieldsOk := false
    }
    AssertTrue(fieldsOk, "Les planteurs poses sont exactement ceux de PlanterByField")

    ; Fast Planteur OFF : aucun planteur
    FastPlanterOn := false
    planOff := BuildRotationPlan()
    offCount := 0
    for step in planOff {
        if (step[1] = "planter")
            offCount += 1
    }
    AssertTrue(offCount = 0, "Fast Planteur OFF : aucun planteur dans la rotation")
    FastPlanterOn := true

    ; Config des slots coherente
    slotOk := (GatherSlot >= 1 && GatherSlot <= HotbarSize)
    seenSlots := Map()
    for k, slot in PlanterByField {
        if (slot < 1 || slot > HotbarSize || slot = GatherSlot || seenSlots.Has(slot))
            slotOk := false
        seenSlots[slot] := true
    }
    AssertTrue(slotOk, "Config slots : planteurs entre 1 et " . HotbarSize . ", distincts et differents du slot recolte")

    ; Handler d'interruption Sticker Stack (signature d'origine 1,1,1)
    GatherStartTime := 12345
    StickerInterruptPending := true
    nm_HandleStickerStackInterrupt(1, 1, 1)
    AssertTrue(GatherStartTime = 0 && !StickerInterruptPending, "Handler sticker stack (1,1,1) : GatherStartTime reset et flag efface")

    MacroLog("Resultat : " . SelfChecks . " verifications, " . SelfFailures . " echec(s).")
    MacroLog(SelfFailures = 0 ? "TOUS LES TESTS PASSENT" : "DES TESTS ONT ECHOUE")
    ExitApp(SelfFailures > 0 ? 1 : 0)
}
