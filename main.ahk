; ============================================================
;  Visage.ahk  -  AutoHotkey v2
;  Combined Visage + former Agfa script + mouse jiggler
;  + Visage bar (copy link to Teams, workspace save / restore)
;  Single workstation: Visage (vsclient.exe) + PowerScribe 360
;  1.20.3: test release for the 1.20.2 load test - no behavior change.
;  1.20.2: the updater load-tests a downloaded version (AutoHotkey
;          /validate) and skips it if it would not start (UNTESTED).
;  1.20.1: live update test only - no behavior change from 1.20.0.
;  Rev 20 (version 1.20.0): AUTO-UPDATE from GitHub Pages
;          (kmunawa1.github.io/ahk). Checks 15 s after launch and every
;          4 h; a newer version installs only after 5 min with no mouse /
;          keyboard input, then the script reloads. Ctrl+Alt+U = check
;          and install now. Live file name is fixed: Visage.ahk.
;          Trinity password is no longer in the script: it is asked once
;          per computer and saved in %AppData%\VisageLogins.ini. Login
;          picker gains "Set password..." to change it.
;  Rev 19: Button 1 swapped - single = soft tissue,
;          double = default W/L. Right monitor split PowerScribe 55% /
;          Hyperspace 45% (was 66 / 34).
;  Rev 18: Restore ALWAYS uses the default layout - saved layouts are no
;          longer used, and the Save button is gone. Microsoft Edge added
;          to the default: left monitor, bottom third. New bar button
;          (right of Restore) picks Portrait / Portrait (flipped) for the
;          left-most monitor, remembered per computer; the script also
;          turns that monitor back to portrait when it starts. Restore
;          only moves windows. Bar is now shown at all times.
;  Rev 17: DEFAULT LAYOUT. Restore on a computer / monitor setup with no
;          saved layout now puts the windows in a built-in default
;          (left monitor: worklist top, study navigator middle, reports
;          bottom; right monitor: PowerScribe top, Hyperspace bottom)
;          instead of saying "no saved layout". A window missing from a
;          saved layout also goes to its default spot. Shift+click
;          Restore = apply the default even when a layout is saved.
;          Proportions are in WS_DEFAULT (config) - estimates from photos.
;  Rev 16: Fields keeper hands-off after your own click on another pane
;          button cut from 30 s to 5 s.
;  Rev 15: POWERSCRIBE FIELDS KEEPER built in (was the standalone
;          PS_FieldsKeeper.ahk v4, tested working 11/17). PowerScribe
;          sometimes opens a report with its left pane on Attachments /
;          Quality Check; once a second the script finds the Fields
;          button (by its icon - it moves with study type) and, if it
;          isn't selected, clicks it with the mouse locked ~50 ms, then
;          puts the mouse, cursor and window back. Holds off while a
;          mouse button is down, within 0.3 s of a keystroke, while the
;          mouse is over the pane, and while the script itself is
;          sending a key to PowerScribe. Your own click on another pane
;          button = hands off 5 s (rev 16) or until the next sign.
;          Setup built in. Win+F9 = redo setup on a station that looks
;          different. Win+F10 = keeper on/off. Tooltips off (PSF_DEBUG).
;  Rev 12: The orange highlight color now defaults to 0xE57F19 (the
;          value calibrated on 11/16), so no Win+F8 is needed on a new
;          workstation. Win+F8 still recalibrates; a recalibrated color
;          is saved on that computer and used there instead.
;  Rev 11: W/L presets click into the viewport under the cursor ONLY if
;          that viewport is not the active one (no orange highlight
;          around it). The click only happens over a Visage VIEWER
;          window (never the worklist, study navigator or reports).
;          11/16 update: "Viewport: ..." test tooltip turned off (VP_DEBUG).
;  Rev 10: Study window now matched by "Study Navigator" / "Study Browser"
;          anywhere in the title. Real title is "Study Navigator (PATIENT)",
;          so the old "(Study Navigator)" pattern never matched.
;  Rev 9: Fix launch error "local variable has not been assigned a value
;         (target)" in the startup self-install when no shortcut exists yet.
;  Rev 8: Startup self-install. On every launch the script points one
;         shortcut in the Windows Startup folder at THIS file, so the
;         last version you ran is the one that starts at login. Warns if
;         other AutoHotkey scripts also start at login.
;  Rev 7: Link bar restyled to Visage's dark button colors and gains
;         Save / Restore buttons. Save stores window positions for
;         PowerScribe, Visage worklist, study window, diagnostic reports
;         and Hyperspace. Restore puts them back, and first brings Visage
;         back from minimized (Win+D) and re-maximizes the Barco viewer.
;  Rev 6: Wheel tilt-left undo fires once per tilt (TILT_GAP_MS).
;  Rev 5: PowerScribe dictate (F4) / sign (F12) use SendEvent with all
;         pauses at 0 (tested working, no lag).
; ============================================================
;
;  RAZER NAGA SIDE GRID (Synapse sends F13-F24)
;  Row 1:  1=F13  2=F17  3=F21
;  Row 2:  4=F14  5=F18  6=F22
;  Row 3:  7=F15  8=F19  9=F23
;  Row 4: 10=F16 11=F20 12=F24
;  Top:   M1=Shift+F13   M2=Shift+F14
;
;  Btn  Key     Single press            Double press
;  1    F13     Soft tissue (2)         Default W/L (0)
;  4    F14     Bone (1)                -
;  7    F15     Liver (7)               Brain (4)
;  10   F16     Lung (3)                -
;  2    F17     Delete                  -
;  5    F18     Next image set (N)      -
;  8    F19     Prev image set (Sh+N)   -
;  11   F20     HOLD = Alt (localizer:  Default navigation (F1)
;               hold + click)
;  3    F21     PS dictate (F4) [cmd]   -
;  6    F22     PS next field (Tab)     -
;  9    F23     PS prev field (Sh+Tab)  -
;  12   F24     -                       PS sign (F12) [cmd]
;  M1   +F13    Measure (d)             -
;  M2   +F14    ROI (r)                 Volume ROI (Shift+Q)
;  Tilt L       PS undo (Ctrl+Z)
;  Tilt R       Next image set (N) - TEMPORARY, to be reassigned
;
;  W/L PRESETS (buttons 1, 4, 7, 10): if the viewport under the cursor
;  is not the active (orange) one, the script clicks it first, then
;  sends the preset. The orange color defaults to 0xE57F19; Win+F8
;  recalibrates it only if a workstation ever shows a different orange.
;
;  VISAGE BAR (always visible, draggable via grip):
;  [grip] [Copy Link] [Restore] [Portrait v]
;  Copy Link -> Visage Ctrl+Shift+C -> Teams -> Paste Link / X
;    Paste mode auto-resets after 2 min.
;  Restore -> un-minimizes Visage (after Win+D), re-maximizes the Barco
;             viewer, then puts the other windows in the DEFAULT layout
;             (WS_DEFAULT in the config). Same on every workstation.
;  Portrait v -> menu: Portrait / Portrait (flipped) for the left-most
;             monitor. Label shows its current setting. The choice is
;             remembered for this computer and re-applied at startup if
;             someone leaves that monitor in landscape.
;
;  POWERSCRIBE FIELDS KEEPER: automatic. Win+F10 = on/off.
;  Win+F9 = set up again on a station where it never finds Fields
;  (Fields selected, cursor on the middle of the Fields icon, Win+F9,
;  then move the mouse up into the report text).
;
;  Ctrl+Shift+C = Google search of selection (EXCEPT in Visage,
;  where it passes through as Visage's copy-study-link).
;  Win+Esc = exit script.  Jiggler is always on.
;  Ctrl+Alt+U = check for a script update now (installs right away).
; ============================================================

#Requires AutoHotkey v2.0
#SingleInstance Force

; v2: hooks are installed with functions, not directives
InstallKeybdHook()
InstallMouseHook()

; ---------------- CONFIG ----------------
; ---- Auto-update (rev 20) ----
; @@AHK-AUTOUPDATE@@  <- marker line. The updater refuses any download without it.
SCRIPT_VERSION := "1.20.3"     ; bump this AND version.txt on every release
GITHUB_USER    := "kmunawa1"
GITHUB_REPO    := "ahk"
; GitHub Pages only. raw.githubusercontent.com is blocked on the hospital
; network (2026-12-10); api.github.com is rate-limited per hospital IP.
AU_BASE_URL    := "https://" GITHUB_USER ".github.io/" GITHUB_REPO "/"
AU_CHECK_MS    := 4 * 3600000  ; periodic check: every 4 h
AU_IDLE_MS     := 300000       ; auto install only after 5 min with no physical input
AU_RETRY_MS    := 180000       ; while waiting for idle, look again every 3 min
AU_INI         := A_AppData "\VisageUpdate.ini"
AU_Busy        := false        ; a check / install is running
AU_PendingVer  := ""           ; newer version downloaded, waiting for idle
AU_PendingCode := ""

VISAGE_EXE := "ahk_exe vsclient.exe"
VISAGE_PROC := "vsclient.exe"
PS_EXE     := "ahk_exe Nuance.PowerScribe360.exe"
TEAMS_EXE  := "ahk_exe ms-teams.exe"
DOUBLE_MS  := 300              ; double-press window (starting guess)
IDLE_THRESHOLD_MS := 600000    ; jiggler: 10 min of no physical input
LINK_TIMEOUT_MS   := 120000    ; link bar: paste mode resets after 2 min
BAR_INI := A_AppData "\VisageLinkBar.ini"
TILT_GAP_MS := 400             ; wheel tilt: quiet time that ends one tilt (starting guess)

; Active-viewport check for W/L presets (rev 11, default color rev 12)
VP_INI := A_AppData "\VisageViewport.ini"
VP_DEFAULT_COLOR := "0xE57F19" ; Visage's orange, calibrated 11/16. Used unless Win+F8 saved another on this computer.
VP_COLOR := IniRead(VP_INI, "Highlight", "color", VP_DEFAULT_COLOR)
if (VP_COLOR = "")
    VP_COLOR := VP_DEFAULT_COLOR
VP_VARIATION   := 25           ; allowed difference per color channel (0-255)
VP_CONFIRM_PX  := 15           ; orange must continue this far along the border to count
VP_CLICK_GUARD_MS := 500       ; no script click this soon after any click (avoids double-click maximize)
VP_SETTLE_MS   := 50           ; pause after the click, before the W/L key
VP_DEBUG       := false        ; true = tooltip says what the check decided on each W/L press (for testing)
LastPhysClick   := 0
LastScriptClick := 0

; Bar look - colors Sami sampled from Visage's worklist preset buttons (hex RGB)
BAR_BORDER     := "303030"     ; 1px outline and gaps between buttons
BAR_FACE       := "525252"     ; button face
BAR_FACE_HOVER := "5E5E5E"     ; button face while the mouse is over it
BAR_TEXT       := "FFFFFF"     ; labels
BAR_GRIP       := "9A9A9A"     ; drag grip
BAR_MAIN_W     := 90           ; Copy Link button width
BAR_ORIENT_W   := 76           ; orientation button width
BAR_W := 243, BAR_H := 26      ; bar client size (rev 18: Save removed, orientation added)

; PowerScribe command timing (dictate / sign).
; Rev 4 used 100 / 50 / 200 (worked, but laggy). Rev 5 = 0 / 0 / 0 with
; SendEvent, matching the old v1 script. If dictate/sign misfire, raise
; RESTORE first (try 50), then SETTLE (try 30), then HOLD (try 20).
PS_CMD_SETTLE_MS  := 0         ; pause after PS becomes active, before key
PS_CMD_HOLD_MS    := 0         ; key-down duration (SendEvent still used)
PS_CMD_RESTORE_MS := 0         ; pause after key, before returning focus

; ---------------- POWERSCRIBE FIELDS KEEPER CONFIG (rev 15) ----------------
; Timings are starting guesses (worked in testing 11/17).
PSF_INI        := A_AppData "\PSFieldsKeeper.ini"
PSF_ON         := true         ; Win+F10 toggles
PSF_POLL_MS    := 1000         ; how often to check
PSF_VARIATION  := 12           ; button color: allowed difference per channel (0-255)
PSF_ICON_VAR   := 40           ; icon pixels: allowed difference per channel
PSF_ICON_MISS  := 0.15         ; icon match: share of icon pixels allowed to differ
PSF_ICON_SAT   := 110          ; setup: a pixel counts as "icon" if max-min channel >= this
PSF_BOX        := 32           ; size of the square captured around the icon at setup
PSF_PAUSE_MS   := 5000         ; you clicked another pane button: leave it 5 s (rev 16; was 30 s)
PSF_IDLE_MS    := 0            ; click only after this long with no mouse/keyboard input (v2.2-v3: 1500; 0 = don't wait)
PSF_TYPE_MS    := 300          ; never click within this long of your last keystroke
PSF_DEBUG      := false        ; true = tooltip each time Fields is reselected

; Saved by Win+F9. BOXX = icon box left edge, relative to PowerScribe's
; client area. MASKSTR = "dx,dy,color|..." colored icon pixels in the box.
; BGDX = button-background spot (left of the icon), x within the box.
; Built-in defaults = Kamran's workstation setup, 11/17/2026 (Fields icon
; = small red grid, 3 px from PowerScribe's left edge, selected button
; color light blue D9EBF9). A Win+F9 setup on a station overrides these.
PSF_DEF_BOXX  := 3
PSF_DEF_BGDX  := 1
PSF_DEF_COLOR := "0xD9EBF9"
PSF_DEF_MASK  := "5,11,0xFF0000|7,11,0xFF0000|9,11,0xFF0000|11,11,0xFF0000|13,11,0xFF0000|15,11,0xFF0000|17,11,0xFF0000|19,11,0xFF0000|21,11,0x800000|6,12,0xFF0000|8,12,0xFF0000|10,12,0xFF0000|12,12,0xFF0000|14,12,0xFF0000|16,12,0xFF0000|18,12,0xFF0000|20,12,0x800000|5,13,0xFF0000|20,13,0x800000|5,14,0xFF0000|8,14,0xFF0000|11,14,0xFF0000|14,14,0xFF0000|17,14,0xFF0000|20,14,0x800000|5,15,0xFF0000|8,15,0xFF0000|11,15,0xFF0000|14,15,0xFF0000|17,15,0xFF0000|20,15,0x800000|5,16,0xFF0000|10,16,0xFF0000|15,16,0xFF0000|18,16,0xFF0000|21,16,0x800000|6,17,0xFF0000|16,17,0xFF0000|21,17,0x800000|6,18,0xFF0000|16,18,0xFF0000|21,18,0x800000|6,19,0xFF0000|9,19,0xFF0000|12,19,0xFF0000|20,19,0x800000|5,20,0xFF0000|20,20,0x800000|5,21,0xFF0000|20,21,0x800000|5,22,0x800000|7,22,0x800000|9,22,0x800000|11,22,0x800000|13,22,0x800000|15,22,0x800000|17,22,0x800000|19,22,0x800000|21,22,0x800000"
PSF_BOXX  := IniRead(PSF_INI, "Fields", "boxx", PSF_DEF_BOXX)
PSF_MASKSTR := IniRead(PSF_INI, "Fields", "mask", PSF_DEF_MASK)
PSF_BGDX  := IniRead(PSF_INI, "Fields", "bgdx", PSF_DEF_BGDX)
PSF_COLOR := IniRead(PSF_INI, "Fields", "color", PSF_DEF_COLOR)
PSF_IconPts := PSF_ParseMask(PSF_MASKSTR)   ; array of [dx, dy, color]
PSF_LastRow := -1                      ; where the icon was last found (strip row)
PSF_PauseUntil := 0
PSF_Fails      := 0
PS_Busy := false               ; true while PS_Send is driving PowerScribe (keeper waits)

; Visage shortcuts. Empty string = not assigned yet (shows a tooltip).
K_WL_DEFAULT  := "0"
K_WL_SOFT     := "2"
K_WL_BONE     := "1"
K_WL_BRAIN    := "4"
K_WL_LUNG     := "3"
K_WL_LIVER    := "7"
K_ROI         := "r"
K_VOLROI      := "+q"
K_MEASURE     := "d"
K_ARROW       := "a"
K_NEXT        := "n"
K_PREV        := "+n"
K_DEFAULT_NAV := "{F1}"
K_COPY_LINK   := "^+c"

; ---------------- WORKSPACE CONFIG ----------------
; DEFAULT LAYOUT (rev 17; rev 18: the only layout Restore uses, + Edge).
; Taken from photos of the usual setup (11/24/2026); tested working.
;   [side, left, top, right, bottom]
;   side "L" = left-most monitor, "R" = right-most monitor (the Barco in
;   the middle is never touched). Numbers are fractions of that monitor's
;   work area (taskbar excluded): 0 = left/top edge, 1 = right/bottom edge.
; Needs 3 or more monitors; with fewer, Restore moves nothing.
; Edge and Diagnostic Reports overlap (63-100% vs 67-100%); whichever was
; in front before Restore stays in front.
WS_DEFAULT := Map(
    "Worklist",          ["L", 0, 0,    1, 0.33],
    "StudyNavigator",    ["L", 0, 0.33, 1, 0.63],
    "DiagnosticReports", ["L", 0, 0.63, 1, 1],
    "Edge",              ["L", 0, 0.67, 1, 1],
    "PowerScribe",       ["R", 0, 0,    1, 0.55],
    "Hyperspace",        ["R", 0, 0.55, 1, 1]
)
EDGE_EXE := "ahk_exe msedge.exe"

; LEFT MONITOR PORTRAIT (rev 18). At startup the script turns the left-most
; monitor back to portrait if someone left it in landscape (same as Windows
; Settings > Display > Display orientation; saved like a Settings change).
; The bar's orientation button sets Portrait / Portrait (flipped) by hand.
; Which portrait is remembered per computer in PORTRAIT_INI (stations are
; mounted differently). PORTRAIT_ORIENT is only the first guess on a
; station never seen in portrait: 1 = "Portrait", 3 = "Portrait (flipped)".
LEFT_PORTRAIT   := true
PORTRAIT_ORIENT := 1
PORTRAIT_INI    := A_AppData "\VisagePortrait.ini"

; Visage non-viewer windows, matched by title. Use | to list alternatives.
VISAGE_WORKLIST := "(Worklist)"
VISAGE_STUDYWIN := "Study Navigator|Study Browser"   ; confirmed: title is "Study Navigator (PATIENT)"
VISAGE_REPORTS  := "Diagnostic Reports"
HYPERSPACE_TITLE := "Hyperspace"

; Never treat windows from these programs as Hyperspace, even if the title matches
EXCLUDE_EXES := "chrome.exe,msedge.exe,firefox.exe,outlook.exe,ms-teams.exe,explorer.exe"

; Visage windows smaller than this are ignored as viewers (dialogs, popups)
VIEWER_MIN_W := 600
VIEWER_MIN_H := 400

; Which monitor is the Barco: 0 = automatic (the largest monitor), or a monitor number
BARCO_MONITOR := 0

; Remembers which Visage window is the worklist / study window / reports,
; even after its title changes. A handful of entries; refreshed every 1.5 s.
VisageRoles := Map()

; Login values. The Trinity password is NOT stored here (rev 20): it is
; asked once per computer and kept in LOGIN_INI (see GetTrinityPass).
TrinityUser := "ytdh5615"
EmailAddr   := "kamran.munawar@mercyone.org"
LOGIN_INI   := A_AppData "\VisageLogins.ini"

; Jiggler - always on
SetTimer VisageKeepAlive, 60000

; Window-role tracking for workspace save / restore
SetTimer LearnVisageRoles, 1500

; PowerScribe Fields keeper (rev 15)
SetTimer PSF_Check, PSF_POLL_MS

; Left monitor back to portrait at launch (login), before the bar is placed
; so its position is checked against the rotated screen.
StartRot := EnsureLeftPortrait()
if (StartRot != "") {
    ToolTip "Visage script: " StartRot
    SetTimer () => ToolTip(), -4000
}

; ---------------- VISAGE BAR: BUILD ----------------
LinkMode   := "copy"           ; "copy" or "paste"
HoverHwnd  := 0                ; bar button currently under the mouse
BarButtons := Map()            ; hwnd -> control, for hover highlight

; -Caption: no title bar. +ToolWindow: not in taskbar/Alt-Tab.
; +E0x08000000 (WS_EX_NOACTIVATE): clicking the bar doesn't steal focus.
; The window's own color shows through the 1px gaps as the border.
LinkBar := Gui("+AlwaysOnTop -Caption +ToolWindow +E0x08000000", "Visage Link Bar")
LinkBar.BackColor := BAR_BORDER
LinkBar.MarginX := 0
LinkBar.MarginY := 0

LinkBar.SetFont("s9 c" BAR_GRIP, "Segoe UI")
grip := LinkBar.Add("Text", "x1 y1 w14 h24 0x100 0x200 Center Background" BAR_FACE, Chr(0x2261))
grip.OnEvent("Click", (*) => PostMessage(0xA1, 2,,, "ahk_id " LinkBar.Hwnd))

LinkBar.SetFont("s9 c" BAR_TEXT, "Segoe UI")
btnMain    := AddBarButton(16, BAR_MAIN_W, "Copy Link", LinkMainClick)
btnCancel  := AddBarButton(16 + BAR_MAIN_W - 22, 22, "X", LinkReset)
btnCancel.Visible := false
btnRestore := AddBarButton(16 + BAR_MAIN_W + 1, 58, "Restore", WsRestoreClick)
btnOrient  := AddBarButton(16 + BAR_MAIN_W + 60, BAR_ORIENT_W, "Portrait", OrientClick)

LinkBar.Show("Hide w" BAR_W " h" BAR_H)
LinkBar.GetPos(,, &bw, &bh)
bx := IniRead(BAR_INI, "Pos", "x", "")
by := IniRead(BAR_INI, "Pos", "y", "")
if !(IsInteger(bx) && IsInteger(by) && PosOnScreen(bx, by))
    DefaultBarPos(bw, bh, &bx, &by)
LinkBar.Move(bx, by)

OnMessage(0x0232, LinkBarMoved)          ; WM_EXITSIZEMOVE -> save position
OnMessage(0x0200, BarHover)              ; WM_MOUSEMOVE -> hover highlight
LinkBar.Show("NA")                       ; rev 18: always visible
UpdateOrientLabel()

; Start at login, using whichever dated file was run last
STARTUP_LINK := A_Startup "\Visage AHK.lnk"
EnsureStartup()

; Auto-update (rev 20): say so if the last run just installed an update,
; then check 15 s after launch and every 4 h.
AU_ShowJustUpdated()
SetTimer () => AU_Check(false), -15000
SetTimer () => AU_Check(false), AU_CHECK_MS

; ============================================================
;  HOTKEYS
; ============================================================
#Esc::ExitApp

; Check for a script update now; installs right away if one is posted.
^!u::AU_Check(true)

; Recalibrate the active-viewport highlight color (only needed if a
; workstation's orange differs from the default): put the cursor on the
; orange border of the active viewport, then press Win+F8.
#F8::CalibrateHighlight()

; PowerScribe Fields keeper: Win+F9 = set up again, Win+F10 = on/off
#F9::PSF_Calibrate()
#F10::
{
    global PSF_ON := !PSF_ON
    PSF_Tip("Fields keeper " (PSF_ON ? "ON" : "OFF"), 1500, true)
}

; Remember when the mouse was last physically clicked (click passes through).
~*LButton::
{
    global LastPhysClick := A_TickCount
    PSF_NoteClick()                  ; Fields keeper: did you pick another pane button?
}

; Tilt-left = ONE PS undo per tilt. Tilting sends repeated WheelLeft events;
; each event resets the timer, and undo fires only on the first event after
; TILT_GAP_MS of quiet. Holding the tilt = still one undo.
WheelLeft::
{
    static lastTilt := 0
    gap := A_TickCount - lastTilt
    lastTilt := A_TickCount
    if (gap < TILT_GAP_MS)
        return
    PS_Send("^z")
}
WheelRight::VisageSend(K_NEXT, "Next image set")   ; TEMPORARY

; --- Column 1: window/level (clicks the viewport only if it is not active) ---
F13::
{
    if IsDoublePress("F13")
        VisageWL(K_WL_DEFAULT, "Default W/L")
    else
        VisageWL(K_WL_SOFT, "Soft tissue W/L")
    KeyWait "F13"
}

F14::
{
    VisageWL(K_WL_BONE, "Bone W/L")
    KeyWait "F14"
}

F15::
{
    if IsDoublePress("F15")
        VisageWL(K_WL_BRAIN, "Brain W/L")
    else
        VisageWL(K_WL_LIVER, "Liver W/L")
    KeyWait "F15"
}

F16::
{
    VisageWL(K_WL_LUNG, "Lung W/L")
    KeyWait "F16"
}

; --- Column 2: navigation ---
F17::Del
F18::VisageSend(K_NEXT, "Next image set")
F19::VisageSend(K_PREV, "Previous image set")

; F20: hold = Alt (hold + left-click for localizer, release turns it off).
; Quick double tap = default navigation.
; Wildcard (*) so auto-repeat arriving as Alt+F20 is still caught here.
*F20::
{
    if IsDoublePress("F20") {
        VisageSend(K_DEFAULT_NAV, "Default navigation")
        KeyWait "F20"
        return
    }
    Send "{Blind}{LAlt down}"
    KeyWait "F20"
    ; vkE8 = unassigned key; stops a bare Alt tap from opening the menu bar
    Send "{Blind}{vkE8}{LAlt up}"
}

; --- Column 3: PowerScribe ---
F21::PS_Cmd("{F4}")
F22::PS_Send("{Tab}")
F23::PS_Send("+{Tab}")

F24::
{
    if IsDoublePress("F24") {
        PS_Cmd("{F12}")
        PSF_Rearm()                  ; Fields keeper active again for the next report
    }
    KeyWait "F24"
}

; --- Top buttons ---
+F13::VisageSend(K_MEASURE, "Measure")

+F14::
{
    if IsDoublePress("+F14")
        VisageSend(K_VOLROI, "Volume ROI")
    else
        VisageSend(K_ROI, "ROI")
    KeyWait "F14"
}

; --- Logins (SC029 = the ` key) ---
SC029::ShowLoginPicker()

#SC029::
{
    lastWin := WinExist("A")
    pw := GetTrinityPass()
    if (pw = "" || !lastWin || !WinExist("ahk_id " lastWin))
        return
    ; the password prompt (first use) takes focus - put it back first
    WinActivate "ahk_id " lastWin
    if !WinWaitActive("ahk_id " lastWin,, 1)
        return
    Sleep 300
    SendText pw
    Sleep 300
    Send "{Enter}"
}

; --- Utilities ---
#Space::Run "calc.exe"
#g::OpenEdge()
#e::OpenEAnatomy()

; Google search: inactive while Visage is focused (Visage uses Ctrl+Shift+C
; for copy-study-link). $ = hook hotkey, so the script's own Send of
; Ctrl+Shift+C (link bar) never triggers it.
#HotIf !WinActive(VISAGE_EXE)
$^+c::GoogleSearchText()
#HotIf

; ============================================================
;  VISAGE
; ============================================================

; Focus guard. If a Visage window is already active, leave it alone
; (avoids jumping to a different Visage window on multi-monitor).
ActivateVisage()
{
    if WinActive(VISAGE_EXE)
        return true
    if !WinExist(VISAGE_EXE)
        return false
    WinActivate VISAGE_EXE
    return WinWaitActive(VISAGE_EXE,, 1) != 0
}

; All Visage commands except W/L presets. Never clicks.
VisageSend(keys, label)
{
    if (keys = "") {
        NotAssigned(label)
        return false
    }
    if !ActivateVisage()
        return false
    Send keys
    return true
}

; Defined but intentionally unbound.
PACS_Arrow()
{
    VisageSend(K_ARROW, "Arrow")
}

; ============================================================
;  VISAGE: W/L PRESETS WITH ACTIVE-VIEWPORT CHECK (rev 11)
; ============================================================

; Sends a W/L preset. If the viewport under the cursor is not the active
; one, clicks it first. Skips the click (sends anyway) when:
;   - the cursor is not over a Visage viewer window,
;   - any click happened in the last VP_CLICK_GUARD_MS (a second click
;     that soon would be a double-click = maximize/restore viewport).
VisageWL(keys, label)
{
    global LastScriptClick
    if (keys = "") {
        NotAssigned(label)
        return false
    }
    state := CursorViewportState()
    note := state
    if (state = "inactive") {
        sinceClick := A_TickCount - Max(LastPhysClick, LastScriptClick)
        if (sinceClick > VP_CLICK_GUARD_MS) {
            Click
            LastScriptClick := A_TickCount
            Sleep VP_SETTLE_MS
            note := "inactive - clicked"
        } else {
            note := "inactive - click skipped (recent click)"
        }
    }
    if VP_DEBUG {
        ToolTip "Viewport: " note " (color " VP_COLOR ")",,, 3
        SetTimer () => ToolTip(,,, 3), -1200
    }
    if !ActivateVisage()
        return false
    Send keys
    return true
}

; "active"   = orange border found left, right, above AND below the cursor
; "inactive" = cursor is over a Visage viewer but not boxed in by orange
; "unknown"  = no color set, or cursor not over a Visage viewer window
; An active neighbor can only put orange on ONE side of the cursor, so
; requiring all four sides works for any viewport layout.
CursorViewportState()
{
    if (VP_COLOR = "")
        return "unknown"
    CoordMode "Mouse", "Screen"
    CoordMode "Pixel", "Screen"
    MouseGetPos &mx, &my, &hwnd
    if !hwnd
        return "unknown"
    try {
        if (WinGetProcessName("ahk_id " hwnd) != VISAGE_PROC)
            return "unknown"
        if (GetVisageRole(hwnd) != "Viewer")     ; never click the worklist etc.
            return "unknown"
        WinGetPos &wx, &wy, &ww, &wh, "ahk_id " hwnd
    } catch {
        return "unknown"
    }
    ; search limits = the Visage window, clipped to the visible desktop
    vl := SysGet(76), vt := SysGet(77)
    vr := vl + SysGet(78) - 1, vb := vt + SysGet(79) - 1
    L := Max(wx, vl), T := Max(wy, vt)
    R := Min(wx + ww - 1, vr), B := Min(wy + wh - 1, vb)

    if EdgeFound(mx, my, L, my, true)        ; left  (vertical border)
    && EdgeFound(mx, my, R, my, true)        ; right (vertical border)
    && EdgeFound(mx, my, mx, T, false)       ; up    (horizontal border)
    && EdgeFound(mx, my, mx, B, false)       ; down  (horizontal border)
        return "active"
    return "inactive"
}

; Searches the straight line from (x1,y1) to (x2,y2) for the highlight
; color. A hit counts only if the color continues VP_CONFIRM_PX further
; along the border (so an orange annotation or text on the line is not
; mistaken for the border). vertical = true when the border being looked
; for runs up/down.
EdgeFound(x1, y1, x2, y2, vertical)
{
    color := Integer(VP_COLOR)
    stepX := (x2 > x1) ? 1 : (x2 < x1) ? -1 : 0
    stepY := (y2 > y1) ? 1 : (y2 < y1) ? -1 : 0
    loop 20 {
        try {
            if !PixelSearch(&fx, &fy, x1, y1, x2, y2, color, VP_VARIATION)
                return false
        } catch {
            return false
        }
        if vertical {
            if IsHighlight(fx, fy - VP_CONFIRM_PX) || IsHighlight(fx, fy + VP_CONFIRM_PX)
                return true
        } else {
            if IsHighlight(fx - VP_CONFIRM_PX, fy) || IsHighlight(fx + VP_CONFIRM_PX, fy)
                return true
        }
        ; not the border - keep looking past this pixel
        x1 := fx + stepX
        y1 := fy + stepY
        if (stepX > 0 && x1 > x2) || (stepX < 0 && x1 < x2)
        || (stepY > 0 && y1 > y2) || (stepY < 0 && y1 < y2)
            return false
    }
    return false
}

; True if the screen pixel at x,y is within VP_VARIATION of the highlight color.
IsHighlight(x, y)
{
    try
        c := Integer(PixelGetColor(x, y))
    catch
        return false
    t := Integer(VP_COLOR)
    return Abs(((c >> 16) & 0xFF) - ((t >> 16) & 0xFF)) <= VP_VARIATION
        && Abs(((c >> 8) & 0xFF) - ((t >> 8) & 0xFF)) <= VP_VARIATION
        && Abs((c & 0xFF) - (t & 0xFF)) <= VP_VARIATION
}

; Win+F8: looks at the 9x9 pixels around the cursor, picks the most
; orange one (red > green > blue, strongly colored) and saves it for
; this computer. Without it, VP_DEFAULT_COLOR is used.
CalibrateHighlight()
{
    global VP_COLOR
    CoordMode "Mouse", "Screen"
    CoordMode "Pixel", "Screen"
    MouseGetPos &mx, &my
    best := 0, bestScore := 0
    loop 9 {
        dy := A_Index - 5
        loop 9 {
            dx := A_Index - 5
            try
                c := Integer(PixelGetColor(mx + dx, my + dy))
            catch
                continue
            r := (c >> 16) & 0xFF, g := (c >> 8) & 0xFF, b := c & 0xFF
            if !(r > g && g > b)
                continue
            if (r - b > bestScore)
                bestScore := r - b, best := c
        }
    }
    if (bestScore < 80) {
        ToolTip "No orange found within 4 pixels of the cursor.`nPut the cursor on the active viewport's border and try again.`nStill using " VP_COLOR ".",,, 3
        SetTimer () => ToolTip(,,, 3), -4000
        return
    }
    VP_COLOR := Format("0x{:06X}", best)
    try IniWrite VP_COLOR, VP_INI, "Highlight", "color"
    ToolTip "Highlight color saved: " VP_COLOR " (default " VP_DEFAULT_COLOR ")",,, 3
    SetTimer () => ToolTip(,,, 3), -3000
}

; ============================================================
;  POWERSCRIBE
; ============================================================

; Capture current window, activate PS with focus guard, send, restore.
; Optional timing for PS commands that need PS to stay foreground:
;   settleMs  - pause after activating PS, before sending
;   holdMs    - >= 0: SendEvent with key held this long; -1: normal Send
;   restoreMs - pause after sending, before returning focus
; If PS was already active: no activation, no settle, no restore.
PS_Send(keys, settleMs := 0, holdMs := -1, restoreMs := 0)
{
    global PS_Busy := true           ; Fields keeper won't click while this runs
    try
        PS_SendInner(keys, settleMs, holdMs, restoreMs)
    finally
        PS_Busy := false
}

PS_SendInner(keys, settleMs, holdMs, restoreMs)
{
    prev := WinExist("A")
    if !WinExist(PS_EXE)
        return
    wasActive := WinActive(PS_EXE)
    if !wasActive {
        WinActivate PS_EXE
        if !WinWaitActive(PS_EXE,, 1) {
            if prev
                try WinActivate "ahk_id " prev
            return
        }
        if settleMs
            Sleep settleMs
    }
    if (holdMs >= 0) {
        SetKeyDelay 10, holdMs
        SendEvent keys
    } else {
        Send keys
    }
    if (prev && !wasActive) {
        if restoreMs
            Sleep restoreMs
        try WinActivate "ahk_id " prev
    }
}

; PS commands handled by PowerScribe itself (dictate, sign), not by the
; text box - need PS to stay foreground long enough to act on the key.
PS_Cmd(keys)
{
    PS_Send(keys, PS_CMD_SETTLE_MS, PS_CMD_HOLD_MS, PS_CMD_RESTORE_MS)
}

; ============================================================
;  POWERSCRIBE FIELDS KEEPER (rev 15, from PS_FieldsKeeper.ahk v4)
;  PowerScribe itself sometimes opens a report with the left pane on
;  Attachments / Quality Check instead of Fields (happens with no
;  AutoHotkey running). Once a second: find the Fields icon (small red
;  grid) in its column of the pane - the button moves with study type -
;  and check the button color beside it. If Fields isn't selected:
;  mouse locked ~50 ms -> real click on Fields -> mouse back -> cursor
;  back in the report text -> previous window re-activated.
;  No-mouse clicks (ControlClick, posted messages, accessibility) don't
;  work on this pane - tested 11/17.
; ============================================================

PSF_Check()
{
    global PSF_Fails, PSF_PauseUntil
    if !PSF_ON || (A_TickCount < PSF_PauseUntil)
        return
    if PS_Busy                              ; the script is sending a key to PowerScribe right now
        return
    ; never in the middle of a click or drag
    if GetKeyState("LButton", "P") || GetKeyState("RButton", "P") || GetKeyState("MButton", "P")
        return
    ; never in the middle of typing (keys could land in the wrong window
    ; during the ~50 ms focus swap)
    if (A_TimeIdleKeyboard < PSF_TYPE_MS)
        return
    if !PSF_Window(&hwnd, &cx, &cy, &cw, &ch)
        return
    if !PSF_FindIcon(hwnd, cx, cy, ch, &ix, &iy, &bg)
        return                              ; Fields icon not on screen (pane closed, covered, etc.)
    CoordMode "Mouse", "Screen"
    MouseGetPos &mx, &my, &mwin
    ; mouse over the pane: you may be about to click there yourself, and
    ; hovering changes the button colors - leave it
    if (mwin = hwnd && PSF_NearColumn(mx, cx))
        return
    if ColorNear(bg, Integer(PSF_COLOR), PSF_VARIATION) {
        PSF_Fails := 0                      ; Fields is selected
        return
    }
    if (PSF_Fails >= 3) {
        PSF_PauseUntil := A_TickCount + PSF_PAUSE_MS
        PSF_Fails := 0
        PSF_Tip("Fields keeper: couldn't select Fields - paused " (PSF_PAUSE_MS // 1000) " s", 3000, true)
        return
    }
    if !PSF_QuickClick(ix, iy, hwnd)
        return
    PSF_Fails += 1
    PSF_Tip("Fields keeper: reselected Fields")
}

; Real click on the Fields icon with your mouse locked for the ~50 ms it
; takes: lock mouse, remember where it is, click Fields, put the mouse
; back, unlock, put keyboard focus back in the report text, re-activate
; the window you were in. BlockInput "MouseMove" blocks only mouse
; movement and needs no admin rights.
PSF_QuickClick(x, y, hwnd)
{
    if (A_TimeIdlePhysical < PSF_IDLE_MS)
        return false
    prev := WinExist("A")
    CoordMode "Mouse", "Screen"
    BlockInput "MouseMove"
    try {
        MouseGetPos &ox, &oy
        Click x, y
        Sleep 20
        MouseMove ox, oy, 0
    } finally {
        BlockInput "MouseMoveOff"
    }
    PSF_RefocusEditor(hwnd)
    if (prev && prev != hwnd)
        try WinActivate("ahk_id " prev)
    return true
}

; PowerScribe's main window and client area. False if not set up,
; not open, or minimized.
PSF_Window(&hwnd, &cx, &cy, &cw, &ch)
{
    hwnd := 0, cx := 0, cy := 0, cw := 0, ch := 0
    if (!PSF_IconPts.Length || PSF_BOXX = "" || PSF_BGDX = "" || PSF_COLOR = "")
        return false
    hwnd := LargestWindow(PS_EXE)
    if !hwnd || (MinMaxOf(hwnd) = -1)
        return false
    try
        WinGetClientPos(&cx, &cy, &cw, &ch, "ahk_id " hwnd)
    catch
        return false
    return (cw > 0 && ch > PSF_BOX)
}

; Looks for the Fields icon in its column, top to bottom of PowerScribe's
; window (checks the last row it was found at first). On success:
; ix, iy = icon center on screen (click here), bg = button color beside it.
PSF_FindIcon(hwnd, cx, cy, ch, &ix, &iy, &bg)
{
    global PSF_LastRow
    ix := 0, iy := 0, bg := 0
    sx := cx + PSF_BOXX
    buf := CaptureScreen(sx, cy, PSF_BOX, ch)
    if !buf
        return false
    rows := ch - PSF_BOX
    row := -1
    if (PSF_LastRow >= 0 && PSF_LastRow <= rows && PSF_IconAt(buf, PSF_LastRow))
        row := PSF_LastRow
    else {
        loop rows + 1 {
            if PSF_IconAt(buf, A_Index - 1) {
                row := A_Index - 1
                break
            }
        }
    }
    if (row < 0)
        return false
    PSF_LastRow := row
    half := PSF_BOX // 2
    ix := sx + half
    iy := cy + row + half
    if (TopWindowAt(ix, iy) != hwnd)
        return false                        ; something is covering it
    bg := NumGet(buf, ((row + half) * PSF_BOX + PSF_BGDX) * 4, "UInt") & 0xFFFFFF
    return true
}

; True if the saved icon pixels match the capture with its box top at row.
PSF_IconAt(buf, row)
{
    allowed := Floor(PSF_IconPts.Length * PSF_ICON_MISS)
    miss := 0
    for p in PSF_IconPts {
        c := NumGet(buf, ((row + p[2]) * PSF_BOX + p[1]) * 4, "UInt") & 0xFFFFFF
        if !ColorNear(c, p[3], PSF_ICON_VAR) {
            miss += 1
            if (miss > allowed)
                return false
        }
    }
    return true
}

; Mouse in the pane's column area (left edge of PowerScribe to a bit
; right of the icons). Width is a guess.
PSF_NearColumn(mx, cx)
{
    return (mx >= cx && mx <= cx + PSF_BOXX + PSF_BOX + 200)
}

; Called on every physical left click. A click on another pane button
; means you chose it - leave it alone for PSF_PAUSE_MS. A click on
; Fields, or the next sign (button 12), turns the keeper back on.
PSF_NoteClick()
{
    global PSF_PauseUntil, PSF_Fails
    if (PSF_LastRow < 0)
        return
    if !PSF_Window(&hwnd, &cx, &cy, &cw, &ch)
        return
    CoordMode "Mouse", "Screen"
    MouseGetPos &mx, &my, &mwin
    if (mwin != hwnd || !PSF_NearColumn(mx, cx))
        return
    fy := cy + PSF_LastRow + PSF_BOX // 2      ; Fields row as last seen
    if (Abs(my - fy) <= 14) {
        PSF_PauseUntil := 0                     ; clicked Fields
        return
    }
    ; other buttons sit within a few rows of Fields (guess: 2 above, 4 below)
    if (my >= fy - 70 && my <= fy + 150) {
        PSF_PauseUntil := A_TickCount + PSF_PAUSE_MS
        PSF_Fails := 0
    }
}

; Clicking a pane button can pull keyboard focus onto the pane; put it
; back in the report text so Tab / dictation keep working.
; RICHEDIT50W1 = report body (control map probe, 8/18/2026).
PSF_RefocusEditor(hwnd)
{
    try ControlFocus("RICHEDIT50W1", "ahk_id " hwnd)
}

; Win+F9 setup: Fields selected, cursor on the middle of the Fields icon.
; Waits for the mouse to move off (hover changes colors), captures the
; icon, saves its colored pixels, its column, and the selected button
; color just left of the icon.
PSF_Calibrate()
{
    global PSF_BOXX, PSF_MASKSTR, PSF_BGDX, PSF_COLOR, PSF_IconPts, PSF_LastRow, PSF_PauseUntil, PSF_Fails
    CoordMode "Mouse", "Screen"
    MouseGetPos &mx, &my, &win
    if !win || (ExeOf(win) != "Nuance.PowerScribe360.exe") {
        PSF_Tip("Put the cursor on the middle of the Fields ICON in PowerScribe,`nthen press Win+F9.", 4000, true)
        return
    }
    try
        WinGetClientPos(&cx, &cy, &cw, &ch, "ahk_id " win)
    catch {
        PSF_Tip("Couldn't read the PowerScribe window. Try again.", 3000, true)
        return
    }
    ; The mouse has to be off the Fields button (hovering changes its
    ; color). Off the button = more than 40 px above/below it, or not
    ; over PowerScribe at all. Up to 15 s.
    PSF_Tip("Got it. Now move the mouse up into the report text`n(or onto another monitor).", 15000, true)
    start := A_TickCount
    loop {
        Sleep 100
        MouseGetPos &nx, &ny, &nwin
        if (Abs(ny - my) > 40 || nwin != win)
            break
        if (A_TickCount - start > 15000) {
            PSF_Tip("Timed out (mouse still on the Fields row: moved " Abs(nx - mx) " px across, " Abs(ny - my) " px up/down).`nPress Win+F9 again, then move the mouse up into the report.", 6000, true)
            return
        }
    }
    PSF_Tip("Capturing...", 1000, true)
    Sleep 400

    half := PSF_BOX // 2
    bx := mx - half, by := my - half
    buf := CaptureScreen(bx, by, PSF_BOX, PSF_BOX)
    if !buf {
        PSF_Tip("Couldn't capture the screen. Try again.", 3000, true)
        return
    }
    ; colored (icon) pixels in the box
    pts := []
    loop PSF_BOX {
        dy := A_Index - 1
        loop PSF_BOX {
            dx := A_Index - 1
            c := NumGet(buf, (dy * PSF_BOX + dx) * 4, "UInt") & 0xFFFFFF
            r := (c >> 16) & 0xFF, g := (c >> 8) & 0xFF, b := c & 0xFF
            if (Max(r, g, b) - Min(r, g, b) >= PSF_ICON_SAT)
                pts.Push([dx, dy, c])
        }
    }
    if (pts.Length < 12) {
        PSF_Tip("Not enough icon colors under the cursor (" pts.Length ").`nPut the cursor on the middle of the Fields ICON and try again.", 4000, true)
        return
    }
    ; keep at most ~80 pixels, spread evenly
    stepN := Ceil(pts.Length / 80)
    keep := []
    for i, p in pts
        if (Mod(i - 1, stepN) = 0)
            keep.Push(p)
    ; background spot: on the icon's middle row, 4 px left of the
    ; left-most icon pixel in that row (needs to stay inside the box)
    leftmost := half
    for p in pts
        if (Abs(p[2] - half) <= 2 && p[1] < leftmost)
            leftmost := p[1]
    bgdx := leftmost - 4
    if (bgdx < 0) {
        PSF_Tip("Icon too close to the box edge - put the cursor on the middle of the Fields icon and try again.", 4000, true)
        return
    }
    bg := NumGet(buf, (half * PSF_BOX + bgdx) * 4, "UInt") & 0xFFFFFF

    s := ""
    for p in keep
        s .= p[1] "," p[2] "," Format("0x{:06X}", p[3]) "|"
    PSF_BOXX := bx - cx
    PSF_MASKSTR := RTrim(s, "|")
    PSF_BGDX := bgdx
    PSF_COLOR := Format("0x{:06X}", bg)
    PSF_IconPts := PSF_ParseMask(PSF_MASKSTR)
    PSF_LastRow := by - cy
    for k, v in Map("boxx", PSF_BOXX, "mask", PSF_MASKSTR, "bgdx", PSF_BGDX, "color", PSF_COLOR)
        try IniWrite(v, PSF_INI, "Fields", k)
    PSF_PauseUntil := 0, PSF_Fails := 0

    r := (bg >> 16) & 0xFF, b := bg & 0xFF
    note := (b - r < 10) ? "`nButton color doesn't look blue - was Fields selected? If not, redo Win+F9." : ""
    PSF_Tip("Fields keeper set: " keep.Length " icon pixels, button color " PSF_COLOR note, 5000, true)
}

; "dx,dy,color|..." -> array of [dx, dy, color]
PSF_ParseMask(s)
{
    out := []
    if (s = "")
        return out
    for item in StrSplit(s, "|") {
        f := StrSplit(item, ",")
        if (f.Length = 3)
            try out.Push([Integer(f[1]), Integer(f[2]), Integer(f[3])])
    }
    return out
}

; Tooltip #4. Shown only in debug mode unless force = true.
PSF_Tip(msg, ms := 1500, force := false)
{
    if !(PSF_DEBUG || force)
        return
    ToolTip msg,,, 4
    SetTimer () => ToolTip(,,, 4), -ms
}

PSF_Rearm()
{
    global PSF_PauseUntil := 0, PSF_Fails := 0
}

; Copies a screen rectangle into memory, one 0x00RRGGBB value per pixel,
; rows top to bottom. Read a pixel with
;   NumGet(buf, (row * w + col) * 4, "UInt") & 0xFFFFFF
; Returns 0 on failure. Much faster than PixelGetColor for many pixels.
CaptureScreen(x, y, w, h)
{
    hdcScreen := DllCall("GetDC", "Ptr", 0, "Ptr")
    if !hdcScreen
        return 0
    hdcMem := DllCall("CreateCompatibleDC", "Ptr", hdcScreen, "Ptr")
    bi := Buffer(40, 0)                     ; BITMAPINFOHEADER
    NumPut("UInt", 40, bi, 0)
    NumPut("Int", w, bi, 4)
    NumPut("Int", -h, bi, 8)                ; negative = top-down rows
    NumPut("UShort", 1, bi, 12)
    NumPut("UShort", 32, bi, 14)
    pBits := 0
    hbm := DllCall("CreateDIBSection", "Ptr", hdcMem, "Ptr", bi, "UInt", 0, "Ptr*", &pBits, "Ptr", 0, "UInt", 0, "Ptr")
    out := 0
    if (hbm && pBits) {
        obm := DllCall("SelectObject", "Ptr", hdcMem, "Ptr", hbm, "Ptr")
        if DllCall("BitBlt", "Ptr", hdcMem, "Int", 0, "Int", 0, "Int", w, "Int", h
                 , "Ptr", hdcScreen, "Int", x, "Int", y, "UInt", 0x00CC0020) {   ; SRCCOPY
            out := Buffer(w * h * 4)
            DllCall("RtlMoveMemory", "Ptr", out, "Ptr", pBits, "UPtr", w * h * 4)
        }
        DllCall("SelectObject", "Ptr", hdcMem, "Ptr", obm)
        DllCall("DeleteObject", "Ptr", hbm)
    }
    DllCall("DeleteDC", "Ptr", hdcMem)
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", hdcScreen)
    return out
}

; Top-level window at a screen point
TopWindowAt(x, y)
{
    h := DllCall("WindowFromPoint", "Int64", (y << 32) | (x & 0xFFFFFFFF), "Ptr")
    return h ? DllCall("GetAncestor", "Ptr", h, "UInt", 2, "Ptr") : 0
}

; True if two 0xRRGGBB colors are within v per channel
ColorNear(c, t, v)
{
    return Abs(((c >> 16) & 0xFF) - ((t >> 16) & 0xFF)) <= v
        && Abs(((c >> 8) & 0xFF) - ((t >> 8) & 0xFF)) <= v
        && Abs((c & 0xFF) - (t & 0xFF)) <= v
}

; ============================================================
;  VISAGE BAR: BUTTONS AND LOOK
; ============================================================

; A flat Text control styled as a Visage button. 0x100 = SS_NOTIFY (clickable),
; 0x200 = SS_CENTERIMAGE (vertically centered).
AddBarButton(x, w, label, fn)
{
    c := LinkBar.Add("Text", "x" x " y1 w" w " h24 0x100 0x200 Center Background" BAR_FACE, label)
    c.OnEvent("Click", fn)
    BarButtons[c.Hwnd] := c
    return c
}

SetFace(hwnd, hover)
{
    if !BarButtons.Has(hwnd)
        return
    c := BarButtons[hwnd]
    c.Opt("Background" (hover ? BAR_FACE_HOVER : BAR_FACE))
    c.Redraw()
}

; Highlight the button under the mouse
BarHover(wParam, lParam, msg, hwnd)
{
    global HoverHwnd
    if !BarButtons.Has(hwnd)
        return
    if (hwnd = HoverHwnd)
        return
    if HoverHwnd
        SetFace(HoverHwnd, false)
    HoverHwnd := hwnd
    SetFace(hwnd, true)
    SetTimer BarHoverCheck, 150
}

; Runs only while a button is highlighted; clears it when the mouse leaves
BarHoverCheck()
{
    global HoverHwnd
    ctl := 0
    try MouseGetPos(,, &win, &ctl, 2)
    if (ctl = HoverHwnd)
        return
    SetTimer BarHoverCheck, 0
    SetFace(HoverHwnd, false)
    HoverHwnd := 0
}

; "copy": [Copy Link]   "paste": [Paste Link][X]
SetBarMode(mode)
{
    global LinkMode
    LinkMode := mode
    paste := (mode = "paste")
    btnCancel.Visible := false
    btnMain.Move(,, paste ? BAR_MAIN_W - 23 : BAR_MAIN_W)
    btnMain.Text := paste ? "Paste Link" : "Copy Link"
    btnCancel.Visible := paste
    btnMain.Redraw()
}

; ============================================================
;  VISAGE BAR: LINK LOGIC
; ============================================================
LinkMainClick(*)
{
    if (LinkMode = "copy")
        LinkCopy()
    else
        LinkPaste()
}

LinkCopy()
{
    if !ActivateVisage() {
        BarTip("Visage not available")
        return
    }
    A_Clipboard := ""
    Send K_COPY_LINK
    if !ClipWait(1) {                    ; 1s is a starting guess
        BarTip("No link copied")
        return
    }
    if !OpenTeams()
        BarTip("Link copied - couldn't bring up Teams")
    SetBarMode("paste")
    SetTimer LinkReset, -LINK_TIMEOUT_MS
}

LinkPaste()
{
    if !WinActive(TEAMS_EXE) {
        if !WinExist(TEAMS_EXE) {
            BarTip("Teams not open")
            return
        }
        WinActivate TEAMS_EXE
        if !WinWaitActive(TEAMS_EXE,, 1) {
            BarTip("Couldn't focus Teams")
            return
        }
    }
    Send "^v"                            ; paste only - no Enter
    LinkReset()
}

LinkReset(*)
{
    SetTimer LinkReset, 0
    SetBarMode("copy")
}

OpenTeams()
{
    if WinExist(TEAMS_EXE) {
        WinActivate TEAMS_EXE
        return WinWaitActive(TEAMS_EXE,, 2) != 0
    }
    try Run "msteams:"                   ; launch / restore from tray
    catch
        return false
    return WinWaitActive(TEAMS_EXE,, 5) != 0
}

LinkBarMoved(wParam, lParam, msg, hwnd)
{
    if (hwnd != LinkBar.Hwnd)
        return
    LinkBar.GetPos(&x, &y)
    IniWrite x, BAR_INI, "Pos", "x"
    IniWrite y, BAR_INI, "Pos", "y"
}

; Bottom-right of the left-most monitor's work area
DefaultBarPos(w, h, &x, &y)
{
    best := 1, bestLeft := ""
    loop MonitorGetCount() {
        MonitorGetWorkArea(A_Index, &l, &t, &r, &b)
        if (bestLeft = "" || l < bestLeft)
            best := A_Index, bestLeft := l
    }
    MonitorGetWorkArea(best, &l, &t, &r, &b)
    x := r - w - 10
    y := b - h - 10
}

; Guards against a saved position on a monitor that's no longer there
PosOnScreen(x, y)
{
    loop MonitorGetCount() {
        MonitorGetWorkArea(A_Index, &l, &t, &r, &b)
        if (x >= l && x < r && y >= t && y < b)
            return true
    }
    return false
}

; Message just above the bar. Multi-line messages stack upward.
BarTip(msg, ms := 2000)
{
    LinkBar.GetPos(&x, &y)
    lines := StrSplit(msg, "`n").Length
    CoordMode "ToolTip", "Screen"
    ToolTip msg, x, y - 8 - 19 * lines
    SetTimer ClearBarTip, -ms
}

ClearBarTip()
{
    ToolTip
}

; ============================================================
;  WORKSPACE: RESTORE BUTTON
;  Rev 18: Restore always uses the default layout (WS_DEFAULT). Saved
;  layouts (and the Save button) are gone; old layout files in
;  %AppData%\VisageWorkspace are simply ignored.
; ============================================================

; Restore = window positions only (monitor orientation is its own button).
WsRestoreClick(*)
{
    RestoreWorkspace()
}

RestoreWorkspace()
{
    report := ""

    ; Bring Visage back as a whole first (like clicking it on the taskbar),
    ; then the Barco viewer.
    if RestoreVisageApp()
        report .= "Visage: brought back from minimized`n"
    LearnVisageRoles()
    restored := BringBackBarcoViewer(&report)

    if !WS_SideMonitors(&monL, &monR) {
        BarTip(report "Default layout needs 3 monitors (found " MonitorGetCount() ").", 4000)
        return
    }

    for t in WS_Targets() {
        if !t[2] {
            report .= t[1] ": not open`n"
            continue
        }
        ok := WS_DefaultOne(t[1], t[2])
        restored += (ok = 1)
        report .= t[1] ": " (ok = 1 ? "ok" : ok = -1 ? "no default set" : "FAILED") "`n"
    }
    BarTip("Workspace RESTORED (" restored " windows)`n" RTrim(report, "`n"), 5000)
}

; Rev 18: the left monitor's portrait setting is remembered PER COMPUTER,
; because some stations are physically mounted the other way ("Portrait"
; vs "Portrait (flipped)"). Whenever the script sees that monitor in
; portrait, it saves which one into PORTRAIT_INI under this computer's
; name. When it finds landscape, it rotates to the saved one, or to
; PORTRAIT_ORIENT on a station it has never seen in portrait.
; The bar's orientation button sets either one by hand (and saves it) -
; for a station where the first rotation came out upside down.

; Left-most monitor: number and device name (\\.\DISPLAYn). False with
; fewer than 3 monitors.
LeftMonitor(&mon, &dev)
{
    mon := 0, dev := ""
    n := MonitorGetCount()
    if (n < 3)
        return false
    minL := ""
    loop n {
        MonitorGet(A_Index, &l, &t, &r, &b)
        if (minL = "" || l < minL)
            minL := l, mon := A_Index
    }
    try
        dev := MonitorGetName(mon)
    catch
        return false
    return true
}

; Current settings of a display into a DEVMODEW buffer (220 bytes):
; dmSize 68, dmFields 72, dmDisplayOrientation 84, dmPelsWidth 172,
; dmPelsHeight 176. 0 on failure.
ReadDisplay(dev)
{
    dm := Buffer(220, 0)
    NumPut("UShort", 220, dm, 68)
    if !DllCall("EnumDisplaySettingsExW", "Str", dev, "Int", -1, "Ptr", dm, "UInt", 0)   ; -1 = current
        return 0
    return dm
}

; Sets a display to portrait with the given orientation (1 or 3) and keeps
; it (CDS_UPDATEREGISTRY, like Windows Settings). Returns 0 on success,
; otherwise the Windows error code (-100 = couldn't read settings).
SetPortrait(dev, orient)
{
    dm := ReadDisplay(dev)
    if !dm
        return -100
    w := NumGet(dm, 172, "UInt"), h := NumGet(dm, 176, "UInt")
    if (w > h) {                            ; portrait = width and height swapped
        NumPut("UInt", h, dm, 172)
        NumPut("UInt", w, dm, 176)
    }
    NumPut("UInt", orient, dm, 84)
    NumPut("UInt", 0x80 | 0x80000 | 0x100000, dm, 72)   ; orientation, width, height
    return DllCall("ChangeDisplaySettingsExW", "Str", dev, "Ptr", dm, "Ptr", 0
                 , "UInt", 0x1, "Ptr", 0, "Int")          ; 0x1 = CDS_UPDATEREGISTRY
}

SavedPortrait()
{
    v := IniRead(PORTRAIT_INI, "Orient", A_ComputerName, "")
    return (v = 1 || v = 3) ? Integer(v) : PORTRAIT_ORIENT
}

; Waits (up to 5 s) until the display reports portrait; monitor numbers
; can change during the switch.
WaitPortrait(dev)
{
    start := A_TickCount
    loop {
        Sleep 250
        loop MonitorGetCount() {
            try {
                if (MonitorGetName(A_Index) != dev)
                    continue
                MonitorGet(A_Index, &l, &t, &r, &b)
                if ((b - t) > (r - l)) {
                    Sleep 750                   ; let windows settle after the change
                    return true
                }
            }
        }
        if (A_TickCount - start > 5000)
            return false
    }
}

; Rotates the left-most monitor to portrait if it is landscape; if it is
; already portrait, just remembers which portrait this computer uses.
; Returns "" when nothing was changed, otherwise a line for a tooltip.
EnsureLeftPortrait()
{
    if !LEFT_PORTRAIT
        return ""
    if !LeftMonitor(&mon, &dev)
        return ""
    MonitorGet(mon, &l, &t, &r, &b)
    if ((b - t) > (r - l)) {                ; already portrait: learn which one
        if (dm := ReadDisplay(dev)) {
            o := NumGet(dm, 84, "UInt")
            if ((o = 1 || o = 3) && o != SavedPortrait())
                try IniWrite(o, PORTRAIT_INI, "Orient", A_ComputerName)
        }
        return ""
    }
    want := SavedPortrait()
    res := SetPortrait(dev, want)
    if (res != 0)
        return "Left monitor: rotate to portrait FAILED (code " res ")"
    if !WaitPortrait(dev)
        return "Left monitor: rotate sent, still landscape after 5 s"
    return "Left monitor: rotated to portrait" (want = 3 ? " (flipped)" : "")
        . "`nUpside down? Use the Portrait button on the bar."
}

; ---- Orientation button on the bar ----

; Current orientation of the left-most monitor: 0 landscape, 1 portrait,
; 2 landscape (flipped), 3 portrait (flipped); -1 if unknown / < 3 monitors.
LeftOrient()
{
    if !LeftMonitor(&mon, &dev)
        return -1
    dm := ReadDisplay(dev)
    return dm ? NumGet(dm, 84, "UInt") : -1
}

; Button text = current setting, with a small down arrow.
UpdateOrientLabel()
{
    o := LeftOrient()
    txt := (o = 1) ? "Portrait" : (o = 3) ? "Flipped" : (o = 0 || o = 2) ? "Landscape" : "Monitor"
    btnOrient.Text := txt " " Chr(0x25BE)
    btnOrient.Redraw()
}

; Click: menu with the two choices, the current one checked, just below
; (or above, near the screen bottom) the button.
OrientClick(*)
{
    o := LeftOrient()
    UpdateOrientLabel()
    m := Menu()
    m.Add("Portrait", (*) => ChooseLeftOrient(1))
    m.Add("Portrait (flipped)", (*) => ChooseLeftOrient(3))
    if (o = 1)
        m.Check("Portrait")
    else if (o = 3)
        m.Check("Portrait (flipped)")
    if (o = -1) {
        m.Disable("Portrait")
        m.Disable("Portrait (flipped)")
    }
    LinkBar.GetPos(&gx, &gy)
    btnOrient.GetPos(&cx, &cy, &cw, &ch)
    CoordMode "Menu", "Screen"
    m.Show(gx + cx, gy + cy + ch)
}

; Sets the left monitor to 1 (Portrait) or 3 (Portrait (flipped)) and
; remembers it for this computer.
ChooseLeftOrient(want)
{
    if !LeftMonitor(&mon, &dev) {
        BarTip("Left monitor: needs 3 monitors")
        return
    }
    try IniWrite(want, PORTRAIT_INI, "Orient", A_ComputerName)
    name := (want = 3) ? "Portrait (flipped)" : "Portrait"
    if (LeftOrient() = want) {
        BarTip("Left monitor: already " name " - remembered for this computer", 3000)
        return
    }
    res := SetPortrait(dev, want)
    if (res != 0) {
        BarTip("Left monitor: change FAILED (code " res ")", 4000)
        UpdateOrientLabel()
        return
    }
    WaitPortrait(dev)
    UpdateOrientLabel()
    BarTip("Left monitor: " name " - remembered for this computer", 3000)
}

; ============================================================
;  WORKSPACE: WHICH WINDOWS
; ============================================================

; Name + window handle (0 if not open) for everything Restore moves.
; Visage image viewers are NOT moved - Visage places those itself.
WS_Targets()
{
    return [
        ["PowerScribe",       LargestWindow(PS_EXE)],
        ["Worklist",          FindVisageRole("Worklist")],
        ["StudyNavigator",    FindVisageRole("StudyWin")],
        ["DiagnosticReports", FindVisageRole("Reports")],
        ["Edge",              FindEdgeWindow()],
        ["Hyperspace",        FindWindowByTitle(HYPERSPACE_TITLE)]
    ]
}

; The Edge window you used most recently (front-most in the window
; stack), ignoring untitled helper windows. If several Edge windows are
; open, only this one is moved.
FindEdgeWindow()
{
    for h in WinGetList(EDGE_EXE) {
        if (TitleOf(h) = "")
            continue
        if !GetPlacement(h, &L, &T, &R, &B, &Max)
            continue
        if ((R - L) < 200 || (B - T) < 150)
            continue
        return h
    }
    return 0
}

; True if title contains any of the |-separated fragments
TitleHasAny(title, parts)
{
    for part in StrSplit(parts, "|")
        if (part != "" && InStr(title, part))
            return true
    return false
}

; "Worklist", "StudyWin", "Reports" or "Viewer". Uses the title if it says,
; otherwise what was learned earlier.
GetVisageRole(h)
{
    t := TitleOf(h)
    if TitleHasAny(t, VISAGE_WORKLIST)
        return "Worklist"
    if TitleHasAny(t, VISAGE_STUDYWIN)
        return "StudyWin"
    if TitleHasAny(t, VISAGE_REPORTS)
        return "Reports"
    return VisageRoles.Has(h) ? VisageRoles[h] : "Viewer"
}

; Timer, every 1.5 s: records which Visage window is which while the titles
; still say so, and forgets windows that have closed.
LearnVisageRoles()
{
    dead := []
    for h in VisageRoles
        if !DllCall("IsWindow", "Ptr", h)
            dead.Push(h)
    for h in dead
        VisageRoles.Delete(h)

    for h in WinGetList(VISAGE_EXE) {
        t := TitleOf(h)
        if TitleHasAny(t, VISAGE_WORKLIST)
            VisageRoles[h] := "Worklist"
        else if TitleHasAny(t, VISAGE_STUDYWIN)
            VisageRoles[h] := "StudyWin"
        else if TitleHasAny(t, VISAGE_REPORTS)
            VisageRoles[h] := "Reports"
    }
}

FindVisageRole(role)
{
    for h in WinGetList(VISAGE_EXE)
        if (GetVisageRole(h) = role)
            return h
    return 0
}

; Largest window of a program (by normal size, so minimized windows still count)
LargestWindow(winSpec)
{
    best := 0, bestArea := 0
    for h in WinGetList(winSpec) {
        if !GetPlacement(h, &L, &T, &R, &B, &Max)
            continue
        a := (R - L) * (B - T)
        if (a > bestArea)
            best := h, bestArea := a
    }
    return best
}

; First window whose title contains one of the fragments, skipping browsers etc.
FindWindowByTitle(parts)
{
    for h in WinGetList() {
        if !TitleHasAny(TitleOf(h), parts)
            continue
        exe := ExeOf(h)
        if (exe = "" || InStr(exe, "AutoHotkey"))
            continue
        if InStr("," EXCLUDE_EXES ",", "," exe ",")
            continue
        return h
    }
    return 0
}

; ============================================================
;  WORKSPACE: DEFAULT LAYOUT (rev 17)
; ============================================================

; Left-most and right-most monitors (by left edge). Needs 3+ monitors so
; the Barco sits between them. False otherwise.
WS_SideMonitors(&monL, &monR)
{
    monL := 0, monR := 0
    n := MonitorGetCount()
    if (n < 3)
        return false
    minL := "", maxL := ""
    loop n {
        MonitorGet(A_Index, &l, &t, &r, &b)
        if (minL = "" || l < minL)
            minL := l, monL := A_Index
        if (maxL = "" || l > maxL)
            maxL := l, monR := A_Index
    }
    return (monL && monR && monL != monR)
}

; Puts one window at its WS_DEFAULT spot (un-maximizes it first).
; Returns 1 = placed, 0 = failed, -1 = no default for this window.
WS_DefaultOne(name, h)
{
    if !WS_DEFAULT.Has(name)
        return -1
    if !WS_SideMonitors(&monL, &monR)
        return 0
    d := WS_DEFAULT[name]
    mon := (d[1] = "L") ? monL : monR
    MonitorGetWorkArea(mon, &ml, &mt, &mr, &mb)
    mw := mr - ml, mh := mb - mt
    x := ml + Round(mw * d[2])
    y := mt + Round(mh * d[3])
    w := ml + Round(mw * d[4]) - x
    ht := mt + Round(mh * d[5]) - y
    loop 2 {
        UnmaximizeWindow(h)
        MoveVisible(h, x, y, w, ht)
        Sleep 200
        if (MinMaxOf(h) = 0 && WindowMonitor(h) = mon
            && PosOf(h, &cx, &cy, &cw, &ch) && Abs(cx - x) <= 20 && Abs(cy - y) <= 20)
            return 1
    }
    return 0
}

; Moves a window so its VISIBLE edges land on x, y, w, h. Windows 10/11
; windows have invisible resize borders (~7 px); without this there
; would be gaps between stacked windows. The correction is skipped if it
; looks wrong (over 20 px).
MoveVisible(h, x, y, w, ht)
{
    try WinMove(x, y, w, ht, "ahk_id " h)
    catch
        return false
    Sleep 50
    fr := Buffer(16, 0)
    try {
        if (DllCall("dwmapi\DwmGetWindowAttribute", "Ptr", h, "UInt", 9, "Ptr", fr, "UInt", 16) != 0)
            return true                     ; 9 = DWMWA_EXTENDED_FRAME_BOUNDS
    } catch {
        return true
    }
    if !PosOf(h, &wx, &wy, &ww, &wh)
        return true
    dl := NumGet(fr, 0, "Int") - wx
    dt := NumGet(fr, 4, "Int") - wy
    dr := (wx + ww) - NumGet(fr, 8, "Int")
    db := (wy + wh) - NumGet(fr, 12, "Int")
    for v in [dl, dt, dr, db]
        if (v < 0 || v > 20)
            return true
    if (dl || dt || dr || db)
        try WinMove(x - dl, y - dt, w + dl + dr, ht + dt + db, "ahk_id " h)
    return true
}

; ============================================================
;  WORKSPACE: WIN+D RECOVERY
; ============================================================

; After Win+D, Visage hides its other windows while its main (taskbar)
; window is minimized. Restore that main window first, the same as
; clicking Visage on the taskbar. Returns how many windows it restored.
RestoreVisageApp()
{
    prevDHW := A_DetectHiddenWindows
    DetectHiddenWindows true
    roots := Map()
    for h in WinGetList(VISAGE_EXE) {
        root := DllCall("GetAncestor", "Ptr", h, "UInt", 3, "Ptr")   ; GA_ROOTOWNER
        if root
            roots[root] := true
    }
    did := 0
    for root in roots {
        ; minimized and a real (visible) window
        if (MinMaxOf(root) = -1 && (StyleOf(root) & 0x10000000)) {
            try PostMessage(0x112, 0xF120,,, "ahk_id " root)          ; SC_RESTORE
            did++
        }
    }
    DetectHiddenWindows prevDHW
    if did
        Sleep 500
    return did
}

; The Barco: BARCO_MONITOR if set, otherwise the largest monitor
GetBarcoMonitor()
{
    if BARCO_MONITOR
        return BARCO_MONITOR
    best := 1, bestArea := 0
    loop MonitorGetCount() {
        MonitorGet(A_Index, &l, &t, &r, &b)
        a := (r - l) * (b - t)
        if (a > bestArea)
            best := A_Index, bestArea := a
    }
    return best
}

; The Visage viewer that lives on the Barco (works even while it's minimized)
FindBarcoViewer()
{
    barco := GetBarcoMonitor()
    best := 0, bestArea := 0
    for h in WinGetList(VISAGE_EXE) {
        if (GetVisageRole(h) != "Viewer")
            continue
        if !GetPlacement(h, &L, &T, &R, &B, &Max)
            continue
        if ((R - L) < VIEWER_MIN_W || (B - T) < VIEWER_MIN_H)
            continue
        if (MinMaxOf(h) = -1) {
            mon := MonitorFromPoint((L + R) // 2, (T + B) // 2)
            a := (R - L) * (B - T)
        } else {
            if !PosOf(h, &wx, &wy, &ww, &wh)
                continue
            mon := MonitorFromPoint(wx + ww // 2, wy + wh // 2)
            a := ww * wh
        }
        if (mon = barco && a > bestArea)
            best := h, bestArea := a
    }
    return best
}

; Un-minimize the Barco viewer and make sure it ends up maximized (never moved)
BringBackBarcoViewer(&report)
{
    h := FindBarcoViewer()
    if !h {
        report .= "Barco viewer: not found`n"
        return 0
    }
    if (MinMaxOf(h) = -1) {
        try WinRestore("ahk_id " h)
        Sleep 250
    }
    if !IsMaximized(h) {
        try PostMessage(0x112, 0xF030,,, "ahk_id " h)                 ; SC_MAXIMIZE
        Sleep 300
    }
    ok := IsMaximized(h)
    report .= "Barco viewer: " (ok ? "maximized" : "FAILED") "`n"
    return ok ? 1 : 0
}

; ============================================================
;  WORKSPACE: WINDOW HELPERS
; ============================================================

; WINDOWPLACEMENT: length 0, flags 4, showCmd 8, rcNormalPosition 28-40
GetPlacement(h, &L, &T, &R, &B, &Max)
{
    L := 0, T := 0, R := 0, B := 0, Max := 0
    wp := Buffer(44, 0)
    NumPut("UInt", 44, wp, 0)
    if !DllCall("GetWindowPlacement", "Ptr", h, "Ptr", wp)
        return false
    flags := NumGet(wp, 4, "UInt")
    show  := NumGet(wp, 8, "UInt")
    L := NumGet(wp, 28, "Int")
    T := NumGet(wp, 32, "Int")
    R := NumGet(wp, 36, "Int")
    B := NumGet(wp, 40, "Int")
    ; 3 = maximized; 2 = minimized (flag 2 = it was maximized before minimizing)
    Max := (show = 3 || (show = 2 && (flags & 2))) ? 1 : 0
    return true
}

; True if maximized, including Visage's own full-screen mode (no title bar)
IsMaximized(h)
{
    if (MinMaxOf(h) = 1)
        return true
    if (ExeOf(h) = "vsclient.exe" && !(StyleOf(h) & 0xC00000))
        return true
    return false
}

; Un-maximize (or un-minimize), including Visage's own full-screen mode
UnmaximizeWindow(h)
{
    if (MinMaxOf(h) = -1 || IsMaximized(h)) {
        try PostMessage(0x112, 0xF120,,, "ahk_id " h)                 ; SC_RESTORE
        Sleep 250
        try WinRestore("ahk_id " h)
        Sleep 150
    }
}

MonitorFromPoint(x, y)
{
    loop MonitorGetCount() {
        MonitorGet(A_Index, &l, &t, &r, &b)
        if (x >= l && x < r && y >= t && y < b)
            return A_Index
    }
    return 0
}

WindowMonitor(h)
{
    if !PosOf(h, &x, &y, &w, &hh)
        return 0
    return MonitorFromPoint(x + w // 2, y + hh // 2)
}

; --- Window queries that return a default instead of throwing if the
; --- window has closed
TitleOf(h)
{
    try
        return WinGetTitle("ahk_id " h)
    catch
        return ""
}

ExeOf(h)
{
    try
        return WinGetProcessName("ahk_id " h)
    catch
        return ""
}

MinMaxOf(h)
{
    try
        return WinGetMinMax("ahk_id " h)
    catch
        return 0
}

StyleOf(h)
{
    try
        return WinGetStyle("ahk_id " h)
    catch
        return 0
}

PosOf(h, &x, &y, &w, &hh)
{
    x := 0, y := 0, w := 0, hh := 0
    try {
        WinGetPos(&x, &y, &w, &hh, "ahk_id " h)
        return true
    } catch {
        return false
    }
}

; ============================================================
;  STARTUP SELF-INSTALL
;  Keeps one shortcut in the user's Startup folder pointing at the file
;  that is running right now. Run a newer dated file once and the
;  shortcut moves to it. To stop starting at login, delete "Visage AHK"
;  from the Startup folder (Win+R, shell:startup) - it comes back the
;  next time the script is run by hand.
; ============================================================
EnsureStartup()
{
    if A_IsCompiled
        return
    want := '"' A_ScriptFullPath '"'
    ShortcutInfo(STARTUP_LINK, &target, &args)
    if (target != A_AhkPath || args != want) {
        try FileCreateShortcut(A_AhkPath, STARTUP_LINK, A_ScriptDir, want, "Visage AutoHotkey script")
        catch {
            MsgBox "Couldn't create the Startup shortcut:`n" STARTUP_LINK, "Visage script", 48
            return
        }
    }

    ; Anything else in Startup that launches AutoHotkey would double up hotkeys
    others := ""
    loop files A_Startup "\*.*" {
        if (A_LoopFileFullPath = STARTUP_LINK)
            continue
        if (A_LoopFileExt = "ahk") {
            others .= A_LoopFileName "`n"
        } else if (A_LoopFileExt = "lnk") {
            ShortcutInfo(A_LoopFileFullPath, &t, &a)
            if (InStr(t, ".ahk") || InStr(a, ".ahk") || InStr(t, "AutoHotkey"))
                others .= A_LoopFileName "`n"
        }
    }
    if (others != "")
        MsgBox "These also start AutoHotkey at login and will double up your hotkeys:`n`n" others "`nDelete them from:`n" A_Startup, "Visage script", 48
}

; Target and arguments of a shortcut; both "" if it is missing or unreadable.
; (A failed FileGetShortcut leaves its output variables unset, so they are
; assigned here after the failure, not before the call.)
ShortcutInfo(link, &target, &args)
{
    try {
        FileGetShortcut(link, &target,, &args)
    } catch {
        target := "", args := ""
    }
    if !IsSet(target)
        target := ""
    if !IsSet(args)
        args := ""
}

; ============================================================
;  HELPERS
; ============================================================

; Fire-then-override: true if this press is the 2nd within DOUBLE_MS.
IsDoublePress(id)
{
    static last := Map()
    now := A_TickCount
    prev := last.Has(id) ? last[id] : 0
    if (now - prev < DOUBLE_MS) {
        last[id] := 0      ; a 3rd quick press starts over as a single
        return true
    }
    last[id] := now
    return false
}

NotAssigned(label)
{
    ToolTip label " - shortcut not assigned yet"
    SetTimer () => ToolTip(), -1500
}

; ============================================================
;  LOGIN PICKER
; ============================================================
ShowLoginPicker()
{
    lastWin := WinExist("A")
    CoordMode "Mouse", "Screen"
    MouseGetPos &mx, &my
    g := Gui("+AlwaysOnTop", "Login Picker")
    g.Add("Text",, "Choose login:")
    lb := g.Add("ListBox", "w250 r5", ["Trinity 4x4", "Email/pw", "Email only", "Email pw only", "Set password..."])
    lb.OnEvent("Change", (*) => SubmitLogin(g, lb, lastWin))
    btn := g.Add("Button", "Default", "OK")
    btn.OnEvent("Click", (*) => SubmitLogin(g, lb, lastWin))
    g.OnEvent("Escape", (*) => g.Destroy())
    g.OnEvent("Close", (*) => g.Destroy())
    g.Show("x" mx " y" my)
}

SubmitLogin(g, lb, lastWin)
{
    choice := lb.Text
    g.Destroy()
    if (choice = "Set password...")
    {
        SetTrinityPass()
        return
    }
    if (choice = "" || !lastWin || !WinExist("ahk_id " lastWin))
        return
    ; Get the password BEFORE re-activating the target window: on first use
    ; it shows a prompt, which takes focus. Cancel = no login.
    pw := ""
    if (choice != "Email only")
    {
        pw := GetTrinityPass()
        if (pw = "")
            return
    }
    WinActivate "ahk_id " lastWin
    if !WinWaitActive("ahk_id " lastWin,, 1)
        return
    Sleep 300
    switch choice
    {
        case "Trinity 4x4":
            SendText TrinityUser
            Sleep 300
            Send "{Tab}"
            Sleep 300
            SendText pw
            Sleep 300
            Send "{Enter}"
        case "Email/pw":
            SendText EmailAddr
            Sleep 300
            Send "{Enter}"
            Sleep 3000
            SendText pw
            Sleep 300
            Send "{Enter}"
        case "Email only":
            SendText EmailAddr
            Sleep 300
            Send "{Enter}"
        case "Email pw only":
            SendText pw
            Sleep 300
            Send "{Enter}"
    }
}

; Trinity password for THIS computer, from LOGIN_INI. If none is saved,
; ask once and save it. Returns "" if the user cancels.
GetTrinityPass()
{
    pw := IniRead(LOGIN_INI, "Trinity", "password", "")
    if (pw != "")
        return pw
    return SetTrinityPass("Trinity password for this computer")
}

; Ask for the password and save it (first use, or "Set password..." in
; the login picker after a password change). Returns "" on cancel / blank,
; and then leaves any saved password unchanged.
SetTrinityPass(prompt := "New Trinity password for this computer")
{
    r := InputBox(prompt, "Visage script", "Password")
    if (r.Result != "OK" || r.Value = "")
        return ""
    try IniWrite(r.Value, LOGIN_INI, "Trinity", "password")
    catch
    {
        MsgBox "Could not save the password to:`n" LOGIN_INI, "Visage script", 48
        return ""
    }
    ToolTip "Password saved for this computer"
    SetTimer () => ToolTip(), -1500
    return r.Value
}

; ============================================================
;  UTILITIES
; ============================================================
OpenEdge()
{
    Run "msedge.exe"
}

OpenEAnatomy()
{
    Run "msedge.exe https://www.imaios.com/en/e-Anatomy"
}

; Copy selection, wait for it, URL-encode, search, restore clipboard.
GoogleSearchText()
{
    saved := ClipboardAll()
    A_Clipboard := ""
    Send "^c"
    if !ClipWait(1) {
        A_Clipboard := saved
        return
    }
    q := Trim(A_Clipboard)
    A_Clipboard := saved
    if (q = "")
        return
    Run 'msedge.exe "https://www.google.com/search?q=' UriEncode(q) '"'
}

UriEncode(str)
{
    buf := Buffer(StrPut(str, "UTF-8"))
    StrPut(str, buf, "UTF-8")
    out := ""
    loop buf.Size - 1 {
        b := NumGet(buf, A_Index - 1, "UChar")
        if (b >= 0x30 && b <= 0x39) || (b >= 0x41 && b <= 0x5A)
        || (b >= 0x61 && b <= 0x7A) || b = 0x2D || b = 0x2E || b = 0x5F || b = 0x7E
            out .= Chr(b)
        else
            out .= Format("%{:02X}", b)
    }
    return out
}

; ============================================================
;  JIGGLER - nudges mouse 1px after 10 min physical idle,
;  only while Visage is running.
; ============================================================
VisageKeepAlive()
{
    if (A_TimeIdlePhysical < IDLE_THRESHOLD_MS)
        return
    if !WinExist(VISAGE_EXE)
        return
    DllCall("mouse_event", "UInt", 0x0001, "Int", 1,  "Int", 0, "UInt", 0, "UPtr", 0)
    Sleep 30
    DllCall("mouse_event", "UInt", 0x0001, "Int", -1, "Int", 0, "UInt", 0, "UPtr", 0)
}

; ============================================================
;  AUTO-UPDATE (rev 20) - from GitHub Pages
;  version.txt (one line, e.g. 1.20.1) and main.ahk at AU_BASE_URL.
;  A download is accepted only if it has the @@AHK-AUTOUPDATE@@ marker
;  AND a SCRIPT_VERSION line equal to version.txt. Install: write .new,
;  load-test .new with AutoHotkey /validate (1.20.2; a version that would
;  not start is skipped, so a bad release can't kill the updater on every
;  station), copy this file to .bak, move .new over this file, Reload.
;  Automatic checks install only when idle (AU_TryInstall); Ctrl+Alt+U
;  installs at once. Failures are silent unless the check was manual.
; ============================================================
AU_Check(manual)
{
    global AU_Busy, AU_PendingVer, AU_PendingCode
    if AU_Busy
        return
    AU_Busy := true
    if manual
        ToolTip "Checking for a script update..."
    try
    {
        remoteVer := Trim(AU_HttpGet(AU_BASE_URL "version.txt?nocache=" A_TickCount), " `t`r`n")
        if (remoteVer = "" || !RegExMatch(remoteVer, "^\d+(\.\d+)*$"))
        {
            if manual
                AU_Msg("Couldn't read the version from GitHub. Still on " SCRIPT_VERSION ".")
            return
        }
        if (AU_CompareVersions(remoteVer, SCRIPT_VERSION) <= 0)
        {
            if manual
                AU_Msg("Up to date (version " SCRIPT_VERSION ").")
            return
        }
        newCode := AU_HttpGet(AU_BASE_URL "main.ahk?nocache=" A_TickCount)
        ; Must be a real copy of this script carrying the advertised version.
        ; Blocks an error page, an empty file, or a release where version.txt
        ; was bumped but SCRIPT_VERSION wasn't (would loop forever).
        if (!InStr(newCode, "@@AHK-AUTOUPDATE@@")
            || !RegExMatch(newCode, 'm)^\s*SCRIPT_VERSION\s*:=\s*"' StrReplace(remoteVer, ".", "\.") '"'))
        {
            if manual
                AU_Msg("Version " remoteVer " is posted, but the download failed validation. Skipped.")
            return
        }
        if manual
        {
            AU_Install(newCode, remoteVer, true)
            return
        }
        ; Automatic: wait until the computer is idle (a Reload mid-read
        ; could drop a held F20/Alt or cut a PowerScribe send).
        AU_PendingVer  := remoteVer
        AU_PendingCode := newCode
        SetTimer AU_TryInstall, AU_RETRY_MS
    }
    finally
    {
        AU_Busy := false
        if manual
            ToolTip()
    }
}

; Timer while an update is pending: install once there has been no physical
; input for AU_IDLE_MS, PowerScribe isn't being driven, and no modifier is down.
AU_TryInstall()
{
    global AU_PendingVer, AU_PendingCode
    if (AU_PendingVer = "")
    {
        SetTimer AU_TryInstall, 0
        return
    }
    if (AU_Busy || PS_Busy || A_TimeIdlePhysical < AU_IDLE_MS)
        return
    if (GetKeyState("Alt") || GetKeyState("Ctrl") || GetKeyState("Shift")
        || GetKeyState("LWin") || GetKeyState("RWin"))
        return
    SetTimer AU_TryInstall, 0
    ver := AU_PendingVer, code := AU_PendingCode
    AU_PendingVer := "", AU_PendingCode := ""
    AU_Install(code, ver, false)
}

AU_Install(newCode, newVer, manual)
{
    tmp := A_ScriptFullPath ".new"
    bak := A_ScriptFullPath ".bak"
    try
    {
        if FileExist(tmp)
            FileDelete tmp
        FileAppend newCode, tmp, "UTF-8"
    }
    catch as e
    {
        if manual
            AU_Msg("Update to " newVer " failed: " e.Message)
        return
    }
    ; 1.20.2: make sure the new version would actually start. If it has a
    ; load-time error, installing it would stop this script - and with it
    ; the updater - on every station.
    err := AU_Validate(tmp)
    if (err != "")
    {
        try FileDelete tmp
        if manual
            AU_Msg("Version " newVer " is posted, but it would not start, so it was NOT installed.`n`n" err)
        return
    }
    try
    {
        FileCopy A_ScriptFullPath, bak, true     ; keep the last working copy
        FileMove tmp, A_ScriptFullPath, true     ; swap in the new version
    }
    catch as e
    {
        if manual
            AU_Msg("Update to " newVer " failed: " e.Message)
        return
    }
    try IniWrite(SCRIPT_VERSION, AU_INI, "Updated", "from")
    TrayTip "Updated " SCRIPT_VERSION " -> " newVer, "Visage script"
    Sleep 1500
    Reload
}

; Load-test a script file without running it: AutoHotkey /validate with
; /ErrorStdOut (errors go to stderr, no dialog). Returns "" if it loads,
; otherwise a short reason. Anything unexpected (no exit code, timeout,
; Exec failing) counts as a failure, so the worst case is "no update",
; never a broken install.
AU_Validate(path)
{
    cmd := '"' A_AhkPath '" /ErrorStdOut /validate "' path '"'
    try
        ex := ComObject("WScript.Shell").Exec(cmd)
    catch as e
        return "Could not run the load test: " e.Message
    start := A_TickCount
    while (ex.Status = 0)            ; 0 = still running
    {
        if (A_TickCount - start > 20000)
        {
            try ex.Terminate()
            return "Load test timed out."
        }
        Sleep 100
    }
    code := ex.ExitCode
    if (code = 0)
        return ""
    msg := ""
    try msg := Trim(ex.StdErr.ReadAll(), " `t`r`n")
    if (StrLen(msg) > 600)
        msg := SubStr(msg, 1, 600) "..."
    return "Load test failed (exit code " code ")." (msg != "" ? "`n" msg : "")
}

; At launch: if the previous run just installed an update, say so once.
AU_ShowJustUpdated()
{
    from := IniRead(AU_INI, "Updated", "from", "")
    if (from = "")
        return
    try IniDelete(AU_INI, "Updated", "from")
    TrayTip "Updated from " from " to " SCRIPT_VERSION, "Visage script"
}

AU_Msg(text)
{
    ToolTip()
    MsgBox text, "Visage script - update", 64
}

AU_HttpGet(url)
{
    try
    {
        req := ComObject("WinHttp.WinHttpRequest.5.1")
        req.Open("GET", url, false)
        req.SetRequestHeader("Cache-Control", "no-cache")
        req.SetTimeouts(5000, 5000, 10000, 10000)
        req.Send()
        return (req.Status = 200) ? req.ResponseText : ""
    }
    catch
        return ""
}

AU_CompareVersions(a, b)
{
    pa := StrSplit(a, "."), pb := StrSplit(b, ".")
    loop Max(pa.Length, pb.Length)
    {
        x := (A_Index <= pa.Length) ? Integer(pa[A_Index]) : 0
        y := (A_Index <= pb.Length) ? Integer(pb[A_Index]) : 0
        if (x != y)
            return (x > y) ? 1 : -1
    }
    return 0
}
