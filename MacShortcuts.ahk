; =============================================================================
;  MacShortcuts.ahk  –  macOS-Tastenkürzel unter Windows (AutoHotkey v2)
; =============================================================================
;  Die Cmd-/Windows-Taste wird per Registry (Scancode Map, siehe install.ps1)
;  als F13 (links) bzw. F14 (rechts) gemeldet. Windows sieht dadurch nie eine
;  Windows-Taste und kann Kürzel wie Win+L nicht mehr abfangen. Dieses Skript
;  macht aus F13/F14 die Mac-Cmd-Taste. Alt verhält sich wie Option.
;
;  Cmd allein antippen    -> Startmenü (wie bisher die Windows-Taste)
;  Cmd + Taste            -> Strg + Taste   (in ALLEN Programmen, auch mit Shift)
;                            z.B. Cmd+L = Adressleiste, Cmd+C/V/X/Z/A/S/F/T/W ...
;  Cmd + Shift + Z        -> Wiederholen (Strg+Y)
;  Cmd + Q                -> Programm beenden (Alt+F4)
;  Cmd + H / Cmd + M      -> Fenster minimieren
;  Cmd + Tab              -> Programmumschalter (Cmd+Shift+Tab rückwärts)
;  Cmd + Leertaste        -> Startmenü / Suche (wie Spotlight)
;  Cmd + ← / →            -> Zeilenanfang / Zeilenende   (+Shift = markieren)
;  Cmd + ↑ / ↓            -> Dokumentanfang / -ende      (+Shift = markieren)
;  Cmd + Backspace        -> bis Zeilenanfang löschen (im Explorer: Datei löschen)
;  Cmd + [ / ]            -> Zurück / Vor im Browser  (deutsches Layout: Cmd+Ü / Cmd+Ä)
;  Cmd + Option + ← / →   -> vorheriger / nächster Tab
;  Cmd + Option + I / J / C -> Entwicklertools (Browser)
;  Cmd + Option + Esc     -> Task-Manager (Sofort beenden)
;  Cmd + Option + Space   -> Explorer öffnen (wie Finder)
;  Cmd + Shift + 3/4/5    -> Bildschirmfoto ganz / Ausschnitt / Aufnahme
;  Ctrl + Cmd + Q         -> Bildschirm sperren
;  Ctrl + Cmd + F         -> Vollbild (F11)
;  Ctrl + Cmd + Space     -> Emoji-Auswahl
;  Ctrl + Cmd + ← / →     -> virtuellen Desktop wechseln
;  Option + ← / →         -> wortweise springen (+Shift = markieren)
;  Option + Backspace/Entf -> Wort löschen
;
;  Original-Windows-Kürzel:  Strg + Alt + Cmd + Taste  (= Win + Taste)
;  z.B. +E = Explorer, +R = Ausführen, +D = Desktop, +V = Zwischenablage,
;       +Pfeile = Fenster andocken.
;
;  Pausieren / Fortsetzen:  Strg + Alt + Esc  oder per Tray-Icon.
;  Im Pausenmodus verhält sich Cmd wieder wie eine normale Windows-Taste.
; =============================================================================

#Requires AutoHotkey v2.0
#SingleInstance Force
#UseHook true
InstallKeybdHook()
A_IconTip := "Mac-Shortcuts"

; ---- Als Administrator neu starten, damit die Kürzel auch in Admin-Fenstern
;      funktionieren. Lehnt man ab, läuft das Skript ohne Adminrechte weiter.
if !A_IsAdmin && !InStr(DllCall("GetCommandLine", "Str"), " /restart") {
    try {
        Run '*RunAs "' A_AhkPath '" /restart "' A_ScriptFullPath '"'
        ExitApp
    }
}

; ---- Andere laufende Kopien dieses Skripts beenden (auch aus anderen Ordnern) --
DetectHiddenWindows true
for hwnd in WinGetList("MacShortcuts.ahk ahk_class AutoHotkey") {
    if hwnd != A_ScriptHwnd
        try {
            WinClose hwnd
            WinWaitClose hwnd, , 3
        }
}
DetectHiddenWindows false

; Aufräumen: frühere Version hat Win+L per Registry deaktiviert – nicht mehr nötig.
try RegDelete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System", "DisableLockWorkstation"

; ---- Fenstergruppen ----------------------------------------------------------
GroupAdd "Explorer", "ahk_class CabinetWClass"
GroupAdd "Explorer", "ahk_class ExploreWClass"
GroupAdd "Desktop", "ahk_class Progman"
GroupAdd "Desktop", "ahk_class WorkerW"
GroupAdd "Desktop", "ahk_class Shell_TrayWnd"
GroupAdd "Terminal", "ahk_exe WindowsTerminal.exe"
GroupAdd "Terminal", "ahk_class ConsoleWindowClass"
GroupAdd "Terminal", "ahk_class mintty"

; ---- Tray-Menü / Pausieren ---------------------------------------------------
global PAUSE_ITEM := "Pausieren  (Strg+Alt+Esc)"
A_TrayMenu.Add()
A_TrayMenu.Add(PAUSE_ITEM, ToggleSuspend)
A_TrayMenu.Add("Tastenverlauf (Fehlersuche)", (*) => KeyHistory())

ToggleSuspend(*) {
    Suspend -1
    if A_IsSuspended
        A_TrayMenu.Check(PAUSE_ITEM)
    else
        A_TrayMenu.Uncheck(PAUSE_ITEM)
}

; ---- Aktionen ----------------------------------------------------------------
LockNow(*) => DllCall("LockWorkStation")

QuitApp(*) {
    if WinActive("ahk_group Desktop")    ; nicht den Herunterfahren-Dialog öffnen
        return
    Send "!{F4}"
}

MinimizeWin(*) {
    try WinMinimize "A"
}

RunExplorer(*) => Run("explorer.exe")

; Tastenkürzel: Schlüssel = Modifikatoren (^ Strg, ! Option/Alt, + Shift) + Taste.
; Wert = Tasten, die gesendet werden, oder eine Funktion.
global Actions := Map(
    "q", QuitApp,
    "h", MinimizeWin,
    "m", MinimizeWin,
    "+z", "^y",
    "Space", "^{Esc}",
    "^Space", "#{vkBE}",
    "!Space", RunExplorer,
    "^q", LockNow,
    "^f", "{F11}",
    "+3", "#{PrintScreen}",
    "+4", "#+s",
    "+5", "#+r",
    "!Esc", "^+{Esc}",
    "!i", "^+i",
    "!j", "^+j",
    "!c", "^+c",
    "!Left", "^+{Tab}",
    "!Right", "^{Tab}",
    "Left", "{Home}",
    "Right", "{End}",
    "+Left", "+{Home}",
    "+Right", "+{End}",
    "Up", "^{Home}",
    "Down", "^{End}",
    "+Up", "^+{Home}",
    "+Down", "^+{End}",
    "^Left", "^#{Left}",
    "^Right", "^#{Right}",
    "Backspace", "+{Home}{Backspace}",
    "SC01A", "!{Left}",          ; Cmd+[  (DE: Cmd+Ü)  -> Zurück
    "+SC01A", "^+{Tab}"          ; Cmd+Shift+[        -> vorheriger Tab
)
; Cmd+] -> Vor. Auf deutschem Layout liegt dort "+" (Zoom), dann stattdessen Cmd+Ä.
global FWD_KEY := GetKeyVK("SC01B") != 0xBB ? "SC01B" : "SC028"
Actions[FWD_KEY] := "!{Right}"
Actions["+" FWD_KEY] := "^{Tab}"

global ExplorerActions := Map(
    "Backspace", "{Delete}",     ; in den Papierkorb
    "Up", "!{Up}",               ; übergeordneter Ordner
    "Down", "{Enter}"            ; öffnen
)

global TerminalActions := Map(   ; kopieren statt Strg+C (= Abbrechen)
    "c", "^+c", "v", "^+v", "t", "^+t", "w", "^+w", "f", "^+f", "n", "^+n"
)

RunAction(a) {
    if Type(a) = "String"
        Send a
    else
        a()
}

; Wird für jede Taste aufgerufen, die zusammen mit Cmd gedrückt wird.
CmdKey(key, *) {
    ctrl  := GetKeyState("Ctrl")
    alt   := GetKeyState("Alt")
    shift := GetKeyState("Shift")
    combo := (ctrl ? "^" : "") (alt ? "!" : "") (shift ? "+" : "") key

    if ctrl && alt {                               ; Strg+Alt+Cmd = Original Win+Taste
        if key = "l"
            return LockNow()
        return Send("#" (shift ? "+" : "") "{" key "}")
    }
    if WinActive("ahk_group Terminal") && TerminalActions.Has(combo)
        return RunAction(TerminalActions[combo])
    if (WinActive("ahk_group Explorer") || WinActive("ahk_group Desktop")) && ExplorerActions.Has(combo)
        return RunAction(ExplorerActions[combo])
    if Actions.Has(combo)
        return RunAction(Actions[combo])
    Send "{Blind}^{" key "}"                       ; Standard: Cmd = Strg
}

; ---- Hotkeys für Cmd (F13 = linke, F14 = rechte Cmd-Taste) -------------------
keys := StrSplit("abcdefghijklmnopqrstuvwxyz0123456789")
; Satzzeichen-Tasten nach Position (funktioniert mit jedem Tastaturlayout)
for sc in ["SC00C", "SC00D", "SC01A", "SC01B", "SC027", "SC028", "SC029",
           "SC02B", "SC033", "SC034", "SC035", "SC056"]
    keys.Push(sc)
for k in ["Left", "Right", "Up", "Down", "Backspace", "Delete", "Enter", "Space", "Esc"]
    keys.Push(k)

HotIf()
for prefix in ["F13", "F14"]
    for k in keys
        Hotkey prefix " & " k, CmdKey.Bind(k)

; Cmd allein antippen -> Startmenü
F13::Send "^{Esc}"
F14::Send "^{Esc}"

; Cmd+Tab -> Programmumschalter (Cmd halten, Tab mehrfach drücken)
#HotIf GetKeyState("Shift")
F13 & Tab::ShiftAltTab
F14 & Tab::ShiftAltTab
#HotIf
F13 & Tab::AltTab
F14 & Tab::AltTab

; ---- Textnavigation (Option = Alt) -------------------------------------------
!Left::Send "^{Left}"
!Right::Send "^{Right}"
!+Left::Send "^+{Left}"
!+Right::Send "^+{Right}"
!Backspace::Send "^{Backspace}"
!Delete::Send "^{Delete}"

; ---- Pausenmodus: Cmd verhält sich wie eine normale Windows-Taste -------------
#SuspendExempt
^!Esc::ToggleSuspend()
#HotIf A_IsSuspended
*F13::Send "{Blind}{LWin down}"
*F13 up::Send "{Blind}{LWin up}"
*F14::Send "{Blind}{RWin down}"
*F14 up::Send "{Blind}{RWin up}"
#HotIf
#SuspendExempt false
