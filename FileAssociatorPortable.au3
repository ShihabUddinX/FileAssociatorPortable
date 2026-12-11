#NoTrayIcon
#Region ;**** Directives created by AutoIt3Wrapper_GUI ****
#AutoIt3Wrapper_icon=..\..\App\AppInfo\appicon.ico
#AutoIt3Wrapper_outfile=..\..\FileAssociatorPortable.exe
#AutoIt3Wrapper_Compression=4
#AutoIt3Wrapper_res_requestedExecutionLevel=asInvoker
#AutoIt3Wrapper_Res_Comment=Create custom portable file associations and context menus.
#AutoIt3Wrapper_Res_Description=FileAssociator Portable
#AutoIt3Wrapper_Res_ProductName=FileAssociator Portable
#AutoIt3Wrapper_Res_CompanyName=ShihabUddinX
#AutoIt3Wrapper_Res_Fileversion=3.0.1.0
#AutoIt3Wrapper_Res_ProductVersion=3.0.1.0
#AutoIt3Wrapper_Res_LegalCopyright=Copyright (c) ShihabUddinX. Original work by Erik Pilsits
#AutoIt3Wrapper_Res_LegalTrademarks=ShihabUddinX
#AutoIt3Wrapper_Res_Field=Owner|ShihabUddinX
#AutoIt3Wrapper_Res_Fileversion_AutoIncrement=n
#AutoIt3Wrapper_Res_Field=ProductName|FileAssociator Portable
#AutoIt3Wrapper_Res_Field=InternalName|FileAssociatorPortable
#AutoIt3Wrapper_Res_Field=OriginalFilename|FileAssociatorPortable.exe
#AutoIt3Wrapper_Res_Language=1033
#AutoIt3Wrapper_AU3Check_Parameters=-q -d -w 1 -w 2 -w 3 -w 4 -w 5 -w 6
#AutoIt3Wrapper_Run_Obfuscator=y
#Obfuscator_Parameters=/sf=1 /sv=1 /om /cs=0 /cn=0
#EndRegion ;**** Directives created by AutoIt3Wrapper_GUI ****
; File properties (Details tab of the exe).  The #pragma lines work with Aut2Exe too, the AutoIt3Wrapper lines above only with SciTE4AutoIt.
#pragma compile(FileVersion, 3.0.1.0)
#pragma compile(ProductVersion, 3.0.1.0)
#pragma compile(FileDescription, FileAssociator Portable)
#pragma compile(ProductName, FileAssociator Portable)
#pragma compile(InternalName, FileAssociatorPortable)
#pragma compile(OriginalFilename, FileAssociatorPortable.exe)
#pragma compile(CompanyName, ShihabUddinX)
#pragma compile(LegalCopyright, Copyright ShihabUddinX. Original work by Erik Pilsits)
#pragma compile(LegalTrademarks, ShihabUddinX)
#pragma compile(Comments, Create custom portable file associations and context menus.)

#include <_RegFunc.au3>
#include <_SplashData.au3>
#include <Constants.au3>
#include <ButtonConstants.au3>
#include <GUIConstantsEx.au3>
#include <WindowsConstants.au3>
#include <GuiListView.au3>
#include <GuiImageList.au3>
#include <ListViewConstants.au3>
#include <GuiToolbar.au3>
#include <EditConstants.au3>
#include <UpDownConstants.au3>
#include <ComboConstants.au3>
#include <ListBoxConstants.au3>
#include <StaticConstants.au3>
#include <FileConstants.au3>
#include <Process.au3>
#include <WinAPI.au3>
#include <GuiMenu.au3>
#include <String.au3>
#include <GDIPlus.au3>

Opt("GUIOnEventMode", 1) ; enable GUI events
Opt("GUIEventOptions", 1) ; minimize only sends notification
Opt("TrayMenuMode", 3) ; no tray menu, no auto-check/uncheck on user items
Opt("TrayOnEventMode", 1) ; enable tray events
Opt("MustDeclareVars", 1) ; must declare variables before use
Opt("WinTitleMatchMode", 3) ; exact title match

Global Const $version = "3.0.1.0"
; update checker (see "Update checker" region)
Global Const $UPDATE_VERSION_URL = "https://raw.githubusercontent.com/ShihabUddinX/FileAssociatorPortable/main/.github/version.pfa"
Global Const $UPDATE_RELEASE_URL = "https://github.com/ShihabUddinX/FileAssociatorPortable/releases/tag/"
Global Const $UPDATE_API_URL = "https://api.github.com/repos/ShihabUddinX/FileAssociatorPortable/contents/.github/version.pfa?ref=main"
Global $oUpdate = 0, $hUpdateTimer = 0, $fUpdateManual = False, $iUpdateComErr = 0, $iUpdateStage = 0, $trayupdate
Global Const $aPAEnvNames[15] = ["PortableApps.comLanguageCode", "PortableApps.comLocaleCode2", "PortableApps.comLocaleCode3", _
		"PortableApps.comLocaleglibc", "PortableApps.comLocaleID", "PortableApps.comLocaleWinName", "PortableApps.comLocaleName", _
		"PortableApps.comLanguageCode_Internal", "PortableApps.comLocaleCode2_Internal", "PortableApps.comLocaleCode3_Internal", _
		"PortableApps.comLocaleglibc_Internal", "PortableApps.comLocaleID_Internal", "PortableApps.comLocaleWinName_Internal", _
		"PortableApps.comLocaleName_Internal", "PortableApps.comDisableSplash"]
; Used by early context-menu launchers before the rest of the global state is initialized.
Global Const $sSupportedLocaleGlibc = "|af|am|ar|be|bg|bn|bs|ca|co|cs|cy|da|de|el|en_GB|en_US|eo|es|es_MX|et|eu|fa|fi|fil|fr|ga|gd|gl|he|hi|hr|hu|hy|id|ig|is|it|ja|ka|km|ko|ku|lb|lt|lv|mg|mk|mn|mr|ms|my|nb|nl|pa|pl|ps|pt|pt_BR|ro|ru|sk|sl|sq|sr|sr@latin|st|su|sv|sw|ta|th|tr|tt|tw|ug|uk|ur|uz|vi|yo|zh_CN|zh_TW|zu|"

#Region Commandline
Global $wndMSG, $wndMSG_msg = -1, $hMutex = 0, $hOldWin = 0, $aMutexH[1] = [0], $fOwnShared = False

; Windows 7 (build 7600) is the oldest supported Windows
If _OSBuildNumber() < 7600 Then
	_LanguageMsgBox(16, "FileAssociatorPortable", "FileAssociator Portable needs Windows 7 or newer.")
	Exit
EndIf

; multi-file launcher: started by Explorer for commands that use %%1 (see "Multi-file launcher" region)
If $CmdLine[0] > 1 Then
	If $CmdLine[1] = "env_open" Then
		_EnvOpen()
		Exit
	EndIf
	If $CmdLine[1] = "mixed_open" Or $CmdLine[1] = "mixed_open_admin" Then
		_MixedOpen($CmdLine[1] = "mixed_open_admin")
		Exit
	EndIf
	If $CmdLine[1] = "multi_open" Or $CmdLine[1] = "multi_open_admin" Then
		_MultiOpen($CmdLine[1] = "multi_open_admin")
		Exit
	EndIf
	If $CmdLine[1] = "bg_open" Or $CmdLine[1] = "bg_open_admin" Then
		_BgOpen($CmdLine[1] = "bg_open_admin")
		Exit
	EndIf
EndIf

$wndMSG = _WinAPI_RegisterWindowMessage("FAP_CustomWindowMessage")

; single instance: only ONE copy of the program runs at a time, also not together with an older version
; (PortableFileAssociator / earlier FileAssociatorPortable).  _AlreadyRunning: 0 = no, 1 = this version, 2 = an older version
Local $iRunning = _AlreadyRunning()
If $iRunning = 2 Then
	_OldVersionRunning() ; asks to close the older version (or exits); returns when it was closed
	$iRunning = _AlreadyRunning()
EndIf
If $iRunning <> 0 Then
	Local $iForward = 1 ; 1 = show the main window of the running program
	If $CmdLine[0] > 0 Then
		Switch $CmdLine[1]
			Case "exit"
				$iForward = 0 ; close the running program
			Case "add", "remove"
				$iForward = -1 ; actions of the command line are not forwarded
		EndSwitch
	EndIf
	If $iForward <> -1 Then
		DllCall("user32.dll", "bool", "AllowSetForegroundWindow", "dword", -1) ; ASFW_ANY: the running program may come to the front
		DllCall("user32.dll", "lresult", "SendMessageTimeoutW", "hwnd", 0xFFFF, "uint", $wndMSG, "wparam", $iForward, _
				"lparam", 0, "uint", 2, "uint", 1000, "dword_ptr*", 0) ; HWND_BROADCAST; title may be localized
	EndIf
	Exit
EndIf
#EndRegion Commandline
#Region Init
Global Const $blacklist[7] = ["drives", "files", "folders", "recycle", "exe", "com", ""]
Global Const $aProfileINIs[4] = ["_assoc.ini", "_state.ini", "_types.ini", "_sendto.ini"]
Global Const $settingsdir = @ScriptDir & "\Data\settings"
Global Const $machinedir = @ScriptDir & "\Data\Machine"
Global $machineName = StringRegExpReplace(@ComputerName, '[\\/:*?"<>|]', "_")
If $machineName = "" Then $machineName = "unknown-machine"
Global Const $machineini = $machinedir & "\data-" & $machineName & ".ini"
Global Const $machineSnapshotDir = $machinedir & "\Snapshots\" & $machineName
Global $sPAEnv = "" ; encoded PortableApps.com environment values captured when associations are added
Global $state, $iconchange, $rebuild, $onclose, $aMouse

Global $contextGUI, $nGUI, $Button1, $Button2, $Button3, $Button4, $Button6, $Button8
Global $nProfile, $nNew, $nClone, $nRename, $nRemove
Global $aProfIcons[5][2], $fGDIP = False ; action icon bitmaps (profile buttons + Settings): [n][0] = normal, [n][1] = disabled
Global $iThemeMode = 0, $fDark = False ; theme: 0 = system, 1 = light, 2 = dark
Global $iBgCol = 0xF0F0F0, $iCtrlCol = 0xFFFFFF, $iTextCol = 0x000000, $iLightBg = 0xF0F0F0
Global $rdGUI, $rdEdit, $rdClose, $fReadmeLoaded = False ; embedded Readme window
Global $stCancel
Global $nSettings, $stGUI, $stTheme, $stLanguage, $stAddStart, $stRemoveExit, $stCheckUpd, $stStartMin, $stNoSplash, $stCloseTray, $stDone
Global $fSetAddStart = False, $fSetRemoveExit = True, $fSetCheckUpd = True, $fSetStartMin = False, $fSetCloseTray = False ; Settings (settings.ini)
Global $sLanguageCode = "en_US", $sLanguageBeforeSettings = "en_US", $sLanguageName = "English (United States)"
Global $sThemeBeforeSettings = "system", $fExiting = False
Global $oLanguageStrings = 0, $oLanguageControlSources = 0, $oLanguageWindowSources = 0
Global $aLanguageCodes[1], $iLanguageCount = 0
Global $languageDir = "", $sEmbeddedLanguageFile = "", $fPortableAppsLocale = False
; Localeglibc values from the PortableApps language table; language packs are still enumerated from disk.
Global $aMutedLbl[6][3] ; muted labels: [n][0] = ctrl id, [n][1] = light colour, [n][2] = dark colour
Global Const $aProfIconNames[5] = ["New_Profile", "Clone_Profile", "Rename_Profile", "Remove_Profile", "Settings"]
Global $refreshnow, $trayexit, $traysettings, $trayupdate
Global $hAssocHdr = 0, $hsHdr = 0 ; list view headers (painted by hand in the dark theme)
Global $globalDefChk ; File Types: Global Default FAP Association of the selected association
Global $globalChk, $globalIcon, $globalIdx, $globalBrowse ; File Types: Global Icon of the selected association
Global $fThemeSecond = False
Global $oCustomDraw = 0
Global $hThemeProc = 0
Global $fDarkApi = False, $fDwmDark = False ; Windows 10 dark mode APIs (set in _SettingsLoad)
Global $oGrp = 0, $hGroupHdr = 0 ; group submenus written in this run / group list header
Global $gmGUI, $hGroupLV, $gmAdd, $gmDel, $gmEdit, $gmClose, $geGUI, $geName, $geIcon, $geIconBrowse, $geIconIdx, $gePreview, $geSave, $geCancel, $sGroupEdit = "", $hGroupBack
Global $eGroup, $eGroupBtn, $aGrpBtn
Global $aGUI, $eGUI, $hAssocLV, $aAddBtn, $aDelBtn, $aEditBtn, $aCloseBtn, $aHelpBtn, $sEditName = "", $hReadmeBack, $iSec, $iMode, $iTitle, $iCommand, $dChk, $disChk, $singleChk, $chkFiles, $chkFolders, $chkDrives, $chkRecycle, $chkBackground, $iDriveCmd, $bBtnDrive, $iFolderCmd, $bBtnFolder, $runAdminChk, $cBtn, $sBtn, $hBtn, $bBtn
Global $iAssocIcon, $iAssocIconBrowse, $iAssocIconIndex, $iAssocIconPreview
Global $teGUI, $hTypeLV, $hTypeHdr = 0, $typeEditBtn, $tecancel, $sTypeEdit = "" ; File Types: list window + editor window
Global $tGUI, $icondisplay, $ftypelist, $ftypeAssocFilter, $defassoclist, $hideext, $copyhost, $hostoverride, $ftypeicon, $iconbrowse, $iconindex, $indexupdown, $savetypes, $donetypes
Global $showNewMenu, $newMenuName, $useTemplate, $templateFile
Global $sGUI, $hsLV, $sAdd, $sRemove, $sClear, $sSave, $sDone, $sDummy, $pWndProc = 0, $oldWndProc = 0, $sChanges

Global $aDefaultAssociations[1] = [0], $aDropFiles[1] = [0]

Global Const $FAP_MAX_PATH = 260
Global Const $FAP_SPI_SETNONCLIENTMETRICS = 42
Global Const $FAP_WM_SETTINGCHANGE = 0x1A
Global Const $FAP_WM_DROPFILES = 0x233
Global Const $FAP_HWND_BROADCAST = 0xFFFF
Global Const $FAP_SHCNE_ASSOCCHANGED = 0x8000000
Global Const $FAP_SHCNF_FLUSHNOWAIT = 0x2000
Global Const $FAP_SHCNF_IDLIST = 0x0

Global Const $drive = StringLeft(@ScriptDir, 2) ; get portable drive letter
; get some version info
Global $fVistaOrBetter = False, $fXPOrBetter = False
_OSVersion()

GUIRegisterMsg($WM_COMMAND, "_MY_WM_COMMAND")
GUIRegisterMsg($WM_NOTIFY, "_MY_WM_NOTIFY") ; double-click in the association list = Edit
GUIRegisterMsg(0x002B, "_MY_WM_DRAWITEM") ; custom-drawn buttons, checkboxes and combo-box items
GUIRegisterMsg($FAP_WM_SETTINGCHANGE, "_MY_WM_SETTINGCHANGE") ; Windows theme changed (theme: System)
GUIRegisterMsg($wndMSG, "_MY_CUSTOM_MSG")
GUIRegisterMsg(0x16, "_MY_WM_ENDSESSION") ; WM_ENDSESSION

; create missing directories
If Not FileExists(@ScriptDir & "\Data\settings") Then DirCreate(@ScriptDir & "\Data\settings")
If Not FileExists(@ScriptDir & "\Data\newitems") Then DirCreate(@ScriptDir & "\Data\newitems")
If Not FileExists($machinedir) Then DirCreate($machinedir)

; convert old INIs
If FileExists($settingsdir & "\assoc.ini") Then
	FileMove($settingsdir & "\assoc.ini", $settingsdir & "\default_assoc.ini")
	FileMove($settingsdir & "\state.ini", $settingsdir & "\default_state.ini")
	FileMove($settingsdir & "\icons.ini", $settingsdir & "\default_types.ini")
EndIf

; get current profile and set active (create a default if missing)
Global Const $profileini = $settingsdir & "\profile.ini"
Global Const $settingsini = $settingsdir & "\settings.ini"
_ExeIniMigrateOldName() ; the app used to be called PortableFileAssociator: take over its .ini
_SettingsMigrate() ; first start of this version: take over the old settings (profile.ini, state ini, exe ini)
_SettingsLoad()
_LanguageInitialize()
Global $curProfile = IniRead($profileini, "profile", "active", "__error__")
If $curProfile = "__error__" Or Not FileExists($settingsdir & "\" & $curProfile & "_assoc.ini") Then $curProfile = _GetNextProfile()
Global $associni, $stateini, $typesini, $sendtoini
_SetProfile($curProfile)

FileChangeDir(@ScriptDir) ; set working directory

; operating mode
_OperatingMode()
#EndRegion Init
; GUI loop
While 1
	If IsObj($oUpdate) Then ; update check running: look at it often
		Sleep(150)
		_UpdatePoll()
	Else
		Sleep(1000)
	EndIf
WEnd

#Region Misc Functions
;=======================================================================================
; Misc Functions
;=======================================================================================

Func _OperatingMode()
	Local $arg1 = "", $arg2 = "", $iArg

	If $CmdLine[0] = 0 Then
		; no arguments: the Settings decide (Add associations on start, Start minimized)
	Else ; commandline args:  <mode> [profile name]   (a profile name with spaces can be written with or without "quotes")
		$arg1 = $CmdLine[1]
		For $iArg = 2 To $CmdLine[0]
			If $arg2 <> "" Then $arg2 &= " "
			$arg2 &= $CmdLine[$iArg]
		Next
	EndIf
	If $arg1 Then
		If $arg2 And Not FileExists($settingsdir & "\" & $arg2 & "_assoc.ini") Then
			; passed invalid profile
			_LanguageMsgBox(16, "Error", "Invalid profile.")
			Exit
		EndIf
		Switch $arg1
			Case "add_gui"
				If $arg2 Then _SetProfile($arg2)
				_InitAllGUIs("add_gui")
			Case "add"
				If $arg2 Then _SetProfile($arg2)
				_FileAssociations("add")
				Exit
			Case "remove"
				_FileAssociations("remove")
				Exit
			Case Else
				_LanguageMsgBox(16, "Error", "Invalid command.")
				Exit
		EndSwitch
	Else
		; if no arguments, start GUI
		_InitAllGUIs()
	EndIf
EndFunc

Func _MutexExists($sName)
	; does a named mutex exist (another program has it open)?
	Local $a = DllCall("kernel32.dll", "handle", "OpenMutexW", "dword", 0x100000, "bool", False, "wstr", $sName) ; SYNCHRONIZE
	If @error Then Return False
	If $a[0] Then
		DllCall("kernel32.dll", "bool", "CloseHandle", "handle", $a[0])
		Return True
	EndIf
	Local $aErr = DllCall("kernel32.dll", "dword", "GetLastError")
	Return (Not @error And $aErr[0] = 5) ; access denied = it exists (owned by a program with other rights)
EndFunc

Func _MutexOwn($sName)
	; creates a named mutex and keeps it until the program ends; returns False when it already existed
	Local $a = DllCall("kernel32.dll", "handle", "CreateMutexW", "ptr", 0, "bool", False, "wstr", $sName)
	If @error Then Return True
	Local $aErr = DllCall("kernel32.dll", "dword", "GetLastError")
	If Not @error Then
		If $aErr[0] = 183 Or $aErr[0] = 5 Then Return False ; ERROR_ALREADY_EXISTS / ERROR_ACCESS_DENIED
	EndIf
	$aMutexH[0] += 1
	ReDim $aMutexH[$aMutexH[0] + 1]
	$aMutexH[$aMutexH[0]] = $a[0]
	Return True
EndFunc

Func _LegacyMutexNames()
	; mutex names of the older versions: the name of their exe (PortableFileAssociator.exe, FileAssociatorPortable.exe)
	Local $s = "PortableFileAssociator.exe|FileAssociatorPortable.exe"
	If Not StringInStr("|" & $s & "|", "|" & @ScriptName & "|") Then $s &= "|" & @ScriptName
	Return StringSplit($s, "|", 2)
EndFunc

Func _FindOldVersionWindow()
	; main window of an older version: it was called PortableFileAssociator, later FileAssociatorPortable (like this version)
	Local $h = WinGetHandle("[TITLE:PortableFileAssociator; CLASS:AutoIt v3 GUI]")
	If Not @error And $h Then Return $h
	$h = WinGetHandle("[TITLE:FileAssociatorPortable; CLASS:AutoIt v3 GUI]")
	If Not @error And $h Then Return $h
	Return 0
EndFunc

Func _AlreadyRunning()
	; 0 = nothing runs (this program now owns the mutexes), 1 = this version runs, 2 = an older version runs
	Local $aNames, $i
	; 1. this version: a mutex that does not depend on the name of the exe (the handle stays open until the program ends)
	If Not $fOwnShared Then ; (the second call, after an older version was closed, already owns it)
		If Not _MutexOwn("Local\FileAssociatorPortable_SingleInstance") Then Return 1
		$fOwnShared = True
	EndIf
	; 2. an older version (it cannot see the mutex above, and does not know the message of this version)
	$aNames = _LegacyMutexNames()
	$hOldWin = _FindOldVersionWindow()
	If $hOldWin Then Return 2
	For $i = 0 To UBound($aNames) - 1
		If _MutexExists($aNames[$i]) Then Return 2
	Next
	; 3. nothing runs: take the mutexes of the older versions as well, so an older version that is started later stops, too
	For $i = 0 To UBound($aNames) - 1
		_MutexOwn($aNames[$i])
	Next
	Return 0
EndFunc

Func _CloseOldVersion()
	; older versions close when they get their window message with wParam 0 ("PFA_CustomWindowMessage").  True = gone.
	Local $iMsg = _WinAPI_RegisterWindowMessage("PFA_CustomWindowMessage"), $aNames = _LegacyMutexNames(), $i, $j, $fRunning
	If $hOldWin Then DllCall("user32.dll", "lresult", "SendMessageTimeoutW", "hwnd", $hOldWin, "uint", $iMsg, "wparam", 0, "lparam", 0, "uint", 2, "uint", 15000, "dword_ptr*", 0) ; SMTO_ABORTIFHUNG
	For $i = 1 To 100 ; up to 10 seconds
		$fRunning = False
		If _FindOldVersionWindow() Then $fRunning = True
		For $j = 0 To UBound($aNames) - 1
			If _MutexExists($aNames[$j]) Then $fRunning = True
		Next
		If Not $fRunning Then Return True
		Sleep(100)
	Next
	Return False
EndFunc

Func _OldVersionRunning()
	; an older version of the program runs: tell the user, close it when wanted, otherwise leave
	Local $sArg = ""
	If $CmdLine[0] > 0 Then $sArg = $CmdLine[1]
	If $sArg = "add" Or $sArg = "remove" Then Exit ; actions of the command line are not done while another version runs
	If $sArg = "exit" Then
		_CloseOldVersion()
		Exit
	EndIf
	If 6 <> _LanguageMsgBox(4 + 32 + 256, "FileAssociatorPortable", "An older version of FileAssociatorPortable (PortableFileAssociator) is already running." & @CRLF & @CRLF & _
			"Two versions cannot run at the same time." & @CRLF & "Close the older version and start this one?") Then Exit
	If Not _CloseOldVersion() Then
		_LanguageMsgBox(48, "FileAssociatorPortable", "The older version could not be closed (it may run as administrator)." & @CRLF & @CRLF & _
				"Please close it yourself and start this program again.")
		Exit
	EndIf
EndFunc

Func _MY_CUSTOM_MSG($hWnd, $Msg, $wParam, $lParam)
	#forceref $hWnd, $lParam
	Switch $Msg
		Case $wndMSG
			Switch $wParam
				Case 0
					_Exit()
				Case 1
					AdlibRegister("_ShowFromSecondInstance", 10) ; the program was started again: show the main window (not inside the handler)
			EndSwitch
	EndSwitch
EndFunc

Func _ReadINISections()
	; association sections only ("@group:<name>" sections hold the groups, see _GroupNames)
	Local $section = IniReadSectionNames($associni) ; get sections, INI must have at least 1 section
	If @error Then
		_LanguageMsgBox(0, "Error", "Error reading INI file.")
		If $fExiting Then
			Local $aEmpty[1] = [0]
			Return $aEmpty
		EndIf
		_Exit()
	EndIf
	Local $aOut[1] = [0], $k
	For $k = 1 To $section[0]
		If StringLeft($section[$k], 7) <> "@group:" Then
			$aOut[0] += 1
			ReDim $aOut[$aOut[0] + 1]
			$aOut[$aOut[0]] = $section[$k]
		EndIf
	Next
	Return $aOut
EndFunc

Func _ReadStateINI()
	; Association state is per profile and per computer; the profile INI keeps non-machine metadata.
	Local $sMachineState = IniRead($machineini, $curProfile, "state", "")
	If $sMachineState = "0" Or $sMachineState = "1" Then
		$state = Number($sMachineState)
	Else
		; Older versions stored one shared state. Attribute it only to the first computer that loads it.
		Local $sLegacyMachine = IniRead($stateini, "state", "legacy_machine", "")
		If $sLegacyMachine = "" Then
			$state = Number(IniRead($stateini, "state", "state", "0"))
			If $state <> 1 Then $state = 0
			IniWrite($stateini, "state", "legacy_machine", $machineName)
		ElseIf StringLower($sLegacyMachine) = StringLower($machineName) Then
			$state = Number(IniRead($stateini, "state", "state", "0"))
			If $state <> 1 Then $state = 0
		Else
			$state = 0
		EndIf
		If Not _WriteMachineState($state) Then Exit
	EndIf
	; Keep the legacy state value useful to older app versions without using it as this version's source of truth.
	IniWrite($stateini, "state", "state", $state)
	; get icon refresh setting, 0 = do not refresh (default)
	$rebuild = Number(IniRead($stateini, "state", "refresh", "-1"))
	If $rebuild = -1 Then
		IniWrite($stateini, "state", "refresh", "0")
		$rebuild = 0
	EndIf
	; OnClose: global setting "Remove associations on exit" (settings.ini), 1 = remove associations on exit (default)
	$onclose = Number($fSetRemoveExit)
EndFunc

Func _WriteMachineState($iState)
	If IniWrite($machineini, $curProfile, "state", $iState) = 0 Then
		_LanguageMsgBox(16, "Error", "Could not save the machine-specific association state:" & @CRLF & $machineini)
		Return False
	EndIf
	IniWrite($stateini, "state", "state", $iState)
	$state = $iState
	Return True
EndFunc

Func _MachineSnapshotPath($sSuffix)
	Return $machineSnapshotDir & "\" & $curProfile & $sSuffix
EndFunc

Func _SaveMachineSnapshot()
	Local $aSources[3] = [$associni, $typesini, $sendtoini]
	Local $aSuffixes[3] = ["_assoc.ini", "_types.ini", "_sendto.ini"]
	Local $sTarget

	If Not FileExists($machineSnapshotDir) Then
		If DirCreate($machineSnapshotDir) = 0 Then
			_LanguageMsgBox(16, "Error", "Could not create the machine snapshot folder:" & @CRLF & $machineSnapshotDir)
			Return False
		EndIf
	EndIf
	For $i = 0 To UBound($aSources) - 1
		$sTarget = _MachineSnapshotPath($aSuffixes[$i])
		If FileExists($aSources[$i]) Then
			If FileCopy($aSources[$i], $sTarget, 1) = 0 Then
				_LanguageMsgBox(16, "Error", "Could not save the machine association snapshot:" & @CRLF & $sTarget)
				Return False
			EndIf
		ElseIf FileExists($sTarget) And FileDelete($sTarget) = 0 Then
			_LanguageMsgBox(16, "Error", "Could not update the machine association snapshot:" & @CRLF & $sTarget)
			Return False
		EndIf
	Next
	Return True
EndFunc

Func _PDRIVEToDrive($path)
	Return StringReplace($path, "PDRIVE", $drive, 0, 1)
EndFunc

Func _GetExePath($command)
	Local $exepath

	If StringLeft($command, 1) = '"' Then ; first character is a quote
		$exepath = StringLeft($command, StringInStr($command, '"', 0, 2))
	Else ; first whitespace is end of command
		$exepath = StringLeft($command, StringInStr($command, ' ', 0, 1) - 1)
		If $exepath = "" Then ; no spaces = no extra args
			$exepath = $command
		EndIf
	EndIf
	Return $exepath
EndFunc

Func _GetExeName($command)
	Local $exename

	$exename = _GetExePath($command) ; get EXE path
	$exename = StringReplace($exename, '"', '') ; remove any quotes
	$exename = StringTrimLeft($exename, StringInStr($exename, "\", 0, -1)) ; get EXE name
	Return $exename
EndFunc

Func _PathGetRelative2($sFrom, $sTo)
	Local $asFrom, $asTo, $iDiff, $sRelPath, $i

	If StringRight($sFrom, 1) <> "\" Then $sFrom &= "\" ; add missing trailing \ to $sFrom path
	If StringRight($sTo, 1) <> "\" Then $sTo &= "\" ; add trailing \ to $sTo
	If $sFrom = $sTo Then Return SetError(1, 0, StringTrimRight($sTo, 1)) ; $sFrom equals $sTo
	$asFrom = StringSplit($sFrom, "\")
	$asTo = StringSplit($sTo, "\")
	If $asFrom[1] <> $asTo[1] Then Return SetError(2, 0, StringTrimRight($sTo, 1)) ; drives are different, rel path not possible
	; create rel path
	$i = 2
	$iDiff = 1
	While 1
		If $asFrom[$i] <> $asTo[$i] Then
			$iDiff = $i
			ExitLoop
		EndIf
		$i += 1
	WEnd
	$i = 1
	$sRelPath = ""
	For $j = 1 To $asTo[0]
		If $i >= $iDiff Then
			$sRelPath &= "\" & $asTo[$i]
		EndIf
		$i += 1
	Next
	$sRelPath = StringTrimLeft($sRelPath, 1)
	$i = 1
	For $j = 1 To $asFrom[0]
		If $i > $iDiff Then
			$sRelPath = "..\" & $sRelPath
		EndIf
		$i += 1
	Next
	If StringRight($sRelPath, 1) = "\" Then $sRelPath = StringTrimRight($sRelPath, 1) ; remove trailing \
	If StringLeft($sRelPath, 3) <> "..\" Then $sRelPath = ".\" & $sRelPath
	Return $sRelPath
EndFunc ;  ==> _PathGetRelative2

Func _PathFull2($sRelativePath, $sBasePath = @WorkingDir)
	If Not $sRelativePath Or $sRelativePath = "." Then Return $sBasePath

	; Normalize slash direction.
	Local $sFullPath = StringReplace($sRelativePath, "/", "\") ; Holds the full path (later, minus the root)
	Local Const $sFullPathConst = $sFullPath ; Holds a constant version of the full path.
	Local $sPath ; Holds the root drive/server
	Local $bRootOnly = StringLeft($sFullPath, 1) = "\" And StringMid($sFullPath, 2, 1) <> "\"

	; Check for UNC paths or local drives.  We run this twice at most.  The
	; first time, we check if the relative path is absolute.  If it's not, then
	; we use the base path which should be absolute.
	For $i = 1 To 2
		$sPath = StringLeft($sFullPath, 2)
		If $sPath = "\\" Then
			$sFullPath = StringTrimLeft($sFullPath, 2)
			$sPath &= StringLeft($sFullPath, StringInStr($sFullPath, "\") - 1)
			ExitLoop
		ElseIf StringRight($sPath, 1) = ":" Then
			$sFullPath = StringTrimLeft($sFullPath, 2)
			ExitLoop
		Else
			$sFullPath = $sBasePath & "\" & $sFullPath
		EndIf
	Next

	; If this happens, we've found a funky path and don't know what to do
	; except for get out as fast as possible.  We've also screwed up our
	; variables so we definitely need to quit.
	If $i = 3 Then Return ""

	; Build an array of the path parts we want to use.
	Local $aTemp = StringSplit($sFullPath, "\")
	Local $aPathParts[$aTemp[0]], $j = 0
	For $i = 2 To $aTemp[0]
		If $aTemp[$i] = ".." Then
			If $j Then $j -= 1
		ElseIf Not ($aTemp[$i] = "" And $i <> $aTemp[0]) And $aTemp[$i] <> "." Then
			$aPathParts[$j] = $aTemp[$i]
			$j += 1
		EndIf
	Next

	; Here we re-build the path from the parts above.  We skip the
	; loop if we are only returning the root.
	$sFullPath = $sPath
	If Not $bRootOnly Then
		For $i = 0 To $j - 1
			$sFullPath &= "\" & $aPathParts[$i]
		Next
	Else
		$sFullPath &= $sFullPathConst
		; If we detect more relative parts, remove them by calling ourself recursively.
		If StringInStr($sFullPath, "..") Then $sFullPath = _PathFull2($sFullPath)
	EndIf

	; Clean up the path.
	While StringInStr($sFullPath, ".\")
		$sFullPath = StringReplace($sFullPath, ".\", "\")
	WEnd
	Return $sFullPath
EndFunc   ;==>_PathFull2

Func _ConvertPaths()
	Local $i, $sections, $command

	$sections = _ReadINISections()
	If IsArray($sections) Then
		; remove old keys, convert paths
		For $i = 1 To $sections[0]
			; remove 'default' key from _assoc.ini
			IniDelete($associni, $sections[$i], "default")
			; convert PDRIVE tokens and relative paths
			$command = IniRead($associni, $sections[$i], "command", "")
			If StringInStr($command, "PDRIVE", 1) Then
				$command = _PDRIVEToDrive($command)
				$command = _GetRelCommand($command)
				IniWrite($associni, $sections[$i], "command", "'" & $command & "'")
			EndIf
		Next
	EndIf
EndFunc

Func _CommandSplit($command)
	Local $asCmd[2]

	$asCmd[0] = _GetExePath($command)
	$asCmd[1] = StringTrimLeft($command, StringLen($asCmd[0]) + 1)
	Return $asCmd
EndFunc

Func _GetRelCommand($command)
	Local $aCmd[1]

	$aCmd = _CommandSplit($command)
	$aCmd[0] = StringReplace($aCmd[0], '"', '')
	If StringInStr($aCmd[0], ":\") Then
		; full path, get relative path
		$aCmd[0] = _PathGetRelative2(@ScriptDir, $aCmd[0])
	; else not a full path
	EndIf
	If StringInStr($aCmd[0], ' ') Then $aCmd[0] = '"' & $aCmd[0] & '"'
	$command = $aCmd[0]
	If $aCmd[1] <> "" Then $command &= ' ' & $aCmd[1]
	Return $command
EndFunc

Func _GetFullCommand($command)
	Local $aCmd[2]

	$aCmd = _CommandSplit($command)
	$aCmd[0] = StringReplace($aCmd[0], '"', '')
	If StringInStr($aCmd[0], ".\") Then
		; relative path
		$aCmd[0] = _PathFull2(@ScriptDir & "\" & $aCmd[0])
	; else full path, leave as is
	EndIf
	If StringInStr($aCmd[0], ' ') Then $aCmd[0] = '"' & $aCmd[0] & '"'
	$command = $aCmd[0]
	If $aCmd[1] <> "" Then $command &= ' ' & $aCmd[1]
	Return $command
EndFunc

Func _GetFullIcon($icon)
	Local $aIcon[2]

	$aIcon = StringSplit(StringReplace($icon, '"', ''), ",") ; remove quotes and split
	If StringInStr($aIcon[1], ".\") Then
		; relative path
		$aIcon[1] = _PathFull2(@ScriptDir & "\" & $aIcon[1])
	; else full path, leave as is
	EndIf
	$icon = $aIcon[1]
	If $aIcon[0] > 1 Then $icon &= "," & $aIcon[2]
	Return $icon
EndFunc

Func _SetForegroundWindow($hwnd)
	DllCall("user32.dll", "int", "SetForegroundWindow", "hwnd", $hwnd)
EndFunc

Func _OSVersion()
	Local $OSVERSIONINFOEXW = "dword dwOSVersionInfoSize;dword dwMajorVersion;dword dwMinorVersion;dword dwBuildNumber;dword dwPlatformId;" & _
								"wchar szCSDVersion[128];ushort wServicePackMajor;ushort wServicePackMinor;ushort wSuiteMask;byte wProductType;byte wReserved"
	Local $OSVI = DllStructCreate($OSVERSIONINFOEXW)
	DllStructSetData($OSVI, "dwOSVersionInfoSize", DllStructGetSize($OSVI))
	DllCall("kernel32.dll", "int", "GetVersionExW", "ptr", DllStructGetPtr($OSVI))
	If (DllStructGetData($OSVI, "dwMajorVersion") >= 6) Then $fVistaOrBetter = True
	If (DllStructGetData($OSVI, "dwMajorVersion") >= 5) And (DllStructGetData($OSVI, "dwMinorVersion") >= 1) Then $fXPOrBetter = True
EndFunc

Func _VersionCheckInternal($ver, $fOlder = False)
	; check if internal version against var
	Local $aInternal = StringSplit($version, ".")
	Local $aVer = StringSplit($ver, ".")
	ReDim $aVer[$aInternal[0] + 1] ; make sure they are the same length
	If $fOlder Then
		; check internal version is older
		For $i = 1 To $aInternal[0]
			If Number($aInternal[$i]) < Number($aVer[$i]) Then Return True
		Next
	Else
		; check internal version is newer
		For $i = 1 To $aInternal[0]
			If Number($aInternal[$i]) > Number($aVer[$i]) Then Return True
		Next
	EndIf
	Return False
EndFunc


Func _WinAPI_SHGetFolderPath($nFolder, $dwFlags = 0) ; $SHGFP_TYPE_CURRENT
	Local $path = DllStructCreate("wchar[260]")
	Local $folder = DllCall("shell32.dll", "int", "SHGetFolderPathW", _
											"hwnd", 0, _
											"int", $nFolder, _
											"ptr", 0, _
											"dword", $dwFlags, _
											"ptr", DllStructGetPtr($path) _
											)
	If $folder[0] < 0 Then Return SetError(1, "", "")
	Return DllStructGetData($path, 1)
EndFunc
#EndRegion Misc Functions
#Region GUI Creation Functions (all GUIs)
;=======================================================================================
; GUI Creation Functions (all GUIs)
;=======================================================================================

Func _AppGUIFont($hGUI)
	GUISetFont(9, 400, 0, "Segoe UI", $hGUI)
EndFunc

Func _InitAllGUIs($guimode = "")
	Local $hSplash = 0, $hSplashTimer = 0
	If $guimode = "" Or $guimode = "add_gui" Then $hSplash = _SplashShow($hSplashTimer) ; splash screen (also while "add on start" adds the associations)
	If $fSetCheckUpd Then _UpdateCheckStart(False) ; update check on start (Settings), in the background
	_ThemeLoad() ; read theme setting (system / light / dark)
	_ThemeAppMode() ; (before the windows are created)
	TraySetClick(8) ; show menu only on right-click
	TraySetState(1) ; show tray icon

	_LanguageUpdateTrayTip()

	; ===== message GUI for context menu, active but off screen
	$contextGUI = GUICreate("", 1, 1, -1000, 0, -1, $WS_EX_TOOLWINDOW)
	_AppGUIFont($contextGUI)
	GUISetState()
#Region	===== main GUI & tray
	; Main window: wider layout with clearer grouping and more comfortable spacing.
	$nGUI = GUICreate(_LanguageText("FileAssociatorPortable"), 390, 580, -1, -1, BitOR($WS_CAPTION, $WS_SYSMENU, $WS_MINIMIZEBOX))
	_AppGUIFont($nGUI)
	DllCall("user32.dll", "bool", "ChangeWindowMessageFilterEx", "hwnd", $nGUI, "uint", $wndMSG, "dword", 1, "ptr", 0) ; MSGFLT_ALLOW: a second start (normal rights) can message this window (also as administrator)

	; Primary actions
	$Button1 = GUICtrlCreateButton("Add File Associations", 16, 14, 358, 46, $BS_MULTILINE)
	$Button2 = GUICtrlCreateButton("Remove File Associations", 16, 68, 358, 46, $BS_MULTILINE)

	; Configuration shortcuts
	GUICtrlCreateGroup(" Configuration ", 16, 122, 358, 112)
	$Button3 = GUICtrlCreateButton("Associations", 28, 151, 104, 40, $BS_MULTILINE)
	_LanguageSetTip($Button3, "Associations")
	$Button6 = GUICtrlCreateButton("File Types", 140, 151, 104, 40, $BS_MULTILINE)
	$Button8 = GUICtrlCreateButton("SendTo", 252, 151, 104, 40, $BS_MULTILINE)
	GUICtrlCreateGroup ("",-99,-99,1,1)  ;close group

	; System restore
	GUICtrlCreateGroup(" System Restore ", 16, 250, 358, 76)
	$Button4 = GUICtrlCreateButton("Create System Restore Point", 30, 275, 330, 34, $BS_MULTILINE)
	_LanguageSetTip(-1, "Create a System Restore Point.")
	GUICtrlCreateGroup ("",-99,-99,1,1)  ;close group

	; Profile management
	GUICtrlCreateGroup(" Profile ", 16, 342, 358, 142)
	$nProfile = GUICtrlCreateCombo("", 30, 366, 330, 28, BitOR($CBS_DROPDOWNLIST, $CBS_AUTOHSCROLL, $WS_VSCROLL))
	$nNew = GUICtrlCreatePic("", 68, 413, 32, 32)
	_LanguageSetTip(-1, "New profile")
	GUICtrlSetCursor(-1, 0)
	$nClone = GUICtrlCreatePic("", 142, 413, 32, 32)
	_LanguageSetTip(-1, "Clone profile")
	GUICtrlSetCursor(-1, 0)
	$nRename = GUICtrlCreatePic("", 216, 413, 32, 32)
	_LanguageSetTip(-1, "Rename profile")
	GUICtrlSetCursor(-1, 0)
	$nRemove = GUICtrlCreatePic("", 290, 413, 32, 32)
	_LanguageSetTip(-1, "Remove profile")
	GUICtrlSetCursor(-1, 0)
	GUICtrlCreateGroup ("",-99,-99,1,1)  ;close group
	$aMutedLbl[0][0] = GUICtrlCreateLabel("Profile actions", 30, 450, 330, 18)
	$aMutedLbl[0][1] = 0x666666
	GUICtrlSetFont(-1, 8.5, 400, 0, "Segoe UI")
	GUICtrlSetColor(-1, 0x666666)

	$aMutedLbl[1][0] = GUICtrlCreateLabel("v" & $version, 16, 545)
	$aMutedLbl[1][1] = 0x777777
	GUICtrlSetFont(-1, 8.5, 400, 0, "Segoe UI")
	GUICtrlSetColor(-1, 0x777777)

	; settings icon (opens the Settings window: theme, start / exit options, ...)
	$nSettings = GUICtrlCreatePic("", 342, 533, 32, 32)
	_LanguageSetTip(-1, "Settings")
	GUICtrlSetCursor(-1, 0)

	; GUI events
	GUISetOnEvent($GUI_EVENT_CLOSE, "_MainClose") ; exit, or minimize to the tray (Settings)
	GUISetOnEvent($GUI_EVENT_MINIMIZE, "_HideMainGUI")
	GUISetOnEvent($GUI_EVENT_RESTORE, "_RestoreMainGUI")

	; tray menu
	$traysettings = TrayCreateItem("Settings")
	$refreshnow = TrayCreateItem("Refresh icons now")
	$trayupdate = TrayCreateItem("Check for updates")
	TrayCreateItem("")
	$trayexit = TrayCreateItem("Exit")

	; tray events
	TraySetOnEvent($TRAY_EVENT_PRIMARYDOWN, "_RestoreMainGUI")
	TrayItemSetOnEvent($traysettings, "_TraySettings")
	TrayItemSetOnEvent($refreshnow, "_RefreshNow")
	TrayItemSetOnEvent($trayupdate, "_UpdateCheckManual")
	TrayItemSetOnEvent($trayexit, "_Exit")

	; control events
	GUICtrlSetOnEvent($Button1, "_AddAssociations")
	GUICtrlSetOnEvent($Button2, "_RemoveAssociations")
	GUICtrlSetOnEvent($Button3, "_EditAssocINI")
	GUICtrlSetOnEvent($Button4, "_CreateRestorePoint")
	GUICtrlSetOnEvent($Button6, "_TypesEditGUI")
	GUICtrlSetOnEvent($Button8, "_SendToGUI")
	GUICtrlSetOnEvent($nProfile, "_SetProfileEvent")
	GUICtrlSetOnEvent($nNew, "_NewProfile")
	GUICtrlSetOnEvent($nClone, "_CloneProfile")
	GUICtrlSetOnEvent($nRename, "_RenameProfile")
	GUICtrlSetOnEvent($nRemove, "_RemoveProfile")
	GUICtrlSetOnEvent($nSettings, "_SettingsGUI")

	; set button states
	_ActionButtonsState() ; action buttons
#EndRegion ===== main GUI & tray
#Region	===== association GUI
	; ---- list window: all associations, buttons Add / Delete / Edit / Close
	$aGUI = GUICreate("Associations", 900, 550, -1, -1, BitOR($WS_CAPTION, $WS_SYSMENU), $WS_EX_TOOLWINDOW, $nGUI)
	_AppGUIFont($aGUI)
	GUISetOnEvent($GUI_EVENT_CLOSE, "_aGUIClose") ; close button (X) = Close
	$hAssocLV = _GUICtrlListView_Create($aGUI, "Name|Group|Targets|Options|State", 12, 12, 876, 470, BitOR($WS_BORDER, $LVS_NOSORTHEADER, $LVS_REPORT, $LVS_SHOWSELALWAYS, $LVS_SINGLESEL))
	_GUICtrlListView_SetExtendedListViewStyle($hAssocLV, BitOR($LVS_EX_DOUBLEBUFFER, $LVS_EX_FULLROWSELECT), BitOR($LVS_EX_DOUBLEBUFFER, $LVS_EX_FULLROWSELECT))
	_GUICtrlListView_SetColumnWidth($hAssocLV, 0, 155)
	_GUICtrlListView_SetColumnWidth($hAssocLV, 1, 130)
	_GUICtrlListView_SetColumnWidth($hAssocLV, 2, 290)
	_GUICtrlListView_SetColumnWidth($hAssocLV, 3, 190)
	_GUICtrlListView_SetColumnWidth($hAssocLV, 4, 100)
	$aHelpBtn = GUICtrlCreateButton("?", 12, 495, 40, 36)
	_LanguageSetTip(-1, "Readme")
	$aAddBtn = GUICtrlCreateButton("Add", 64, 495, 110, 36, $BS_MULTILINE)
	_LanguageSetTip(-1, "Add a new association.")
	$aDelBtn = GUICtrlCreateButton("Delete", 184, 495, 110, 36, $BS_MULTILINE)
	_LanguageSetTip(-1, "Delete the selected association.")
	$aEditBtn = GUICtrlCreateButton("Edit", 304, 495, 110, 36, $BS_MULTILINE)
	_LanguageSetTip(-1, "Edit the selected association (or double-click it).")
	$aGrpBtn = GUICtrlCreateButton("Groups...", 424, 495, 140, 36, $BS_MULTILINE)
	_LanguageSetTip(-1, "Create groups: the entries of a group are shown in a submenu with the name and icon of the group.")
	$aCloseBtn = GUICtrlCreateButton("Close", 776, 495, 112, 36, $BS_MULTILINE)
	GUICtrlSetOnEvent($aHelpBtn, "_AssocHelp")
	GUICtrlSetOnEvent($aAddBtn, "_AssocAdd")
	GUICtrlSetOnEvent($aDelBtn, "_DeleteAssocSection")
	GUICtrlSetOnEvent($aEditBtn, "_AssocEdit")
	GUICtrlSetOnEvent($aGrpBtn, "_GroupsFromList")
	GUICtrlSetOnEvent($aCloseBtn, "_aGUIClose")

	; ---- editor window: details of one association (Add / Edit)
	$eGUI = GUICreate("Add Association", 560, 622, -1, -1, BitOR($WS_CAPTION, $WS_SYSMENU), $WS_EX_TOOLWINDOW, $aGUI)
	_AppGUIFont($eGUI)
	GUISetOnEvent($GUI_EVENT_CLOSE, "_AssocCancel") ; close button (X) = Cancel
	GUICtrlCreateGroup("General", 12, 8, 536, 116)
	GUICtrlCreateLabel("Association Name", 24, 28, 180, 16)
	GUICtrlCreateLabel("Associated Types (extensions)", 216, 28, 320, 16)
	$iSec = GUICtrlCreateInput("", 24, 46, 180, 23)
	_LanguageSetTip(-1, "Internal association name. Cannot include ',' or '*'.")
	$iMode = GUICtrlCreateInput("", 216, 46, 320, 23)
	_LanguageSetTip(-1, "File extensions only, separated by | (for example: txt|md|log)." & @CRLF & _
		"Files, folders, drives, recycle bin and background are the tick boxes below." & @CRLF & _
		"Disabled while ""Files"" is ticked (all files).")
	GUICtrlCreateLabel("Group", 24, 78, 200, 16)
	$eGroup = GUICtrlCreateCombo("", 24, 94, 330, 24, BitOR($CBS_DROPDOWNLIST, $WS_VSCROLL))
	_LanguageSetTip(-1, "The entries of a group are shown in a submenu with the name and icon of the group." & @CRLF & "(none): the entry is shown directly in the context menu.")
	$eGroupBtn = GUICtrlCreateButton("Groups...", 362, 93, 110, 25)
	_LanguageSetTip(-1, "Create, rename or delete groups and choose their icons.")
	GUICtrlCreateGroup("", -99, -99, 1, 1) ; close group
	GUICtrlCreateGroup("Also add to", 12, 132, 536, 54)
	$chkFiles = GUICtrlCreateCheckbox("Files", 24, 154, 80, 20)
	_LanguageSetTip(-1, "All files (wildcard *). The extension list is not needed and is disabled.")
	$chkFolders = GUICtrlCreateCheckbox("Folders", 112, 154, 80, 20)
	_LanguageSetTip(-1, "All folders.")
	$chkDrives = GUICtrlCreateCheckbox("Drives", 200, 154, 80, 20)
	_LanguageSetTip(-1, "All drives. Drives have their own ""Drive Command"".")
	$chkRecycle = GUICtrlCreateCheckbox("Recycle Bin", 288, 154, 104, 20)
	_LanguageSetTip(-1, "The Recycle Bin.")
	$chkBackground = GUICtrlCreateCheckbox("Background", 400, 154, 110, 20)
	_LanguageSetTip(-1, "Empty space of a folder window and of the desktop (like ""Open Terminal here"")." & @CRLF & "Use %V for the folder, e.g.  wt.exe -d ""%V"".")
	GUICtrlCreateGroup("", -99, -99, 1, 1) ; close group
	GUICtrlCreateGroup("Options", 12, 194, 536, 54)
	$disChk = GUICtrlCreateCheckbox("Disabled", 24, 216, 100, 20)
	_LanguageSetTip(-1, "Disable this association without deleting its settings.")
	$singleChk = GUICtrlCreateCheckbox("Single file type", 136, 216, 150, 20)
	_LanguageSetTip(-1, "Show this association only when ONE item is selected (hidden when several are selected)." & @CRLF & "Applies to Files, Folders, Drives and extension types (e.g. iso).")
	$runAdminChk = GUICtrlCreateCheckbox("Run as Admin", 298, 216, 130, 20)
	_LanguageSetTip(-1, "Run the command with administrator rights (UAC prompt)." & @CRLF & "Use this for programs that need admin access. Not used for the Recycle Bin.")
	GUICtrlCreateGroup("", -99, -99, 1, 1) ; close group
	GUICtrlCreateGroup("Context menu", 12, 256, 536, 120)
	GUICtrlCreateLabel("Context-menu title", 24, 276, 200, 16)
	$iTitle = GUICtrlCreateInput("", 24, 292, 512, 23)
	_LanguageSetTip(-1, "Text displayed in the Windows context menu.")
	GUICtrlCreateLabel("Context-menu icon", 24, 322, 200, 16)
	GUICtrlCreateLabel("Icon index", 420, 322, 70, 16)
	$iAssocIcon = GUICtrlCreateInput("", 24, 338, 310, 23)
	_LanguageSetTip(-1, "Optional icon file. Supports ICO, EXE and DLL files; relative paths are portable.")
	$iAssocIconBrowse = GUICtrlCreateButton("Browse...", 340, 337, 64, 25)
	$iAssocIconIndex = GUICtrlCreateInput("0", 420, 338, 50, 23)
	_LanguageSetTip(-1, "Icon resource index. Usually 0 for ICO files.")
	$iAssocIconPreview = GUICtrlCreateIcon("", "", 496, 334, 32, 32)
	GUICtrlCreateGroup("", -99, -99, 1, 1) ; close group
	GUICtrlCreateGroup("Commands", 12, 384, 536, 186)
	GUICtrlCreateLabel("Command", 24, 404, 200, 16)
	$iCommand = GUICtrlCreateInput("", 24, 420, 476, 23)
	_LanguageSetTip(-1, "%1 = selected file, folder or drive (one run per item)." & @CRLF & "%%1 = ALL selected items in one run, e.g.  FastCopy.exe %%1  ->  FastCopy.exe ""file1"" ""file2"" ""file3""" & @CRLF & "%V = current folder (background).")
	$bBtn = GUICtrlCreateButton("...", 506, 420, 30, 23)
	GUICtrlCreateLabel("Drive Command", 24, 450, 200, 16)
	$iDriveCmd = GUICtrlCreateInput("", 24, 466, 476, 23)
	_LanguageSetTip(-1, "Command used for drives (only available when ""Drives"" is ticked)." & @CRLF & "Use %1 or %V WITHOUT quotes: a drive path like E:\ ends with a backslash." & @CRLF & "Example:  E:\PortableApps\Terminal\Terminal.exe -d %1" & @CRLF & "If empty, the Command is used for drives too.")
	$bBtnDrive = GUICtrlCreateButton("...", 506, 466, 30, 23)
	GUICtrlCreateLabel("Folder Command", 24, 496, 200, 16)
	$iFolderCmd = GUICtrlCreateInput("", 24, 512, 476, 23)
	_LanguageSetTip(-1, "Command used for folders (only available when ""Folders"" is ticked)." & @CRLF & "Use %1 for the folder, e.g.  FastCopy.exe ""%1""   or  %%1 for all selected folders in one run." & @CRLF & "If empty, the Command is used for folders too (when the association also has other targets).")
	$bBtnFolder = GUICtrlCreateButton("...", 506, 512, 30, 23)
	$aMutedLbl[2][0] = GUICtrlCreateLabel("%1 = one file, %%1 = all selected files, %V = current folder (background).", 24, 542, 512, 16)
	$aMutedLbl[2][1] = 0x666666
	GUICtrlSetFont(-1, 8, 400, 2, "Segoe UI")
	GUICtrlSetColor(-1, 0x666666)
	GUICtrlCreateGroup("", -99, -99, 1, 1) ; close group
	$hBtn = GUICtrlCreateButton("?", 12, 582, 28, 28)
	_LanguageSetTip(-1, "Readme")
	$sBtn = GUICtrlCreateButton("Save", 344, 582, 112, 28)
	$cBtn = GUICtrlCreateButton("Cancel", 464, 582, 84, 28)

	; control events
	GUICtrlSetOnEvent($hBtn, "_AssocHelp") ; help button
	GUICtrlSetOnEvent($eGroupBtn, "_GroupsFromEditor") ; group manager
	GUICtrlSetOnEvent($sBtn, "_SaveAssocSection") ; save button
	GUICtrlSetOnEvent($cBtn, "_AssocCancel") ; cancel button
	GUICtrlSetOnEvent($bBtn, "_BrowseCommand") ; browse command target
	GUICtrlSetOnEvent($bBtnDrive, "_BrowseDriveCommand")
	GUICtrlSetOnEvent($bBtnFolder, "_BrowseFolderCommand")
	GUICtrlSetOnEvent($iAssocIconBrowse, "_BrowseAssocIcon") ; browse context-menu icon
	GUICtrlSetOnEvent($chkFiles, "_AssocUpdateControls") ; target tick boxes enable / disable inputs
	GUICtrlSetOnEvent($chkFolders, "_AssocUpdateControls")
	GUICtrlSetOnEvent($chkDrives, "_AssocUpdateControls")
	GUICtrlSetOnEvent($chkRecycle, "_AssocUpdateControls")
	GUICtrlSetOnEvent($chkBackground, "_AssocUpdateControls")
	_GroupComboFill()
	_AssocUpdateControls()
#EndRegion ===== association GUI
#Region	===== group GUI
	; ---- group manager: name + icon of every group
	$gmGUI = GUICreate("Groups", 460, 330, -1, -1, BitOR($WS_CAPTION, $WS_SYSMENU), $WS_EX_TOOLWINDOW, $aGUI)
	_AppGUIFont($gmGUI)
	GUISetOnEvent($GUI_EVENT_CLOSE, "_GroupsClose")
	$hGroupLV = _GUICtrlListView_Create($gmGUI, "Name|Entries", 12, 12, 436, 260, BitOR($WS_BORDER, $LVS_NOSORTHEADER, $LVS_REPORT, $LVS_SHOWSELALWAYS, $LVS_SINGLESEL))
	_GUICtrlListView_SetExtendedListViewStyle($hGroupLV, BitOR($LVS_EX_DOUBLEBUFFER, $LVS_EX_FULLROWSELECT), BitOR($LVS_EX_DOUBLEBUFFER, $LVS_EX_FULLROWSELECT))
	_GUICtrlListView_SetColumnWidth($hGroupLV, 0, 320)
	_GUICtrlListView_SetColumnWidth($hGroupLV, 1, 90)
	$gmAdd = GUICtrlCreateButton("Add", 12, 286, 84, 28)
	$gmDel = GUICtrlCreateButton("Delete", 104, 286, 84, 28)
	$gmEdit = GUICtrlCreateButton("Edit", 196, 286, 84, 28)
	$gmClose = GUICtrlCreateButton("Close", 364, 286, 84, 28)
	GUICtrlSetOnEvent($gmAdd, "_GroupAdd")
	GUICtrlSetOnEvent($gmDel, "_GroupDelete")
	GUICtrlSetOnEvent($gmEdit, "_GroupEdit")
	GUICtrlSetOnEvent($gmClose, "_GroupsClose")

	; ---- one group (Add / Edit)
	$geGUI = GUICreate("Add Group", 440, 190, -1, -1, BitOR($WS_CAPTION, $WS_SYSMENU), $WS_EX_TOOLWINDOW, $gmGUI)
	_AppGUIFont($geGUI)
	GUISetOnEvent($GUI_EVENT_CLOSE, "_GroupCancel") ; close button (X) = Cancel
	GUICtrlCreateLabel("Group name (shown in the context menu)", 16, 14, 400, 16)
	$geName = GUICtrlCreateInput("", 16, 32, 408, 23)
	GUICtrlCreateLabel("Group icon (optional)", 16, 64, 200, 16)
	GUICtrlCreateLabel("Index", 344, 64, 40, 16)
	$geIcon = GUICtrlCreateInput("", 16, 82, 250, 23)
	_LanguageSetTip(-1, "Optional icon file. Supports ICO, EXE and DLL files; relative paths are portable.")
	$geIconBrowse = GUICtrlCreateButton("Browse...", 272, 81, 64, 25)
	$geIconIdx = GUICtrlCreateInput("0", 344, 82, 44, 23)
	$gePreview = GUICtrlCreateIcon("", "", 394, 78, 32, 32)
	$geSave = GUICtrlCreateButton("Save", 258, 142, 80, 28)
	$geCancel = GUICtrlCreateButton("Cancel", 344, 142, 80, 28)
	GUICtrlSetOnEvent($geIconBrowse, "_GroupBrowseIcon")
	GUICtrlSetOnEvent($geSave, "_GroupSave")
	GUICtrlSetOnEvent($geCancel, "_GroupCancel")
#EndRegion ===== group GUI
#Region	===== types GUI
	; ---- list window: the file types (of one association or of all) with Edit / Done
	$tGUI = GUICreate("Configure File Types", 900, 570, -1, -1, BitOR($WS_CAPTION, $WS_SYSMENU), $WS_EX_TOOLWINDOW, $nGUI)
	_AppGUIFont($tGUI)
	GUISetOnEvent($GUI_EVENT_CLOSE, "_tGUICancel") ; close button (X) = Cancel (Done applies / asks, X does not)

	GUICtrlCreateLabel("Association:", 10, 13, 90, 22)
	$ftypeAssocFilter = GUICtrlCreateCombo("", 110, 8, 320, 25, BitOR($CBS_DROPDOWNLIST, $CBS_AUTOHSCROLL, $WS_VSCROLL))
	_LanguageSetTip(-1, "Filter the file types by their association name. Choose All to show every extension.")
	$globalChk = GUICtrlCreateCheckbox("Global Icon", 10, 42, 120, 22)
	_LanguageSetTip(-1, "One icon for ALL file types of the selected association." & @CRLF & "Only available when an association is selected (not for All associations)." & @CRLF & "While it is on, no separate icon can be chosen for these file types.")
	$globalIcon = GUICtrlCreateInput("", 140, 42, 430, 24)
	_LanguageSetTip(-1, "Global icon file (exe, dll or ico) of the selected association.")
	$globalIdx = GUICtrlCreateInput("0", 580, 42, 60, 24)
	_LanguageSetTip(-1, "Icon index in a multi-icon file (exe or dll).")
	$globalBrowse = GUICtrlCreateButton("...", 650, 42, 32, 24)
	$globalDefChk = GUICtrlCreateCheckbox("Global Default FAP Association", 10, 74, 450, 22, $BS_MULTILINE)
	_LanguageSetTip(-1, "Use the SELECTED association as the Default FAP Association (double-click action) of ALL its file types." & @CRLF & "Only available when an association is selected (not for All associations), and not for an association in a group." & @CRLF & "While it is on, no separate Default FAP Association can be chosen for these file types.")
	$hTypeLV = _GUICtrlListView_Create($tGUI, "File Type|Association|Default FAP Association|Icon|Options", 10, 106, 880, 390, BitOR($WS_BORDER, $LVS_NOSORTHEADER, $LVS_REPORT, $LVS_SHOWSELALWAYS, $LVS_SINGLESEL))
	_GUICtrlListView_SetExtendedListViewStyle($hTypeLV, BitOR($LVS_EX_DOUBLEBUFFER, $LVS_EX_FULLROWSELECT), BitOR($LVS_EX_DOUBLEBUFFER, $LVS_EX_FULLROWSELECT))
	_GUICtrlListView_SetColumnWidth($hTypeLV, 0, 110)
	_GUICtrlListView_SetColumnWidth($hTypeLV, 1, 200)
	_GUICtrlListView_SetColumnWidth($hTypeLV, 2, 240)
	_GUICtrlListView_SetColumnWidth($hTypeLV, 3, 190)
	_GUICtrlListView_SetColumnWidth($hTypeLV, 4, 120)
	$typeEditBtn = GUICtrlCreateButton("Edit", 10, 520, 120, 36, $BS_MULTILINE)
	_LanguageSetTip(-1, "Edit the selected file type (or double-click it).")
	$donetypes = GUICtrlCreateButton("Done", 770, 520, 120, 36, $BS_MULTILINE)

	; ---- editor window: the settings of one file type
	$teGUI = GUICreate("Edit File Type", 465, 332, -1, -1, BitOR($WS_CAPTION, $WS_SYSMENU), $WS_EX_TOOLWINDOW, $tGUI)
	_AppGUIFont($teGUI)
	GUISetOnEvent($GUI_EVENT_CLOSE, "_TypeCancel") ; close button (X) = Cancel
	GUICtrlCreateLabel("File Type:", 10, 16)
	$ftypelist = GUICtrlCreateInput("", 70, 12, 80, 22, $ES_READONLY)
	GUICtrlCreateLabel("Default FAP Association:", 10, 61)
	$defassoclist = GUICtrlCreateCombo("", 10, 81, 200, 25, BitOR($CBS_DROPDOWNLIST, $CBS_AUTOHSCROLL, $WS_VSCROLL))
	_LanguageSetTip(-1, "Default FAP association for the selected extension (double-click action). Windows 8 and newer may keep their protected Default app choice; change that in Windows Settings.")
	$hideext = GUICtrlCreateCheckbox("Hide extension", 160, 8)
	_LanguageSetTip(-1, "Prevent this extension from displaying in Explorer.")
	$copyhost = GUICtrlCreateCheckbox("Copy Host Associations", 160, 28)
	_LanguageSetTip(-1, "Copy any associations present on the Host computer for this extension.")
	$hostoverride = GUICtrlCreateCheckbox("Host Precedence", 180, 48)
	_LanguageSetTip(-1, "If host default association exists, it will take precedence over the FAP default.")
	GUICtrlCreateLabel("", 312, 6, 52, 52, $SS_BLACKFRAME) ; icon frame
	$icondisplay = GUICtrlCreateIcon("", "", 314, 8, 48, 48)
	GUICtrlCreateLabel("Index:", 379, 15)
	$iconindex = GUICtrlCreateInput("0", 379, 35, 55, 23)
	$indexupdown = GUICtrlCreateUpdown($iconindex, BitOR($UDS_ALIGNRIGHT, $UDS_NOTHOUSANDS))
	_LanguageSetTip(-1, "Icon index in a multi-icon file (exe or dll).")
	GUICtrlSetLimit(-1, 0, -10000)
	GUICtrlCreateLabel("Iconfile (exe, dll, or ico):", 10, 114)
	$ftypeicon = GUICtrlCreateInput("", 10, 134, 400, 20)
	_LanguageSetTip(-1, "Icon to display when a Host computer association is not the default action.")
	$iconbrowse = GUICtrlCreateButton("...", 415, 138, 20, 16)
	$showNewMenu = GUICtrlCreateCheckbox("Show in New menu in context menu", 10, 164, 245, 20)
	_LanguageSetTip(-1, "Add this file type to Explorer right-click > New submenu.")
	GUICtrlCreateLabel("New menu name:", 10, 191)
	$newMenuName = GUICtrlCreateInput("", 105, 187, 345, 22)
	_LanguageSetTip(-1, "Display name shown under right-click > New. Default: FAP_<extension> File.")
	$useTemplate = GUICtrlCreateCheckbox("Use template file", 10, 221, 150, 20)
	_LanguageSetTip(-1, "Use Data\newitems\{UPPERCASE_EXTENSION}.{extension}. No custom template selection.")
	$templateFile = GUICtrlCreateInput("", 10, 246, 440, 22, $ES_READONLY)
	_LanguageSetTip(-1, "FAP automatically looks for this exact filename inside Data\newitems.")
	$savetypes = GUICtrlCreateButton("Save", 262, 290, 90, 28)
	$tecancel = GUICtrlCreateButton("Cancel", 358, 290, 90, 28)

	; control events
	GUICtrlSetOnEvent($ftypeAssocFilter, "_FtypeAssocFilterChange")
	GUICtrlSetOnEvent($globalChk, "_GlobalIconUpdate")
	GUICtrlSetOnEvent($globalDefChk, "_GlobalDefaultUpdate")
	GUICtrlSetOnEvent($globalBrowse, "_GlobalBrowseIcon")
	GUICtrlSetOnEvent($typeEditBtn, "_TypeEdit")
	GUICtrlSetOnEvent($donetypes, "_tGUIClose")
	GUICtrlSetOnEvent($copyhost, "_CopyHostToggle")
	GUICtrlSetOnEvent($iconbrowse, "_BrowseIcon")
	GUICtrlSetOnEvent($savetypes, "_SaveTypes")
	GUICtrlSetOnEvent($tecancel, "_TypeCancel")
	GUICtrlSetOnEvent($showNewMenu, "_ShowNewToggle")
	GUICtrlSetOnEvent($useTemplate, "_TemplateToggle")
	GUICtrlSetOnEvent($indexupdown, "_GetIcon")
#EndRegion ===== types GUI
#Region ===== SendTo GUI
	$sGUI = GUICreate("SendTo Configuration", 760, 430, -1, -1, BitOR($WS_CAPTION, $WS_SYSMENU), $WS_EX_TOOLWINDOW, $nGUI)
	_AppGUIFont($sGUI)
	GUISetOnEvent($GUI_EVENT_CLOSE, "_sCancelGUI") ; close button (X) = Cancel (Done asks to save, X does not)
	$hsLV = _GUICtrlListView_Create($sGUI, "Shortcut Name|Path", 10, 10, 740, 320, BitOR($WS_BORDER, $LVS_NOSORTHEADER, $LVS_REPORT, $LVS_SHOWSELALWAYS), _
																					$WS_EX_ACCEPTFILES)
	_GUICtrlListView_SetExtendedListViewStyle($hsLV, BitOR($LVS_EX_DOUBLEBUFFER, $LVS_EX_FULLROWSELECT), BitOR($LVS_EX_DOUBLEBUFFER, $LVS_EX_FULLROWSELECT))
	_GUICtrlListView_SetColumnWidth($hsLV, 0, 180)
	_GUICtrlListView_SetColumnWidth($hsLV, 1, $LVSCW_AUTOSIZE_USEHEADER)
	; subclass the control so we can get our dropfiles message
	$pWndProc = DllCallbackRegister("_MY_WINDOW_PROC", "int", "hwnd;uint;wparam;lparam")
	$oldWndProc = _WinAPI_SetWindowLong($hsLV, $GWL_WNDPROC, DllCallbackGetPtr($pWndProc))
	GUISwitch($sGUI) ; native ListView creation can change AutoIt's current GUI
	$aMutedLbl[3][0] = GUICtrlCreateLabel("Click Add... or drag-and-drop to add SendTo targets.", 16, 344, 728, 24)
	$aMutedLbl[3][1] = 0x555555
	GUICtrlSetFont(-1, 8, 400, 2, "Segoe UI")
	GUICtrlSetColor(-1, 0x555555)
	$sAdd = GUICtrlCreateButton("Add...", 10, 378, 110, 36, $BS_MULTILINE)
	$sRemove = GUICtrlCreateButton("Remove", 130, 378, 110, 36, $BS_MULTILINE)
	$sClear = GUICtrlCreateButton("Clear", 250, 378, 110, 36, $BS_MULTILINE)
	$sSave = GUICtrlCreateButton("Save", 530, 378, 100, 36, $BS_MULTILINE)
	$sDone = GUICtrlCreateButton("Done", 640, 378, 110, 36, $BS_MULTILINE)
	$sDummy = GUICtrlCreateDummy()

	GUICtrlSetOnEvent($sAdd, "_AddSendTo")
	GUICtrlSetOnEvent($sClear, "_ClearSendTo")
	GUICtrlSetOnEvent($sRemove, "_RemoveSendTo")
	GUICtrlSetOnEvent($sSave, "_SaveSendTo")
	GUICtrlSetOnEvent($sDummy, "_sDropAction")
	GUICtrlSetOnEvent($sDone, "_sCloseGUI")
#EndRegion ===== SendTo GUI

#Region	===== Settings GUI
	$stGUI = GUICreate("Settings", 460, 420, -1, -1, BitOR($WS_CAPTION, $WS_SYSMENU), $WS_EX_TOOLWINDOW, $nGUI)
	_AppGUIFont($stGUI)
	GUISetOnEvent($GUI_EVENT_CLOSE, "_SettingsCancel") ; close button (X) = Cancel
	GUICtrlCreateLabel("Language:", 20, 20, 82, 24)
	$stLanguage = GUICtrlCreateCombo("", 110, 16, 330, 26, BitOR($CBS_DROPDOWNLIST, $CBS_AUTOHSCROLL, $WS_VSCROLL))
	_LanguageSetTip(-1, "Choose a language file from App\Languages.")
	GUICtrlCreateLabel("Theme:", 20, 52, 82, 24)
	$stTheme = GUICtrlCreateCombo("", 110, 48, 180, 26, BitOR($CBS_DROPDOWNLIST, $CBS_AUTOHSCROLL, $WS_VSCROLL))
	_LanguageSetTip(-1, "System follows the Windows app theme.")
	$aMutedLbl[5][0] = GUICtrlCreateLabel("Dark controls are custom-drawn on Windows 7 to 11.", 300, 44, 140, 44)
	$aMutedLbl[5][1] = 0x666666
	GUICtrlSetFont(-1, 8, 400, 2, "Segoe UI")
	GUICtrlSetColor(-1, 0x666666)
	$stAddStart = GUICtrlCreateCheckbox("Add associations on start", 20, 98, 420, 26, $BS_MULTILINE)
	_LanguageSetTip(-1, "Add the associations of the active profile automatically when FAP starts.")
	$stRemoveExit = GUICtrlCreateCheckbox("Remove associations on exit", 20, 132, 420, 26, $BS_MULTILINE)
	_LanguageSetTip(-1, "Remove the associations again when FAP is closed.")
	$stCheckUpd = GUICtrlCreateCheckbox("Check for updates on startup", 20, 166, 420, 26, $BS_MULTILINE)
	_LanguageSetTip(-1, "Look for a newer version in the background each time FAP starts.")
	$stStartMin = GUICtrlCreateCheckbox("Start minimized (to the tray)", 20, 200, 420, 26, $BS_MULTILINE)
	_LanguageSetTip(-1, "Off: the main window is shown when FAP starts.")
	$stNoSplash = GUICtrlCreateCheckbox("Disable splash screen", 20, 234, 420, 26, $BS_MULTILINE)
	_LanguageSetTip(-1, "Saved as DisableSplash=true in FileAssociatorPortable.ini (next to the exe).")
	$stCloseTray = GUICtrlCreateCheckbox("Close button (X) minimizes to the tray", 20, 268, 420, 26, $BS_MULTILINE)
	_LanguageSetTip(-1, "Off: the close button exits FAP.")
	$aMutedLbl[4][0] = GUICtrlCreateLabel("Done saves these settings. Cancel and the close button discard unsaved changes.", 20, 306, 420, 36)
	$aMutedLbl[4][1] = 0x666666
	GUICtrlSetFont(-1, 8, 400, 2, "Segoe UI")
	GUICtrlSetColor(-1, 0x666666)
	$stDone = GUICtrlCreateButton("Done", 270, 360, 80, 36, $BS_MULTILINE)
	$stCancel = GUICtrlCreateButton("Cancel", 360, 360, 80, 36, $BS_MULTILINE)
	GUICtrlSetOnEvent($stLanguage, "_LanguageEvent")
	GUICtrlSetOnEvent($stTheme, "_ThemeEvent")
	GUICtrlSetOnEvent($stDone, "_SettingsDone")
	GUICtrlSetOnEvent($stCancel, "_SettingsCancel")
	_SettingsSync()
#EndRegion ===== Settings GUI
#Region	===== Readme GUI
	; the Readme is built into the program (see _ReadmeText), it is shown in this window, no file is written or opened
	$rdGUI = GUICreate("Readme", 940, 600, -1, -1, BitOR($WS_CAPTION, $WS_SYSMENU), $WS_EX_TOOLWINDOW, $nGUI)
	_AppGUIFont($rdGUI)
	GUISetOnEvent($GUI_EVENT_CLOSE, "_ReadmeClose") ; close button (X) = Close
	$rdEdit = GUICtrlCreateEdit("", 10, 10, 920, 545, BitOR($ES_READONLY, $ES_AUTOVSCROLL, $ES_AUTOHSCROLL, $WS_VSCROLL, $WS_HSCROLL))
	GUICtrlSetFont(-1, 9, 400, 0, "Consolas")
	GUICtrlSetLimit(-1, 2000000)
	$rdClose = GUICtrlCreateButton("Close", 855, 562, 75, 28)
	GUICtrlSetOnEvent($rdClose, "_ReadmeClose")
#EndRegion ===== Readme GUI

	_ThemeApply() ; apply light / dark theme to all GUIs

	; populate profile list
	_PopulateProfiles()

	GUISwitch($nGUI) ; switch to main GUI
	; add_gui (command line) = add the associations and start minimized.  Without arguments the Settings decide.
	Local $fAddNow = ($guimode = "add_gui" Or ($guimode = "" And $fSetAddStart))
	Local $fMinNow = ($guimode = "add_gui" Or ($guimode = "" And $fSetStartMin))
	If $fAddNow Then _AddAssociations() ; add the associations while the splash screen is shown (no extra waiting time)
	_SplashHide($hSplash, $hSplashTimer)
	GUISwitch($nGUI) ; deleting the splash window can change the current GUI: always use the main GUI explicitly
	If $fMinNow Then
		GUISetState(@SW_SHOWMINNOACTIVE, $nGUI) ; Start minimized
	Else
		GUISetState(@SW_SHOW, $nGUI) ; show main GUI
		WinActivate($nGUI) ; the splash window had the focus
	EndIf
	_LanguageApplyAll()
EndFunc
#EndRegion GUI Creation Functions (all GUIs)
#Region Main GUI Functions
Func _PopulateProfiles()
	Local $search = FileFindFirstFile($settingsdir & "\*_assoc.ini")
	If $search = -1 Then Return

	Local $profiles = ""
	While 1
		Local $item = FileFindNextFile($search)
		If @error Then ExitLoop

		Local $str = StringLeft($item, StringInStr($item, "_", 0, -1) - 1)
		If $str <> "" Then $profiles &= "|" & $str
	WEnd
	FileClose($search)
	GUICtrlSetData($nProfile, $profiles, $curProfile)
EndFunc

Func _SetProfileEvent()
	_SetProfile()
EndFunc

Func _SetProfile($profile = "")
	; sets the active profile, creates one if it doesn't exist
	If $profile = "" Then
		$curProfile = GUICtrlRead($nProfile) ; read profile
	Else
		$curProfile = $profile
	EndIf

	; set INIs
	IniWrite($profileini, "profile", "active", $curProfile)
	$stateini = $settingsdir & "\" & $curProfile & "_state.ini"
	$associni = $settingsdir & "\" & $curProfile & "_assoc.ini"
	$typesini = $settingsdir & "\" & $curProfile & "_types.ini"
	$sendtoini = $settingsdir & "\" & $curProfile & "_sendto.ini"

	; create new profile INI files
	If Not FileExists($associni) Then
		IniWrite($associni, "Default", "mode", "txt")
		IniWrite($associni, "Default", "title", "|| Open with Notepad")
		IniWrite($associni, "Default", "command", '''notepad.exe "%1"''')
		IniWrite($associni, "Default", "disabled", $GUI_UNCHECKED)
	EndIf
	_MigrateAssocINI() ; older INI: drives / files / folders / recycle / background moved from "mode" to tick boxes
	_MigrateFolderCmd() ; older INI: folders-only command moved to its own Folder Command
	If Not FileExists($stateini) Then
		IniWrite($stateini, "state", "state", "0")
		IniWrite($stateini, "state", "version", $version)
	EndIf

	; version checks and upgrades for existing profiles
	If _VersionCheckInternal(IniRead($stateini, "state", "version", "0.0.0.0")) Then
		; set current version
		IniWrite($stateini, "state", "version", $version)
		; fix my mistake
		For $i = 0 To UBound($blacklist) - 1
			IniDelete($typesini, $blacklist[$i])
			RegDelete("HKCU\Software\Classes\PortableFileAssoc_" & $blacklist[$i])
		Next
		; remove pending entry
		IniDelete($stateini, "state", "pending")
		; rename old _icons.ini
		FileMove($settingsdir & "\" & $curProfile & "_icons.ini", $typesini)
		; convert PDRIVE tokens in old command paths and create relative paths, remove 'default' key from _assoc.ini
		_ConvertPaths()
	EndIf

	; refresh everything
	_InitTypesINI()
	_ReadStateINI()
EndFunc

Func _NewProfile()
	Local $newname = _GetNewProfileName()
	If $newname <> "" Then
		_SetProfile($newname)
		_PopulateProfiles()
	EndIf
EndFunc

Func _CloneProfile()
	Local $newname = _GetNewProfileName()
	If $newname <> "" Then
		For $i = 0 To UBound($aProfileINIs) - 1
			FileCopy($associni, $settingsdir & "\" & $newname & $aProfileINIs[$i])
		Next
		_SetProfile($newname)
		_PopulateProfiles()
	EndIf
EndFunc

Func _GetNewProfileName()
	Local $i = 1
	Local $newname = "New" & $i
	While FileExists($settingsdir & "\" & $newname & "_assoc.ini")
		$i += 1
		$newname = "New" & $i
	WEnd
	Return _VerifyProfileName($newname)
EndFunc

Func _InputName($sTitle, $sPrompt, $sDefault = "", $hParent = 0)
	; themed replacement of InputBox.  Returns the text, "" when cancelled.
	Local $sRet = "", $iOld, $gui, $idIn, $idOK, $idCancel, $msg
	If $hParent = 0 Then $hParent = $nGUI
	GUISetState(@SW_DISABLE, $hParent)
	$iOld = Opt("GUIOnEventMode", 0) ; message loop of its own, back to events afterwards
	$gui = GUICreate($sTitle, 330, 132, -1, -1, BitOR($WS_CAPTION, $WS_SYSMENU), $WS_EX_TOOLWINDOW, $hParent)
	_AppGUIFont($gui)
	GUICtrlCreateLabel($sPrompt, 12, 12, 306, 34)
	$idIn = GUICtrlCreateInput($sDefault, 12, 50, 306, 23)
	$idOK = GUICtrlCreateButton("OK", 160, 92, 75, 26, $BS_DEFPUSHBUTTON)
	$idCancel = GUICtrlCreateButton("Cancel", 243, 92, 75, 26)
	_LanguageApplyGUI($gui)
	_ThemeApply($gui)
	GUISetState(@SW_SHOW, $gui)
	GUICtrlSetState($idIn, $GUI_FOCUS)
	GUICtrlSendMsg($idIn, 0xB1, 0, -1) ; EM_SETSEL: select all
	While 1
		$msg = GUIGetMsg()
		Switch $msg
			Case $GUI_EVENT_CLOSE, $idCancel
				ExitLoop
			Case $idOK
				$sRet = GUICtrlRead($idIn)
				ExitLoop
		EndSwitch
	WEnd
	GUIDelete($gui)
	Opt("GUIOnEventMode", $iOld)
	GUISwitch($hParent)
	GUISetState(@SW_ENABLE, $hParent)
	WinActivate($hParent)
	Return $sRet
EndFunc

Func _VerifyProfileName($newname)
	While 1
		$newname = StringStripWS(_InputName("Profiles...", "Enter new profile name:", $newname, $nGUI), 3) ; spaces inside the name are kept
		If StringRegExp($newname, '[\\/:*?"<>|]') Then
			_LanguageMsgBox(48, "Error", "Name cannot contain illegal characters:" & @CRLF & @TAB & '\ / : * ? " < > |', 0, $nGUI)
		ElseIf FileExists($settingsdir & "\" & $newname & "_assoc.ini") Then
			_LanguageMsgBox(48, "Error", "Profile already exists.", 0, $nGUI)
		Else
			ExitLoop
		EndIf
	WEnd
	Return $newname
EndFunc

Func _RenameProfile()
	Local $newname = _VerifyProfileName(GUICtrlRead($nProfile))
	If $newname <> "" Then
		For $i = 0 To UBound($aProfileINIs) - 1
			FileMove($associni, $settingsdir & "\" & $newname & $aProfileINIs[$i])
		Next
		_SetProfile($newname)
		_PopulateProfiles()
	EndIf
EndFunc

Func _RemoveProfile()
	If 7 = _LanguageMsgBox(4 + 32, "Profiles...", "Really remove profile '" & GUICtrlRead($nProfile) & "'?" & @CRLF & _
					"This operation cannot be undone.", 0, $nGUI) Then Return
	FileDelete($settingsdir & "\" & GUICtrlRead($nProfile) & "_*.ini")
	_SetProfile(_GetNextProfile())
	_PopulateProfiles()
EndFunc

Func _GetNextProfile()
	Local $profile, $search = FileFindFirstFile($settingsdir & "\*_assoc.ini")
	If $search = -1 Then
		$profile = "default"
	Else
		Local $item = FileFindNextFile($search)
		$profile = StringLeft($item, StringInStr($item, "_", 0, -1) - 1)
		FileClose($search)
	EndIf
	Return $profile
EndFunc

Func _ActionButtonsState()
	If $state = 0 Then
		GUICtrlSetState($Button1, $GUI_ENABLE)
		GUICtrlSetState($Button2, $GUI_DISABLE) ; disable remove button
		GUICtrlSetState($Button3, $GUI_ENABLE)
		GUICtrlSetState($nProfile, $GUI_ENABLE)
		GUICtrlSetState($nNew, $GUI_ENABLE)
		GUICtrlSetState($nClone, $GUI_ENABLE)
		GUICtrlSetState($nRename, $GUI_ENABLE)
		GUICtrlSetState($nRemove, $GUI_ENABLE)
		_ProfileIconsSet(True)
	Else
		GUICtrlSetState($Button1, $GUI_DISABLE) ; disable add button
		GUICtrlSetState($Button2, $GUI_ENABLE)
		GUICtrlSetState($Button3, $GUI_DISABLE) ; disable edit button
		GUICtrlSetState($nProfile, $GUI_DISABLE) ; disable profile controls
		GUICtrlSetState($nNew, $GUI_DISABLE)
		GUICtrlSetState($nClone, $GUI_DISABLE)
		GUICtrlSetState($nRename, $GUI_DISABLE)
		GUICtrlSetState($nRemove, $GUI_DISABLE)
		_ProfileIconsSet(False)
	EndIf
EndFunc

Func _AddAssociations()
	_FileAssociations("add")
	_ActionButtonsState() ; set button states
	_LanguageUpdateTrayTip()
EndFunc

Func _RemoveAssociations()
	_FileAssociations("remove")
	_ActionButtonsState() ; set button states
	_LanguageUpdateTrayTip()
EndFunc

Func _MainClose()
	If $fSetCloseTray Then
		_HideMainGUI() ; close button minimizes to the tray (Settings)
	Else
		_Exit()
	EndIf
EndFunc

Func _HideMainGUI()
	GUISetState(@SW_MINIMIZE, $nGUI)
	GUISetState(@SW_HIDE, $nGUI)
EndFunc

Func _ShowFromSecondInstance()
	AdlibUnRegister("_ShowFromSecondInstance")
	_RestoreMainGUI() ; from the tray / minimized
	WinActivate($nGUI)
	Local $aPop = DllCall("user32.dll", "hwnd", "GetWindow", "hwnd", $nGUI, "uint", 6) ; GW_ENABLEDPOPUP: a dialog of the program is open
	If Not @error Then
		If $aPop[0] Then WinActivate($aPop[0])
	EndIf
EndFunc

Func _RestoreMainGUI()
	GUISetState(@SW_SHOW, $nGUI)
	GUISetState(@SW_RESTORE, $nGUI)
EndFunc
#EndRegion Main GUI Functions
#Region System Restore functions
Func _CreateRestorePoint()
	Local $name = _InputName("System Restore", "Enter a name for this restore point:", "", $nGUI)
	If $name <> "" Then
		Local $objSR = ObjGet("winmgmts:{impersonationLevel=impersonate}!root/default:SystemRestore")
		If Not IsObj($objSR) Then
			_LanguageMsgBox(48, "Error", "Could not access System Restore.", 0, $nGUI)
			Return
		EndIf
		GUISetCursor(15, 1, $nGUI)
		Local $ret = $objSR.CreateRestorePoint($name, 12, 100) ; APPLICATION_INSTALL, BEGIN_SYSTEM_CHANGE
		GUISetCursor()
		If $ret Then _LanguageMsgBox(48, "Error", "Error creating Restore Point.", 0, $nGUI)
		$objSR = 0
	EndIf
EndFunc
#EndRegion System Restore functions
#Region Association GUI Functions
;=======================================================================================
; Association GUI Functions
;=======================================================================================

Func _EditAssocINI()
	_RefreshAssocGUI()
	GUISetState(@SW_DISABLE, $nGUI) ; disable main GUI
	WinSetTitle($aGUI, "", _LanguageText("Associations") & " - " & $curProfile)
	GUISetState(@SW_SHOW, $aGUI) ; show the association list
EndFunc

Func _AssocJoin($sA, $sB)
	If $sA = "" Then Return $sB
	Return $sA & ", " & $sB
EndFunc

Func _AssocTargets($sSec)
	; text for the "Targets" column: extensions + the ticked special targets
	Local $s = StringReplace(StringStripWS(IniRead($associni, $sSec, "mode", ""), 8), "|", ", ")
	If _AssocFlag($sSec, "files") Then $s = _AssocJoin($s, _LanguageText("Files"))
	If _AssocFlag($sSec, "folders") Then $s = _AssocJoin($s, _LanguageText("Folders"))
	If _AssocFlag($sSec, "drives") Then $s = _AssocJoin($s, _LanguageText("Drives"))
	If _AssocFlag($sSec, "recycle") Then $s = _AssocJoin($s, _LanguageText("Recycle Bin"))
	If _AssocFlag($sSec, "background") Then $s = _AssocJoin($s, _LanguageText("Background"))
	Return $s
EndFunc

Func _AssocSelected()
	; name of the selected association in the list, "" = nothing selected
	Local $aSel = _GUICtrlListView_GetSelectedIndices($hAssocLV, True)
	If Not IsArray($aSel) Then Return ""
	If $aSel[0] < 1 Then Return ""
	Return _GUICtrlListView_GetItemText($hAssocLV, $aSel[1], 0)
EndFunc

Func _IconToImage($hIL, $sRaw)
	; adds the icon "path[,index]" (INI format) to the image list, returns its image index, -1 = none
	If $sRaw = "" Then Return -1
	Local $s = _GetFullIcon($sRaw), $iC = StringInStr($s, ",", 0, -1), $sPath = $s, $iIdx = 0
	If $iC > 0 And StringIsInt(StringTrimLeft($s, $iC)) Then
		$sPath = StringLeft($s, $iC - 1)
		$iIdx = Number(StringTrimLeft($s, $iC))
	EndIf
	If Not FileExists($sPath) Then Return -1
	Return _GUIImageList_AddIcon($hIL, $sPath, $iIdx)
EndFunc

Func _RefreshAssocGUI($sSelect = "")
	Local $section, $aNames, $i, $idx, $sOpt, $sSel = $sSelect, $iSel = -1, $hIL, $hOld, $sGrp

	If $sSel = "" Then $sSel = _AssocSelected() ; keep the selection
	$section = _ReadINISections() ; get sections
	$aNames = $section
	If $aNames[0] > 1 Then _ArraySort($aNames, 0, 1)
	$hIL = _GUIImageList_Create(16, 16, 5, 1) ; the icon of every association
	$hOld = _GUICtrlListView_SetImageList($hAssocLV, $hIL, 1)
	If $hOld Then _GUIImageList_Destroy($hOld)
	_GUICtrlListView_BeginUpdate($hAssocLV)
	_GUICtrlListView_DeleteAllItems($hAssocLV)
	For $i = 1 To $aNames[0]
		$idx = _GUICtrlListView_AddItem($hAssocLV, $aNames[$i], _IconToImage($hIL, IniRead($associni, $aNames[$i], "icon", "")))
		$sGrp = IniRead($associni, $aNames[$i], "group", "")
		If $sGrp <> "" And Not _GroupExists($sGrp) Then $sGrp = ""
		_GUICtrlListView_AddSubItem($hAssocLV, $idx, $sGrp, 1)
		_GUICtrlListView_AddSubItem($hAssocLV, $idx, _AssocTargets($aNames[$i]), 2)
		$sOpt = ""
		If _AssocFlag($aNames[$i], "single") Then $sOpt = _AssocJoin($sOpt, _LanguageText("Single"))
		If _AssocFlag($aNames[$i], "admin") Then $sOpt = _AssocJoin($sOpt, _LanguageText("Admin"))
		_GUICtrlListView_AddSubItem($hAssocLV, $idx, $sOpt, 3)
		If Number(IniRead($associni, $aNames[$i], "disabled", $GUI_UNCHECKED)) = $GUI_CHECKED Then
			_GUICtrlListView_AddSubItem($hAssocLV, $idx, _LanguageText("Disabled"), 4)
		Else
			_GUICtrlListView_AddSubItem($hAssocLV, $idx, _LanguageText("Enabled"), 4)
		EndIf
		If $aNames[$i] = $sSel Then $iSel = $idx
	Next
	If $iSel = -1 And $aNames[0] > 0 Then $iSel = 0 ; nothing selected before: first entry
	If $iSel >= 0 Then _GUICtrlListView_SetItemSelected($hAssocLV, $iSel, True, True)
	_GUICtrlListView_EndUpdate($hAssocLV)
EndFunc

Func _AssocClearForm()
	GUICtrlSetData($iSec, "")
	GUICtrlSetData($iMode, "")
	GUICtrlSetData($iTitle, "")
	GUICtrlSetData($iCommand, "")
	GUICtrlSetData($iDriveCmd, "")
	GUICtrlSetData($iFolderCmd, "")
	GUICtrlSetData($iAssocIcon, "")
	GUICtrlSetData($iAssocIconIndex, "0")
	GUICtrlSetImage($iAssocIconPreview, "", 0)
	GUICtrlSetState($disChk, $GUI_UNCHECKED)
	GUICtrlSetState($singleChk, $GUI_UNCHECKED)
	GUICtrlSetState($chkFiles, $GUI_UNCHECKED)
	GUICtrlSetState($chkFolders, $GUI_UNCHECKED)
	GUICtrlSetState($chkDrives, $GUI_UNCHECKED)
	GUICtrlSetState($chkRecycle, $GUI_UNCHECKED)
	GUICtrlSetState($chkBackground, $GUI_UNCHECKED)
	GUICtrlSetState($runAdminChk, $GUI_UNCHECKED)
	_GroupComboFill()
	_AssocUpdateControls()
EndFunc

Func _AssocOpenEditor()
	GUISetState(@SW_DISABLE, $aGUI) ; disable the list while the editor is open
	GUISetState(@SW_SHOW, $eGUI)
	GUICtrlSetState($iSec, $GUI_FOCUS)
EndFunc

Func _AssocAdd()
	_AssocClearForm()
	$sEditName = ""
	WinSetTitle($eGUI, "", "Add Association")
	_AssocOpenEditor()
EndFunc

Func _AssocEdit()
	Local $tSec = _AssocSelected()
	If $tSec = "" Then
		_LanguageMsgBox(0 + 64, "Edit Association", "Select an association in the list first.", 0, $aGUI)
		Return
	EndIf
	_AssocClearForm()
	_GetAssocInfo($tSec) ; load the details
	$sEditName = $tSec
	WinSetTitle($eGUI, "", "Edit Association - " & $tSec)
	_AssocOpenEditor()
EndFunc

Func _AssocDblClick()
	AdlibUnRegister("_AssocDblClick")
	If _AssocSelected() <> "" Then _AssocEdit()
EndFunc

Func _AssocEditorClose($sSelect = "")
	GUISetState(@SW_HIDE, $eGUI)
	GUISetState(@SW_ENABLE, $aGUI)
	WinActivate($aGUI)
	_RefreshAssocGUI($sSelect)
EndFunc

Func _AssocCancel()
	_AssocEditorClose()
EndFunc

Func _GetAssocInfo($tSec)
	Local $tMode, $tTitle, $tCommand, $tDrive, $tFolder, $sDisabled, $sIcon, $aIcon, $sRaw

	$tMode = IniRead($associni, $tSec, "mode", "") ; read INI data
	$tTitle = IniRead($associni, $tSec, "title", "")
	$tCommand = ""
	$sRaw = IniRead($associni, $tSec, "command", "")
	If $sRaw <> "" Then $tCommand = _GetFullCommand($sRaw)
	$tDrive = ""
	$sRaw = IniRead($associni, $tSec, "drivecommand", "")
	If $sRaw <> "" Then $tDrive = _GetFullCommand($sRaw)
	$tFolder = ""
	$sRaw = IniRead($associni, $tSec, "foldercommand", "")
	If $sRaw <> "" Then $tFolder = _GetFullCommand($sRaw)
	$sIcon = IniRead($associni, $tSec, "icon", "")
	$sDisabled = Number(IniRead($associni, $tSec, "disabled", $GUI_UNCHECKED)) ; 4 = unchecked
	GUICtrlSetData($iSec, $tSec) ; set control data
	GUICtrlSetData($iMode, $tMode)
	GUICtrlSetData($iTitle, $tTitle)
	GUICtrlSetData($iCommand, $tCommand)
	GUICtrlSetData($iDriveCmd, $tDrive)
	GUICtrlSetData($iFolderCmd, $tFolder)
	$aIcon = _ParseAssocIcon($sIcon)
	GUICtrlSetData($iAssocIcon, $aIcon[0])
	GUICtrlSetData($iAssocIconIndex, $aIcon[1])
	_UpdateAssocIconPreview()
	GUICtrlSetState($disChk, $sDisabled)
	_AssocSetChk($singleChk, Number(IniRead($associni, $tSec, "single", 0)) = 1)
	_AssocSetChk($chkFiles, _AssocFlag($tSec, "files"))
	_AssocSetChk($chkFolders, _AssocFlag($tSec, "folders"))
	_AssocSetChk($chkDrives, _AssocFlag($tSec, "drives"))
	_AssocSetChk($chkRecycle, _AssocFlag($tSec, "recycle"))
	_AssocSetChk($chkBackground, _AssocFlag($tSec, "background"))
	_AssocSetChk($runAdminChk, _AssocFlag($tSec, "admin"))
	_GroupComboFill(IniRead($associni, $tSec, "group", ""))
	_AssocUpdateControls()
EndFunc

Func _SaveAssocSection()
	Local $tSec, $tMode, $tTitle, $tCommand, $tDrive, $tFolder, $sDisabled, $atCommand[1], $sIcon, $i, $aChk
	Local $bFiles, $bFolders, $bDrives, $bRecycle, $bBackground, $bOther, $bDriveOnly, $bUsesMain

	$tSec = StringStripWS(GUICtrlRead($iSec), 8) ; get section to save, no spaces
	If $tSec = "" Then
		_LanguageMsgBox(0 + 48, "Error", "Association Name cannot be blank.", 0, $eGUI)
		Return
	EndIf
	If StringLeft($tSec, 1) = "@" Then
		_LanguageMsgBox(0 + 48, "Error", "Association Name cannot start with '@'.", 0, $eGUI)
		Return
	EndIf
	If StringInStr($tSec, '*') Or StringInStr($tSec, ',') Then
		_LanguageMsgBox(0 + 48, "Error", "Association Name cannot contain ',' or '*' characters.", 0, $eGUI)
		Return
	EndIf

	; targets: tick boxes + file extensions
	$bFiles = _IsChk($chkFiles)
	$bFolders = _IsChk($chkFolders)
	$bDrives = _IsChk($chkDrives)
	$bRecycle = _IsChk($chkRecycle)
	$bBackground = _IsChk($chkBackground)
	$tMode = StringStripWS(GUICtrlRead($iMode), 8) ; extensions, no spaces
	If $bFiles Then $tMode = "" ; "Files" = every file (* wildcard), extensions are not needed
	$aChk = _SplitAssociationModes($tMode)
	For $i = 1 To $aChk[0]
		Switch StringLower($aChk[$i])
			Case "file", "files", "folder", "folders", "drive", "drives", "recycle", "background"
				_LanguageMsgBox(0 + 48, "Error", "'" & $aChk[$i] & "' is not a file extension." & @CRLF & _
						"Use the tick boxes (Files, Folders, Drives, Recycle Bin, Background) for these targets.", 0, $eGUI)
				Return
		EndSwitch
	Next
	$bUsesMain = ($bFiles Or $bRecycle Or $bBackground Or $tMode <> "") ; targets that use the main Command
	If Not $bUsesMain And Not $bFolders And Not $bDrives Then
		_LanguageMsgBox(0 + 48, "Error", "Select at least one target: enter file extensions or tick Files, Folders, Drives, Recycle Bin or Background.", 0, $eGUI)
		Return
	EndIf

	$tCommand = GUICtrlRead($iCommand)
	$tDrive = GUICtrlRead($iDriveCmd)
	$tFolder = GUICtrlRead($iFolderCmd)
	If Not $bDrives Then $tDrive = ""
	If Not $bFolders Then $tFolder = ""
	If StringStripWS($tDrive, 8) = "" Then $tDrive = ""
	If StringStripWS($tFolder, 8) = "" Then $tFolder = ""
	If Not $bUsesMain Then
		$tCommand = "" ; only folders / drives: they use their own commands
		If $bDrives And $tDrive = "" Then
			_LanguageMsgBox(0 + 48, "Error", "Drive Command cannot be blank when the association is only for drives (and folders).", 0, $eGUI)
			Return
		EndIf
		If $bFolders And $tFolder = "" Then
			_LanguageMsgBox(0 + 48, "Error", "Folder Command cannot be blank when the association is only for folders (and drives).", 0, $eGUI)
			Return
		EndIf
	ElseIf StringStripWS($tCommand, 8) = "" Then
		_LanguageMsgBox(0 + 48, "Error", "Command cannot be blank.", 0, $eGUI)
		Return
	EndIf

	IniReadSection($associni, $tSec) ; an association with this name already exists?
	If Not @error And $tSec <> $sEditName Then ; (editing an association keeps its own name)
		If 7 = _LanguageMsgBox(4 + 32 + 256, "Save Association", "An association named '" & $tSec & "' already exists." & @CRLF & "Overwrite it?", 0, $eGUI) Then Return
	EndIf

	$tTitle = GUICtrlRead($iTitle)
	If GUICtrlRead($iAssocIcon) <> "" And Not FileExists(GUICtrlRead($iAssocIcon)) Then
		_LanguageMsgBox(48, "Context-menu icon", "The selected icon file does not exist:" & @CRLF & GUICtrlRead($iAssocIcon), 0, $eGUI)
		Return
	EndIf
	If $tCommand <> "" Then
		$atCommand = _CommandSplit($tCommand)
		If StringInStr($atCommand[0], "%") Then
			_LanguageMsgBox(0 + 48, "Error", "Command cannot use environment variables.", 0, $eGUI)
			Return
		EndIf
	EndIf
	If $tDrive <> "" Then
		$atCommand = _CommandSplit($tDrive)
		If StringInStr($atCommand[0], "%") Then
			_LanguageMsgBox(0 + 48, "Error", "Drive Command cannot use environment variables.", 0, $eGUI)
			Return
		EndIf
	EndIf
	If $tFolder <> "" Then
		$atCommand = _CommandSplit($tFolder)
		If StringInStr($atCommand[0], "%") Then
			_LanguageMsgBox(0 + 48, "Error", "Folder Command cannot use environment variables.", 0, $eGUI)
			Return
		EndIf
	EndIf
	If BitAND(GUICtrlRead($disChk), $GUI_CHECKED) Then
		$sDisabled = $GUI_CHECKED
	Else
		$sDisabled = $GUI_UNCHECKED
	EndIf

	Local $sGrp = GUICtrlRead($eGroup)
	If $sGrp = "(none)" Then $sGrp = ""
	If $sGrp = "" Then
		IniDelete($associni, $tSec, "group")
	Else
		IniWrite($associni, $tSec, "group", $sGrp)
	EndIf
	IniWrite($associni, $tSec, "mode", $tMode) ; write INI data (extensions only)
	IniWrite($associni, $tSec, "title", $tTitle)
	If $tCommand = "" Then
		IniDelete($associni, $tSec, "command")
	Else
		IniWrite($associni, $tSec, "command", "'" & _GetRelCommand($tCommand) & "'")
	EndIf
	If $tDrive = "" Then
		IniDelete($associni, $tSec, "drivecommand")
	Else
		IniWrite($associni, $tSec, "drivecommand", "'" & _GetRelCommand($tDrive) & "'")
	EndIf
	If $tFolder = "" Then
		IniDelete($associni, $tSec, "foldercommand")
	Else
		IniWrite($associni, $tSec, "foldercommand", "'" & _GetRelCommand($tFolder) & "'")
	EndIf
	_AssocWriteFlag($tSec, "files", $bFiles)
	_AssocWriteFlag($tSec, "folders", $bFolders)
	_AssocWriteFlag($tSec, "drives", $bDrives)
	_AssocWriteFlag($tSec, "recycle", $bRecycle)
	_AssocWriteFlag($tSec, "background", $bBackground)
	$sIcon = _GetRelAssocIcon(GUICtrlRead($iAssocIcon), Number(GUICtrlRead($iAssocIconIndex)))
	If $sIcon = "" Then
		IniDelete($associni, $tSec, "icon")
	Else
		IniWrite($associni, $tSec, "icon", $sIcon)
	EndIf
	IniWrite($associni, $tSec, "disabled", $sDisabled) ; 1 = checked, 4 = unchecked
	_AssocWriteFlag($tSec, "single", _IsChk($singleChk))
	_AssocWriteFlag($tSec, "admin", _IsChk($runAdminChk)) ; run as administrator ; single selected item only
	If $sEditName <> "" And $sEditName <> $tSec Then ; renamed: the old entry is removed, its Global Icon (File Types window) moves along
		Local $sGI = IniRead($associni, $sEditName, "globalicon", ""), $sGO = IniRead($associni, $sEditName, "globaliconon", "")
		If $sGI <> "" Then IniWrite($associni, $tSec, "globalicon", $sGI)
		If $sGO <> "" Then IniWrite($associni, $tSec, "globaliconon", $sGO)
		If IniRead($associni, $sEditName, "globaldefault", "") <> "" Then IniWrite($associni, $tSec, "globaldefault", IniRead($associni, $sEditName, "globaldefault", ""))
		IniDelete($associni, $sEditName)
	EndIf
	_AssocEditorClose($tSec) ; back to the list, the saved association is selected
EndFunc

Func _ParseAssocIcon($sIcon)
	Local $aResult[2] = ["", "0"], $iComma
	$sIcon = StringReplace($sIcon, '"', '')
	$iComma = StringInStr($sIcon, ",", 0, -1)
	If $iComma > 0 Then
		$aResult[0] = StringLeft($sIcon, $iComma - 1)
		$aResult[1] = StringTrimLeft($sIcon, $iComma)
	Else
		$aResult[0] = $sIcon
	EndIf
	If Not StringIsInt($aResult[1]) Then $aResult[1] = "0"
	If Number($aResult[1]) <> 0 Then $aResult[1] = _WindowsIndexToAITIndex(Number($aResult[1]))
	If $aResult[0] <> "" Then $aResult[0] = _GetFullIcon($aResult[0])
	Return $aResult
EndFunc

Func _GetRelAssocIcon($sPath, $iIndex = 0)
	$sPath = StringStripWS(StringReplace($sPath, '"', ''), 3)
	If $sPath = "" Then Return ""
	If Not FileExists($sPath) Then Return SetError(1, 0, "")
	If StringInStr($sPath, ":\") Then $sPath = _PathGetRelative2(@ScriptDir, $sPath)
	If $iIndex <> 0 Then $sPath &= "," & _AITIndexToWindowsIndex($iIndex)
	Return $sPath
EndFunc

Func _UpdateAssocIconPreview()
	Local $sPath = GUICtrlRead($iAssocIcon)
	Local $iIndex = Number(GUICtrlRead($iAssocIconIndex))
	If $sPath <> "" And FileExists($sPath) Then
		GUICtrlSetImage($iAssocIconPreview, $sPath, $iIndex)
	Else
		GUICtrlSetImage($iAssocIconPreview, "", 0)
	EndIf
EndFunc

Func _BrowseAssocIcon()
	Local $sPath = GUICtrlRead($iAssocIcon)
	Local $sInitial = @ScriptDir
	If $sPath <> "" Then
		If StringInStr($sPath, ",") Then $sPath = StringLeft($sPath, StringInStr($sPath, ",", 0, -1) - 1)
		If FileExists($sPath) Then $sInitial = $sPath
	EndIf
	$sPath = FileOpenDialog("Choose context-menu icon", $sInitial, "Icon and resource files (*.ico;*.exe;*.dll)|All files (*.*)", 1, "", $eGUI)
	If @error Then Return
	GUICtrlSetData($iAssocIcon, $sPath)
	_UpdateAssocIconPreview()
EndFunc

Func _DeleteAssocSection()
	Local $tSec = _AssocSelected()
	If $tSec = "" Then
		_LanguageMsgBox(0 + 64, "Delete Association", "Select an association in the list first.", 0, $aGUI)
		Return
	EndIf

	Local $sections = _ReadINISections()
	If $sections[0] = 1 Then ; last section, do not allow deletion
		_LanguageMsgBox(0 + 48, "Error", "You cannot delete the last file association." & @CRLF & _
							"Please add another association before deleting this one.", 0, $aGUI)
		Return
	EndIf

	If 7 = _LanguageMsgBox(4 + 32 + 256, "Delete Association", "Delete the association '" & $tSec & "'?", 0, $aGUI) Then Return ; confirmation
	IniDelete($associni, $tSec) ; delete INI section
	_RefreshAssocGUI()
EndFunc

Func _AssocHelp() ; help: the Readme is embedded in this program (_ReadmeText), shown in its own window
	If Not $fReadmeLoaded Then
		GUICtrlSetData($rdEdit, _ReadmeText())
		GUICtrlSendMsg($rdEdit, 0xB1, 0, 0) ; EM_SETSEL: nothing selected
		$fReadmeLoaded = True
	EndIf
	$hReadmeBack = $aGUI ; the list window, or the editor when it is open
	If BitAND(WinGetState($eGUI), 2) Then $hReadmeBack = $eGUI
	GUISetState(@SW_DISABLE, $hReadmeBack)
	GUISetState(@SW_SHOW, $rdGUI)
EndFunc

Func _ReadmeClose()
	GUISetState(@SW_HIDE, $rdGUI)
	GUISetState(@SW_ENABLE, $hReadmeBack)
	WinActivate($hReadmeBack)
EndFunc

Func _BrowseCommand()
	_BrowseCommandFor($iCommand, False)
EndFunc

Func _BrowseDriveCommand()
	_BrowseCommandFor($iDriveCmd, True)
EndFunc

Func _BrowseFolderCommand()
	_BrowseCommandFor($iFolderCmd, False)
EndFunc

Func _BrowseCommandFor($idInput, $bDrive)
	Local $path, $bBackgroundOnly

	$path = StringReplace(_GetExePath(GUICtrlRead($idInput)), '"', '') ; remove quotes
	$path = StringLeft($path, StringInStr($path, "\", 0, -1)) ; get path
	$path = FileOpenDialog("Browse for Command target...", $path, "All (*.*)", 1 + 3)
	If Not @error Then
		If StringInStr($path, ' ') Then $path = '"' & $path & '"'
		$bBackgroundOnly = (_IsChk($chkBackground) And Not (_IsChk($chkFiles) Or _IsChk($chkFolders) Or _IsChk($chkRecycle) Or _IsChk($chkDrives) Or StringStripWS(GUICtrlRead($iMode), 8) <> ""))
		If $bDrive Then
			$path &= ' %1' ; drive paths end with \, so no quotes
		ElseIf $bBackgroundOnly Then
			$path &= ' "%V"' ; background = current folder
		Else
			$path &= ' "%1"'
		EndIf
		GUICtrlSetData($idInput, $path)
	EndIf
EndFunc

Func _aGUIClose()
	_InitTypesINI() ; refresh types INI
	GUISetState(@SW_HIDE, $aGUI) ; hide assoc GUI
	GUISetState(@SW_ENABLE, $nGUI) ; enable main GUI
	WinActivate($nGUI) ; bring to front
EndFunc
#EndRegion Association GUI Functions
#Region Types GUI Functions
;=======================================================================================
; Types GUI Functions
;=======================================================================================

Func _InitTypesINI()
	Local $iniftypes, $ftypes, $i, $icon, $aIcon[1]

	$ftypes = _FtypeToArray(_ReadINISections())
	; clear unused types sections
	$iniftypes = IniReadSectionNames($typesini)
	If IsArray($iniftypes) Then
		For $i = 1 To $iniftypes[0]
			_ArraySearch($ftypes, $iniftypes[$i]) ; search active ftypes array for icon ftype
			If @error Then ; ftype not active
				IniDelete($typesini, $iniftypes[$i])
			EndIf
		Next
	EndIf
	; convert old icon paths, write new or empty icons
	For $i = 1 To $ftypes[0]
		$icon = IniRead($typesini, $ftypes[$i], "icon", "")
		; convert old icon paths
		If StringInStr($icon, "PDRIVE", 1) Then
			$aIcon = StringSplit($icon, ",")
			$icon = _PathGetRelative2(@ScriptDir, _PDRIVEToDrive($aIcon[1]))
			If $aIcon[0] > 1 Then $icon &= "," & $aIcon[2]
			IniWrite($typesini, $ftypes[$i], "icon", $icon)
		EndIf
		If $icon = "" Then ; no icon set, use associated program
			$icon = _FtypeToEXE($ftypes[$i])
			IniWrite($typesini, $ftypes[$i], "icon", $icon)
		EndIf
	Next
EndFunc

Func _TypesEditGUI()
	_PopulateFtypeAssociationFilter()
	_GlobalIconUpdate()
	_GlobalDefaultUpdate()
	GUISetState(@SW_DISABLE, $nGUI)
	WinSetTitle($tGUI, "", _LanguageText("Configure File Types") & " - " & $curProfile)
	GUISetState(@SW_SHOW, $tGUI)
EndFunc

Func _PopulateFtypeAssociationFilter()
	Local $aSections = _ReadINISections(), $aNames[1] = [0]
	; Only show associations that contain at least one real file extension.
	; Associations made exclusively of special shell targets are not file-type groups.
	For $i = 1 To $aSections[0]
		If Not _AssociationHasFileTypes($aSections[$i]) Then ContinueLoop
		$aNames[0] += 1
		_ArrayAdd($aNames, $aSections[$i])
	Next
	If $aNames[0] > 1 Then _ArraySort($aNames, 0, 1)
	GUICtrlSetData($ftypeAssocFilter, "|(All associations)|" & _ArrayToString($aNames, "|", 1), "(All associations)")
	_GlobalIconLoad("(All associations)")
	_PopulateFtypeListForAssociation("(All associations)")
EndFunc

Func _FtypeAssocFilterChange()
	_GlobalIconLoad(GUICtrlRead($ftypeAssocFilter)) ; Global Icon of the selected association
	_PopulateFtypeListForAssociation(GUICtrlRead($ftypeAssocFilter))
	_GlobalIconUpdate()
	_GlobalDefaultUpdate()
EndFunc

Func _SplitAssociationModes($sMode)
	; StringSplit sets @error when a single mode has no delimiter.
	; Treat that value as a one-item mode list instead of dropping the association.
	Local $aModes = StringSplit($sMode, "|")
	If @error Then
		Local $aSingle[2] = [1, StringStripWS($sMode, 3)]
		Return $aSingle
	EndIf
	Return $aModes
EndFunc

Func _IsSpecialFtypeMode($sMode)
	$sMode = StringLower(StringStripWS($sMode, 3))
	Switch $sMode
		Case "", "exe", "com"
			Return True
	EndSwitch
	Return False
EndFunc

Func _AssociationHasFileTypes($sAssocName)
	Local $i, $aModes = _SplitAssociationModes(IniRead($associni, $sAssocName, "mode", ""))
	If $aModes[0] = 0 Then Return False
	For $i = 1 To $aModes[0]
		If Not _IsSpecialFtypeMode($aModes[$i]) Then Return True
	Next
	Return False
EndFunc

Func _AddUniqueFtype(ByRef $aFtypes, $sFtype)
	Local $i
	If _IsSpecialFtypeMode($sFtype) Then Return
	For $i = 1 To $aFtypes[0]
		If StringLower($aFtypes[$i]) = StringLower($sFtype) Then Return
	Next
	$aFtypes[0] += 1
	_ArrayAdd($aFtypes, $sFtype)
EndFunc

Func _PopulateFtypeListForAssociation($sAssocName)
	Local $aFtypes[1] = [0], $aSections, $aModes
	If $sAssocName = "" Or $sAssocName = "(All associations)" Then
		$aSections = _ReadINISections()
		For $i = 1 To $aSections[0]
			$aModes = _SplitAssociationModes(IniRead($associni, $aSections[$i], "mode", ""))
			If $aModes[0] = 0 Then ContinueLoop
			For $j = 1 To $aModes[0]
				_AddUniqueFtype($aFtypes, $aModes[$j])
			Next
		Next
	ElseIf _AssociationHasFileTypes($sAssocName) Then
		$aModes = _SplitAssociationModes(IniRead($associni, $sAssocName, "mode", ""))
		For $i = 1 To $aModes[0]
			_AddUniqueFtype($aFtypes, $aModes[$i])
		Next
	EndIf
	If $aFtypes[0] > 1 Then _ArraySort($aFtypes, 0, 1)
	GUICtrlSetData($ftypelist, "") ; no file type is being edited
	_RefreshTypeLV($aFtypes)
EndFunc

Func _TypeSelected()
	Local $aSel = _GUICtrlListView_GetSelectedIndices($hTypeLV, True)
	If Not IsArray($aSel) Then Return ""
	If $aSel[0] < 1 Then Return ""
	Return _GUICtrlListView_GetItemText($hTypeLV, $aSel[1], 0)
EndFunc

Func _RefreshTypeLV(ByRef $aFtypes)
	; The file types in the list: icon, association(s), Default FAP Association, icon file, options.  A Global Icon /
	; Global Default of an association is shown as such.
	; Speed: every association section and every file type section of the INI files is read ONCE (an INI read is a file
	; access), the results are kept in dictionaries; an icon that several file types use is extracted ONCE.
	Local $oNames = ObjCreate("Scripting.Dictionary"), $oGIconOwner = ObjCreate("Scripting.Dictionary"), $oGIconRaw = ObjCreate("Scripting.Dictionary")
	Local $oGDef = ObjCreate("Scripting.Dictionary"), $oIcons = ObjCreate("Scripting.Dictionary")
	Local $aSec = _ReadINISections(), $aGroups = _GroupNames(), $aKV, $aM, $k, $m, $g, $sExt, $sKey
	Local $sMode, $bOff, $sGrp, $sGI, $bGIon, $bGDef, $bGrouped
	Local $idx, $hIL, $hOld, $iImg, $sDef, $sOwnIcon, $sTxt, $sRaw, $bHide, $bHost, $bNew, $iSel = -1, $sSel = _TypeSelected()

	; 1. associations (one read each)
	For $k = 1 To $aSec[0]
		$aKV = IniReadSection($associni, $aSec[$k])
		If @error Then ContinueLoop
		$sMode = ""
		$bOff = False
		$sGrp = ""
		$sGI = ""
		$bGIon = False
		$bGDef = False
		For $m = 1 To $aKV[0][0]
			Switch StringLower($aKV[$m][0])
				Case "mode"
					$sMode = $aKV[$m][1]
				Case "disabled"
					$bOff = (Number($aKV[$m][1]) = $GUI_CHECKED)
				Case "group"
					$sGrp = $aKV[$m][1]
				Case "globalicon"
					$sGI = $aKV[$m][1]
				Case "globaliconon"
					$bGIon = (Number($aKV[$m][1]) = 1)
				Case "globaldefault"
					$bGDef = (Number($aKV[$m][1]) = 1)
			EndSwitch
		Next
		$bGrouped = False ; an entry in a group has no default (double-click) action
		If $sGrp <> "" Then
			For $g = 1 To $aGroups[0]
				If $aGroups[$g] = $sGrp Then $bGrouped = True
			Next
		EndIf
		$aM = _SplitAssociationModes($sMode)
		For $m = 1 To $aM[0]
			$sKey = StringLower(StringStripWS($aM[$m], 3))
			If $sKey = "" Then ContinueLoop
			If $oNames.Exists($sKey) Then
				$oNames.Item($sKey) = $oNames.Item($sKey) & ", " & $aSec[$k]
			Else
				$oNames.Add($sKey, $aSec[$k])
			EndIf
			If $bOff Then ContinueLoop
			If $bGIon And $sGI <> "" And Not $oGIconOwner.Exists($sKey) Then
				$oGIconOwner.Add($sKey, $aSec[$k])
				$oGIconRaw.Add($sKey, $sGI)
			EndIf
			If $bGDef And Not $bGrouped And Not $oGDef.Exists($sKey) Then $oGDef.Add($sKey, $aSec[$k])
		Next
	Next

	; 2. the rows
	$hIL = _GUIImageList_Create(16, 16, 5, 1)
	$hOld = _GUICtrlListView_SetImageList($hTypeLV, $hIL, 1)
	If $hOld Then _GUIImageList_Destroy($hOld)
	_GUICtrlListView_BeginUpdate($hTypeLV)
	_GUICtrlListView_DeleteAllItems($hTypeLV)
	For $k = 1 To $aFtypes[0]
		$sExt = $aFtypes[$k]
		$sKey = StringLower($sExt)
		; the settings of the file type (one read)
		$sDef = "(no default)"
		$sOwnIcon = ""
		$bHide = False
		$bHost = False
		$bNew = False
		$aKV = IniReadSection($typesini, $sExt)
		If Not @error Then
			For $m = 1 To $aKV[0][0]
				Switch StringLower($aKV[$m][0])
					Case "default"
						$sDef = $aKV[$m][1]
					Case "icon"
						$sOwnIcon = $aKV[$m][1]
					Case "hide"
						$bHide = (Number($aKV[$m][1]) = 1)
					Case "copyhost"
						$bHost = (Number($aKV[$m][1]) = 1)
					Case "shownew"
						$bNew = (Number($aKV[$m][1]) = 1)
				EndSwitch
			Next
		EndIf
		; icon: the Global Icon of an association, else the own icon
		$sRaw = $sOwnIcon
		If $oGIconOwner.Exists($sKey) Then $sRaw = $oGIconRaw.Item($sKey)
		If $oIcons.Exists($sRaw) Then
			$iImg = $oIcons.Item($sRaw)
		Else
			$iImg = _IconToImage($hIL, $sRaw)
			$oIcons.Add($sRaw, $iImg)
		EndIf
		$idx = _GUICtrlListView_AddItem($hTypeLV, $sExt, $iImg)
		If $oNames.Exists($sKey) Then _GUICtrlListView_AddSubItem($hTypeLV, $idx, $oNames.Item($sKey), 1)
		If $oGDef.Exists($sKey) Then $sDef = $oGDef.Item($sKey) & " (" & _LanguageText("Global") & ")"
		_GUICtrlListView_AddSubItem($hTypeLV, $idx, $sDef, 2)
		If $oGIconOwner.Exists($sKey) Then
			$sTxt = _LanguageText("Global") & " (" & $oGIconOwner.Item($sKey) & ")"
		Else
			$sTxt = StringRegExpReplace($sOwnIcon, "^.*[\\/]", "")
		EndIf
		_GUICtrlListView_AddSubItem($hTypeLV, $idx, $sTxt, 3)
		$sTxt = ""
		If $bHide Then $sTxt = _AssocJoin($sTxt, _LanguageText("Hide ext"))
		If $bHost Then $sTxt = _AssocJoin($sTxt, _LanguageText("Host"))
		If $bNew Then $sTxt = _AssocJoin($sTxt, _LanguageText("New menu"))
		_GUICtrlListView_AddSubItem($hTypeLV, $idx, $sTxt, 4)
		If $sExt = $sSel Then $iSel = $idx
	Next
	If $iSel = -1 And $aFtypes[0] > 0 Then $iSel = 0
	If $iSel >= 0 Then _GUICtrlListView_SetItemSelected($hTypeLV, $iSel, True, True)
	_GUICtrlListView_EndUpdate($hTypeLV)
EndFunc

Func _TypeEdit()
	Local $ext = _TypeSelected()
	If $ext = "" Then
		_LanguageMsgBox(0 + 64, "Edit File Type", "Select a file type in the list first.", 0, $tGUI)
		Return
	EndIf
	; clear the editor, then load the file type
	GUICtrlSetData($defassoclist, "")
	GUICtrlSetState($hideext, $GUI_UNCHECKED)
	GUICtrlSetState($copyhost, $GUI_UNCHECKED)
	GUICtrlSetState($hostoverride, BitOR($GUI_UNCHECKED, $GUI_DISABLE))
	GUICtrlSetData($ftypeicon, "")
	GUICtrlSetData($iconindex, "0")
	GUICtrlSetState($showNewMenu, $GUI_UNCHECKED)
	GUICtrlSetData($newMenuName, "")
	GUICtrlSetState($useTemplate, BitOR($GUI_UNCHECKED, $GUI_DISABLE))
	GUICtrlSetData($templateFile, "")
	GUICtrlSetState($templateFile, $GUI_DISABLE)
	GUICtrlSetData($ftypelist, $ext)
	$sTypeEdit = $ext
	_FtypeChange()
	WinSetTitle($teGUI, "", "Edit File Type - ." & $ext)
	GUISetState(@SW_DISABLE, $tGUI)
	GUISetState(@SW_SHOW, $teGUI)
EndFunc

Func _TypeDblClick()
	AdlibUnRegister("_TypeDblClick")
	If _TypeSelected() <> "" Then _TypeEdit()
EndFunc

Func _TypeEditorClose()
	GUISetState(@SW_HIDE, $teGUI)
	GUISetState(@SW_ENABLE, $tGUI)
	WinActivate($tGUI)
	_PopulateFtypeListForAssociation(GUICtrlRead($ftypeAssocFilter)) ; the list shows the saved settings
EndFunc

Func _TypeCancel()
	GUISetState(@SW_HIDE, $teGUI)
	GUISetState(@SW_ENABLE, $tGUI)
	WinActivate($tGUI)
EndFunc

Func _GlobalSave()
	; saves the Global Icon / Global Default FAP Association of the selected association (with Done).  False = not saved.
	Local $sAssoc = GUICtrlRead($ftypeAssocFilter), $sGIcon = "", $fOn = _IsChk($globalChk), $fDef = _IsChk($globalDefChk)
	Local $fOldOn = (Number(IniRead($associni, $sAssoc, "globaliconon", 0)) = 1), $sOldIcon = IniRead($associni, $sAssoc, "globalicon", "")
	Local $fOldDef = (Number(IniRead($associni, $sAssoc, "globaldefault", 0)) = 1), $fChanged = False
	If $sAssoc = "" Or $sAssoc = "(All associations)" Then Return True
	If GUICtrlRead($globalIcon) <> "" Then
		$sGIcon = _GetRelAssocIcon(GUICtrlRead($globalIcon), Number(GUICtrlRead($globalIdx)))
		If @error Then $sGIcon = "" ; icon file does not exist
	EndIf
	If $fOn Then
		If $sGIcon = "" Then
			_LanguageMsgBox(48, "File Types - Global Icon", "Choose an existing icon file for the Global Icon first (or switch it off).", 0, $tGUI)
			Return False
		EndIf
		IniWrite($associni, $sAssoc, "globalicon", $sGIcon)
		IniWrite($associni, $sAssoc, "globaliconon", "1")
	Else
		If $sGIcon <> "" Then IniWrite($associni, $sAssoc, "globalicon", $sGIcon) ; kept for the next time it is switched on
		IniDelete($associni, $sAssoc, "globaliconon")
	EndIf
	If $fDef Then
		IniWrite($associni, $sAssoc, "globaldefault", "1")
	Else
		IniDelete($associni, $sAssoc, "globaldefault")
	EndIf
	If $fOn <> $fOldOn Or $fDef <> $fOldDef Or ($fOn And $sGIcon <> $sOldIcon) Then $fChanged = True
	If $fChanged And $state = 1 Then $iconchange = True ; only pending if associations currently active
	Return True
EndFunc

Func _RefreshNow()
	_SHChangeNotify() ; send system change notification
	If $fVistaOrBetter Then
		Return ; do not refresh on Vista
	ElseIf $rebuild = 1 Then
		_RebuildIcons()
	EndIf
EndFunc

Func _SHChangeNotify()
	DllCall("shell32.dll", "none", "SHChangeNotify", _
						"long", $FAP_SHCNE_ASSOCCHANGED, _
						"uint", BitOR($FAP_SHCNF_IDLIST, $FAP_SHCNF_FLUSHNOWAIT), _
						"ptr", 0, _
						"ptr", 0 _
						)
EndFunc

Func _RebuildIcons()
	Local $icon_pos, $lg_icon_sz, $sm_icon_sz

	$icon_pos = _SaveIconPos()

	$lg_icon_sz = RegRead("HKCU\Control Panel\Desktop\WindowMetrics", "Shell Icon Size")
	If $lg_icon_sz <> "" Then _
		RegWrite("HKCU\Control Panel\Desktop\WindowMetrics", "Shell Icon Size", "REG_SZ", $lg_icon_sz + 1)

	$sm_icon_sz = RegRead("HKCU\Control Panel\Desktop\WindowMetrics", "Shell Icon BPP")
	If $sm_icon_sz <> "" Then _
		RegWrite("HKCU\Control Panel\Desktop\WindowMetrics", "Shell Icon BPP", "REG_SZ", $sm_icon_sz + 1)

	_SystemBroadcast()
	_FileIconInit()

	If $lg_icon_sz <> "" Then _
		RegWrite("HKCU\Control Panel\Desktop\WindowMetrics", "Shell Icon Size", "REG_SZ", $lg_icon_sz)
	If $sm_icon_sz <> "" Then _
		RegWrite("HKCU\Control Panel\Desktop\WindowMetrics", "Shell Icon BPP", "REG_SZ", $sm_icon_sz)

	_SystemBroadcast()
	_FileIconInit()

	_RestoreIconPos($icon_pos)
EndFunc

Func _SystemBroadcast()
	Local $ret

	$ret = DllCall("user32.dll", "int", "SendMessage", _
									"hwnd", $FAP_HWND_BROADCAST, _
									"uint", $FAP_WM_SETTINGCHANGE, _
									"wparam", $FAP_SPI_SETNONCLIENTMETRICS, _
									"str", "WindowMetrics" _
								)
	If Not @Compiled Then ConsoleWrite("Broadcast return: " & $ret[0] & @CRLF)
EndFunc

Func _FileIconInit()
	Local $ret

	; 660 = ordinal for FileIconInit function
	$ret = DllCall("shell32.dll", "int", 660, _
									"int", 1 _
									)
	If Not @Compiled Then ConsoleWrite("Icon return: " & $ret[0] & @CRLF)
EndFunc

Func _SaveIconPos()
	Local $iconArray[1][3] = [[0, 0, 0]], $desktop, $items, $i, $tempName, $tempArray

	$desktop = ControlGetHandle("[TITLE:Program Manager; CLASS:Progman]", "", 1) ; get desktop handle
	If Not IsHWnd($desktop) Then Return SetError(1)
	$items = _GUICtrlListView_GetItemCount($desktop)
	$iconArray[0][0] = $items ; icon count
	For $i = 0 To $items - 1
		$tempName = _GUICtrlListView_GetItemText($desktop, $i)
		$tempArray = _GUICtrlListView_GetItemPosition($desktop, $i)
		ReDim $iconArray[UBound($iconArray) + 1][3] ; increase rows of array
		$iconArray[UBound($iconArray) - 1][0] = $tempName ; icon name
		$iconArray[UBound($iconArray) - 1][1] = $tempArray[0] ; icon X coord
		$iconArray[UBound($iconArray) - 1][2] = $tempArray[1] ; icon Y coord
		; array = [0][1][2] = [name][x][y]
	Next
	Return $iconArray
EndFunc

Func _RestoreIconPos($iconArray)
	Local $desktop, $items, $i, $found, $tempName

	$desktop = ControlGetHandle("[TITLE:Program Manager; CLASS:Progman]", "", 1) ; get desktop handle
	If Not IsHWnd($desktop) Then Return SetError(1)
	$items = _GUICtrlListView_GetItemCount($desktop)
	For $i = 1 To $items
		; search array
		$found = 0 ; reset search
		$tempName = _GUICtrlListView_GetItemText($desktop, $i - 1)
		For $j = 1 To $iconArray[0][0]
			If $tempName = $iconArray[$j][0] Then
				$found = 1
				ExitLoop
			EndIf
		Next
		If Not $found Then ContinueLoop
		_GUICtrlListView_SetItemPosition($desktop, $i - 1, $iconArray[$j][1], $iconArray[$j][2]) ; move icons
	Next
EndFunc

Func _MY_WM_SETTINGCHANGE($hWnd, $Msg, $wParam, $lParam)
	#forceref $hWnd, $Msg
	; Windows 10 / 11 send "ImmersiveColorSet" when the app theme (light / dark) is changed
	If $iThemeMode <> 0 Or $wParam <> 0 Or $lParam = 0 Then Return $GUI_RUNDEFMSG
	Local $aBad = DllCall("kernel32.dll", "bool", "IsBadReadPtr", "ptr", $lParam, "uint", 36)
	If @error Or $aBad[0] Then Return $GUI_RUNDEFMSG
	Local $tStr = DllStructCreate("wchar[18]", $lParam)
	If DllStructGetData($tStr, 1) = "ImmersiveColorSet" Then AdlibRegister("_ThemeFollowSystem", 300) ; (not inside the message handler)
	Return $GUI_RUNDEFMSG
EndFunc

Func _ThemeFollowSystem()
	AdlibUnRegister("_ThemeFollowSystem")
	Local $fOld = $fDark
	_ThemeLoad()
	If $fDark <> $fOld Then _ThemeApply() ; no restart needed
EndFunc

Func _MY_WM_NOTIFY($hWnd, $Msg, $wParam, $lParam)
	#forceref $Msg, $wParam
	Local $tHdr = DllStructCreate("hwnd hWndFrom;uint_ptr IDFrom;int Code", $lParam)
	Local $hFrom = DllStructGetData($tHdr, "hWndFrom"), $iCode = DllStructGetData($tHdr, "Code")
	; double-click in the association list: open the editor outside of the message handler
	If $hWnd = $aGUI And $hFrom = $hAssocLV And $iCode = -3 Then AdlibRegister("_AssocDblClick", 10) ; NM_DBLCLK
	If $hWnd = $tGUI And $hFrom = $hTypeLV And $iCode = -3 Then AdlibRegister("_TypeDblClick", 10) ; NM_DBLCLK: file type list
	; dark theme: paint the list view headers
	If $fDark And $iCode = -12 Then ; NM_CUSTOMDRAW
		If $hFrom = $hAssocHdr Or $hFrom = $hsHdr Or $hFrom = $hGroupHdr Or $hFrom = $hTypeHdr Then Return _ThemeHeaderDraw($hFrom, $lParam)
	EndIf
	Return $GUI_RUNDEFMSG
EndFunc

Func _MY_WM_COMMAND($hWnd, $Msg, $wParam, $lParam)
	#forceref $Msg, $lParam
	Local $message, $ctrlid

	If $hWnd = $tGUI Or $hWnd = $teGUI Or $hWnd = $eGUI Or $hWnd = $geGUI Then
		$message = BitShift($wParam, 16) ; high word of $wParam = notification msg
		$ctrlid = BitAnd($wParam, 0x0000FFFF) ; low word of $wParam = ctrlid
		If $message = $EN_CHANGE Then
			If $hWnd = $geGUI Then
				If $ctrlid = $geIcon Or $ctrlid = $geIconIdx Then _GroupIconPreview()
			ElseIf $hWnd = $tGUI Or $hWnd = $teGUI Then
				If $ctrlid = $ftypeicon Then
					GUICtrlSetData($iconindex, "0")
					_GetIcon()
				ElseIf $ctrlid = $iconindex Then
					_GetIcon()
				ElseIf $ctrlid = $globalIcon Or $ctrlid = $globalIdx Then
					_GetIcon() ; preview of the Global Icon while it is typed
				EndIf
			ElseIf $ctrlid = $iAssocIcon Or $ctrlid = $iAssocIconIndex Then
				_UpdateAssocIconPreview()
			ElseIf $ctrlid = $iMode Then
				_AssocUpdateControls() ; extensions typed / removed: update Command / Drive Command
			EndIf
		EndIf
	EndIf
EndFunc

Func _MY_WM_ENDSESSION($hWnd, $Msg, $wParam, $lParam)
	#forceref $hWnd, $Msg, $lParam
	If $wParam = 1 Then
		$onclose = 1 ; remove associations in exit func
		_Exit()
	EndIf
	Return 0 ; always return 0
EndFunc

Func _GetIcon()
	Local $icon, $index, $aG = _GlobalIconSource()

	If IsArray($aG) Then ; a Global Icon applies to this file type
		$icon = $aG[0]
		$index = $aG[1]
	Else
		$icon = GUICtrlRead($ftypeicon)
		$index = Number(GUICtrlRead($iconindex))
	EndIf
	GUICtrlSetImage($icondisplay, $icon, $index)
EndFunc

;=======================================================================================
; Global Icon: one icon for all file types of the SELECTED association (File Types window).
; Stored in the association section of the association INI:  globalicon=<path[,index]>  globaliconon=1
; While it is on, no separate icon can be chosen for these file types.  It does not change their own icon setting,
; it is used instead of it when the associations are added (_FtypeIconRaw).
;=======================================================================================
Func _FtypeGlobalOwner($sExt, $sExclude = "")
	; name of the (enabled) association, other than $sExclude, that has this extension and its Global Icon switched on
	Local $aSec = _ReadINISections(), $k, $aM, $m
	For $k = 1 To $aSec[0]
		If $aSec[$k] = $sExclude Then ContinueLoop
		If Number(IniRead($associni, $aSec[$k], "disabled", $GUI_UNCHECKED)) = $GUI_CHECKED Then ContinueLoop
		If Number(IniRead($associni, $aSec[$k], "globaliconon", 0)) <> 1 Then ContinueLoop
		If IniRead($associni, $aSec[$k], "globalicon", "") = "" Then ContinueLoop
		$aM = _SplitAssociationModes(IniRead($associni, $aSec[$k], "mode", ""))
		For $m = 1 To $aM[0]
			If StringLower(StringStripWS($aM[$m], 3)) = StringLower($sExt) Then Return $aSec[$k]
		Next
	Next
	Return ""
EndFunc

Func _FtypeIconRaw($sExt)
	; icon of a file type for the registry: the Global Icon of an association that has it switched on, else its own icon
	Local $sOwner = _FtypeGlobalOwner($sExt)
	If $sOwner <> "" Then Return IniRead($associni, $sOwner, "globalicon", "")
	Return IniRead($typesini, $sExt, "icon", "")
EndFunc

Func _GlobalIconSource()
	; [path, index] of the Global Icon that applies to the file type shown in the window, 0 = none
	Local $sAssoc = GUICtrlRead($ftypeAssocFilter), $bSel = ($sAssoc <> "" And $sAssoc <> "(All associations)"), $aR[2], $sOwner, $aIcon, $sExclude = ""
	If $bSel And _IsChk($globalChk) Then ; switched on in the window (not saved yet)
		$aR[0] = GUICtrlRead($globalIcon)
		$aR[1] = Number(GUICtrlRead($globalIdx))
		Return $aR
	EndIf
	If $bSel Then $sExclude = $sAssoc ; this association's Global Icon is switched off in the window
	If GUICtrlRead($ftypelist) = "" Then Return 0 ; no file type is being edited (the list window): nothing to look up
	$sOwner = _FtypeGlobalOwner(GUICtrlRead($ftypelist), $sExclude)
	If $sOwner <> "" Then ; another association has a Global Icon for this extension
		$aIcon = _ParseAssocIcon(IniRead($associni, $sOwner, "globalicon", ""))
		$aR[0] = $aIcon[0]
		$aR[1] = $aIcon[1]
		Return $aR
	EndIf
	Return 0
EndFunc

Func _FtypeFillDefault($ftype)
	; "Default FAP Association" list of a file type: (no default) and the associations that have this extension
	Local $defassoc = IniRead($typesini, $ftype, "default", "(no default)")
	Local $aDefAssoc = _DefAssocToArray($ftype)
	GUICtrlSetData($defassoclist, "|(no default)|" & _ArrayToString($aDefAssoc, "|", 1), $defassoc)
EndFunc

;=======================================================================================
; Global Default FAP Association: the SELECTED association is the Default FAP Association (double-click action) of ALL
; its file types.  Stored in the association INI:  globaldefault=1.  While it is on, the Default FAP Association of the
; single file types is locked; it does not change their own setting, it is used instead of it when the associations
; are added (_FtypeDefaultAssoc).  An association in a group has no default action, so it cannot be used.
;=======================================================================================
Func _AssocInGroup($sAssoc)
	Local $g = IniRead($associni, $sAssoc, "group", "")
	If $g = "" Then Return False
	Return _GroupExists($g)
EndFunc

Func _FtypeGlobalDefaultOwner($sExt, $sExclude = "")
	; name of the (enabled, not grouped) association, other than $sExclude, that has this extension and its Global Default on
	Local $aSec = _ReadINISections(), $k, $aM, $m
	For $k = 1 To $aSec[0]
		If $aSec[$k] = $sExclude Then ContinueLoop
		If Number(IniRead($associni, $aSec[$k], "disabled", $GUI_UNCHECKED)) = $GUI_CHECKED Then ContinueLoop
		If Number(IniRead($associni, $aSec[$k], "globaldefault", 0)) <> 1 Then ContinueLoop
		If _AssocInGroup($aSec[$k]) Then ContinueLoop
		$aM = _SplitAssociationModes(IniRead($associni, $aSec[$k], "mode", ""))
		For $m = 1 To $aM[0]
			If StringLower(StringStripWS($aM[$m], 3)) = StringLower($sExt) Then Return $aSec[$k]
		Next
	Next
	Return ""
EndFunc

Func _FtypeDefaultAssoc($sExt)
	; Default FAP Association of a file type for the registry: the Global Default of an association, else its own setting
	Local $sOwner = _FtypeGlobalDefaultOwner($sExt)
	If $sOwner <> "" Then Return $sOwner
	Return IniRead($typesini, $sExt, "default", "(no default)")
EndFunc

Func _GlobalDefaultUpdate()
	Local $sAssoc = GUICtrlRead($ftypeAssocFilter), $bSel = ($sAssoc <> "" And $sAssoc <> "(All associations)")
	Local $sExt = GUICtrlRead($ftypelist), $sForced = "", $sExclude = "", $bOk = ($bSel And Not _AssocInGroup($sAssoc))
	If $bOk Then
		GUICtrlSetState($globalDefChk, $GUI_ENABLE) ; only for a selected association
	Else
		_AssocSetChk($globalDefChk, False)
		GUICtrlSetState($globalDefChk, $GUI_DISABLE)
	EndIf
	If $bOk And _IsChk($globalDefChk) Then
		$sForced = $sAssoc
	Else
		If $bSel Then $sExclude = $sAssoc ; its Global Default is switched off in the window
		If $sExt <> "" Then $sForced = _FtypeGlobalDefaultOwner($sExt, $sExclude) ; another association has it on
	EndIf
	If $sForced <> "" Then ; a Global Default applies: no separate Default FAP Association for the file type
		GUICtrlSetData($defassoclist, "")
		GUICtrlSetData($defassoclist, $sForced, $sForced)
		GUICtrlSetState($defassoclist, $GUI_DISABLE)
	Else
		If $sExt <> "" Then _FtypeFillDefault($sExt)
		GUICtrlSetState($defassoclist, $GUI_ENABLE)
	EndIf
EndFunc

Func _GlobalIconLoad($sAssoc)
	; shows the saved Global Icon of the selected association
	Local $aIcon
	If $sAssoc = "" Or $sAssoc = "(All associations)" Then
		GUICtrlSetState($globalChk, $GUI_UNCHECKED)
		GUICtrlSetState($globalDefChk, $GUI_UNCHECKED)
		GUICtrlSetData($globalIcon, "")
		GUICtrlSetData($globalIdx, "0")
		Return
	EndIf
	$aIcon = _ParseAssocIcon(IniRead($associni, $sAssoc, "globalicon", ""))
	GUICtrlSetData($globalIcon, $aIcon[0])
	GUICtrlSetData($globalIdx, $aIcon[1])
	_AssocSetChk($globalChk, Number(IniRead($associni, $sAssoc, "globaliconon", 0)) = 1)
	_AssocSetChk($globalDefChk, Number(IniRead($associni, $sAssoc, "globaldefault", 0)) = 1)
EndFunc

Func _GlobalIconUpdate()
	; enables / disables the Global Icon controls and locks the separate icon of the file type while a Global Icon applies
	Local $sAssoc = GUICtrlRead($ftypeAssocFilter), $bSel = ($sAssoc <> "" And $sAssoc <> "(All associations)")
	Local $bOn = ($bSel And _IsChk($globalChk)), $iSt
	$iSt = $GUI_DISABLE
	If $bSel Then $iSt = $GUI_ENABLE
	GUICtrlSetState($globalChk, $iSt) ; only for a selected association
	$iSt = $GUI_DISABLE
	If $bOn Then $iSt = $GUI_ENABLE
	GUICtrlSetState($globalIcon, $iSt)
	GUICtrlSetState($globalIdx, $iSt)
	GUICtrlSetState($globalBrowse, $iSt)
	$iSt = $GUI_ENABLE
	If IsArray(_GlobalIconSource()) Then $iSt = $GUI_DISABLE ; a Global Icon applies: no separate icon
	GUICtrlSetState($ftypeicon, $iSt)
	GUICtrlSetState($iconindex, $iSt)
	GUICtrlSetState($indexupdown, $iSt)
	GUICtrlSetState($iconbrowse, $iSt)
	_GetIcon()
EndFunc

Func _GlobalBrowseIcon()
	Local $file = GUICtrlRead($globalIcon), $index = _AITIndexToWindowsIndex(Number(GUICtrlRead($globalIdx))), $new, $fNew = False
	If $file = "" Or Not FileExists($file) Then
		$file = FileOpenDialog("Choose the Global Icon", @ScriptDir, "Icon and resource files (*.ico;*.exe;*.dll)|All files (*.*)", 1, "", $tGUI)
		If @error Then Return
		$index = 0
		$fNew = True
	EndIf
	$new = DllCall("shell32.dll", "int", 62, "hwnd", $tGUI, "wstr", $file, "int", $FAP_MAX_PATH, "int*", $index) ; IconPickDlg
	If @error Or $new[0] = 0 Then ; picker closed: keep a file that was just chosen
		If $fNew Then
			GUICtrlSetData($globalIcon, $file)
			GUICtrlSetData($globalIdx, "0")
			_GlobalIconUpdate()
		EndIf
		Return
	EndIf
	GUICtrlSetData($globalIcon, $new[2])
	GUICtrlSetData($globalIdx, _WindowsIndexToAITIndex($new[4]))
	_GlobalIconUpdate()
EndFunc

Func _BrowseIcon()
	Local $file, $index, $newicon

	If GUICtrlRead($ftypeicon) = "" Then Return

	$file = GUICtrlRead($ftypeicon)
	$index = _AITIndexToWindowsIndex(Number(GUICtrlRead($iconindex)))

	$newicon = DllCall("shell32.dll", "int", 62, _ ; 62 = ordinal for IconPickDlg()
										"hwnd", $teGUI, _
										"wstr", $file, _
										"int", $FAP_MAX_PATH, _
										"int*", $index _
										)
	If $newicon[0] = 0 Then
		Return ; user cancelled dialog
	Else
		GUICtrlSetData($ftypeicon, $newicon[2])
		GUICtrlSetData($iconindex, _WindowsIndexToAITIndex($newicon[4]))
		_GetIcon()
	EndIf
EndFunc

Func _GetNewItemsTemplatePath($sExtension)
	Local $sExt = StringRegExpReplace(StringStripWS($sExtension, 3), "^\.", "")
	If $sExt = "" Then Return ""
	Return @ScriptDir & "\Data\newitems\" & StringUpper($sExt) & "." & $sExt
EndFunc

Func _UpdateTemplateControls()
	Local $fShowNew = (BitAND(GUICtrlRead($showNewMenu), $GUI_CHECKED) = $GUI_CHECKED)
	Local $fUseTemplate = (BitAND(GUICtrlRead($useTemplate), $GUI_CHECKED) = $GUI_CHECKED)
	Local $sExt = GUICtrlRead($ftypelist)
	Local $sTemplate = _GetNewItemsTemplatePath($sExt)
	GUICtrlSetState($useTemplate, $fShowNew ? $GUI_ENABLE : BitOR($GUI_UNCHECKED, $GUI_DISABLE))
	If Not $fShowNew Then
		GUICtrlSetState($templateFile, $GUI_DISABLE)
	Else
		GUICtrlSetState($templateFile, ($fUseTemplate ? $GUI_ENABLE : $GUI_DISABLE))
	EndIf
	GUICtrlSetData($templateFile, $sTemplate = "" ? "" : "Data\newitems\" & StringUpper($sExt) & "." & $sExt)
EndFunc

Func _ShowNewToggle()
	If BitAND(GUICtrlRead($showNewMenu), $GUI_CHECKED) <> $GUI_CHECKED Then
		GUICtrlSetState($useTemplate, BitOR($GUI_UNCHECKED, $GUI_DISABLE))
	EndIf
	_UpdateTemplateControls()
EndFunc

Func _TemplateToggle()
	_UpdateTemplateControls()
EndFunc

Func _SaveTypes() ; the Save button of the editor window
	Local $index, $hide, $host, $hostover

	Local $ext = GUICtrlRead($ftypelist)
	If $ext = "" Then Return
	; pending
	If $state = 1 Then $iconchange = True ; only pending if associations currently active
	; index
	$index = Number(GUICtrlRead($iconindex))
	If $index = 0 Then
		$index = ""
	Else
		$index = "," & _AITIndexToWindowsIndex($index)
	EndIf
	; hidden
	If BitAND(GUICtrlRead($hideext), $GUI_CHECKED) Then
		$hide = $GUI_CHECKED
	Else
		$hide = $GUI_UNCHECKED
	EndIf
	; copy host
	If BitAND(GUICtrlRead($copyhost), $GUI_CHECKED) Then
		$host = $GUI_CHECKED
	Else
		$host = $GUI_UNCHECKED
	EndIf
	; host override
	If $host = $GUI_CHECKED And BitAND(GUICtrlRead($hostoverride), $GUI_CHECKED) Then
		$hostover = $GUI_CHECKED
	Else
		$hostover = $GUI_UNCHECKED
	EndIf
	IniWrite($typesini, $ext, "icon", _PathGetRelative2(@ScriptDir, GUICtrlRead($ftypeicon)) & $index)
	IniWrite($typesini, $ext, "hide", $hide) ; 1 = checked, 4 = unchecked
	IniWrite($typesini, $ext, "copyhost", $host)
	IniWrite($typesini, $ext, "hostoverride", $hostover)
	If Not BitAND(GUICtrlGetState($defassoclist), $GUI_DISABLE) Then IniWrite($typesini, $ext, "default", GUICtrlRead($defassoclist)) ; (locked while a Global Default applies)
	IniWrite($typesini, $ext, "shownew", BitAND(GUICtrlRead($showNewMenu), $GUI_CHECKED) ? $GUI_CHECKED : $GUI_UNCHECKED)
	IniWrite($typesini, $ext, "newname", StringStripWS(GUICtrlRead($newMenuName), 3))
	Local $fShowNew = (BitAND(GUICtrlRead($showNewMenu), $GUI_CHECKED) = $GUI_CHECKED)
	Local $fUseTemplate = ($fShowNew And BitAND(GUICtrlRead($useTemplate), $GUI_CHECKED) = $GUI_CHECKED)
	IniWrite($typesini, $ext, "usetemplate", $fUseTemplate ? $GUI_CHECKED : $GUI_UNCHECKED)
	; Legacy custom template paths are intentionally cleared: FAP now uses a fixed filename in Data\newitems.
	IniWrite($typesini, $ext, "template", "")
	If $fUseTemplate Then
		Local $sExpected = _GetNewItemsTemplatePath($ext)
		If Not FileExists($sExpected) Then
			_LanguageMsgBox(48, "File Types - Template Missing", "Please add the file with this name:" & @CRLF & @CRLF & _
				StringUpper($ext) & "." & $ext & @CRLF & @CRLF & "Folder: Data\newitems", 0, $teGUI)
			Return
		EndIf
	EndIf
	_TypeEditorClose() ; back to the list (it shows the saved settings)
EndFunc

Func _FtypeChange()
	Local $ftype, $icon, $index, $path, $aIcon[1]

	$ftype = GUICtrlRead($ftypelist)
	Local $fShowNew = (Number(IniRead($typesini, $ftype, "shownew", $GUI_UNCHECKED)) = $GUI_CHECKED)
	GUICtrlSetState($showNewMenu, $fShowNew ? $GUI_CHECKED : $GUI_UNCHECKED)
	GUICtrlSetData($newMenuName, IniRead($typesini, $ftype, "newname", "FAP_" & $ftype & " File"))
	Local $fUseTemplate = ($fShowNew And Number(IniRead($typesini, $ftype, "usetemplate", $GUI_UNCHECKED)) = $GUI_CHECKED)
	GUICtrlSetState($useTemplate, $fUseTemplate ? $GUI_CHECKED : $GUI_UNCHECKED)
	_UpdateTemplateControls()
	; default association
	_FtypeFillDefault($ftype)
	; icon
	$icon = IniRead($typesini, $ftype, "icon", "")
	If $icon = "" Then ; no icon set, use associated program
		$icon = _FtypeToEXE($ftype)
		IniWrite($typesini, $ftype, "icon", $icon) ; set INI value
		$path = $icon
		$index = 0
	Else ; separate icon and index
		$aIcon = StringSplit($icon, ",")
		$path = $aIcon[1]
		If $aIcon[0] > 1 Then
			$index = _WindowsIndexToAITIndex(Number($aIcon[2]))
		Else
			$index = 0
		EndIf
	EndIf
	Local $iCopyhost = Number(IniRead($typesini, $ftype, "copyhost", $GUI_UNCHECKED))
	GUICtrlSetState($hideext, Number(IniRead($typesini, $ftype, "hide", $GUI_UNCHECKED)))
	GUICtrlSetState($copyhost, $iCopyhost)
	If $iCopyhost = $GUI_CHECKED Then
		GUICtrlSetState($hostoverride, BitOR($GUI_ENABLE, Number(IniRead($typesini, $ftype, "hostoverride", $GUI_UNCHECKED))))
	Else
		GUICtrlSetState($hostoverride, BitOR($GUI_UNCHECKED, $GUI_DISABLE))
	EndIf
	GUICtrlSetData($ftypeicon, _GetFullIcon($path))
	GUICtrlSetData($iconindex, $index)
	_GlobalIconUpdate() ; (includes _GetIcon)
	_GlobalDefaultUpdate()
EndFunc

Func _DefAssocToArray($ftype)
	; associations that have this extension (the "Default FAP Association" list of the File Types window)
	Local $aAssoc[1] = [0], $sections = _ReadINISections(), $k, $m, $aM, $sG
	For $k = 1 To $sections[0]
		; if association is disabled, skip it
		If Number(IniRead($associni, $sections[$k], "disabled", $GUI_UNCHECKED)) = $GUI_CHECKED Then ContinueLoop
		$sG = IniRead($associni, $sections[$k], "group", "")
		If $sG <> "" Then
			If _GroupExists($sG) Then ContinueLoop ; entries in a group are in a submenu: no default (double-click) action
		EndIf
		; the extensions of the association (a single extension is a list of one too)
		$aM = _SplitAssociationModes(IniRead($associni, $sections[$k], "mode", ""))
		For $m = 1 To $aM[0]
			If StringLower(StringStripWS($aM[$m], 3)) = StringLower(StringStripWS($ftype, 3)) Then
				$aAssoc[0] += 1
				ReDim $aAssoc[$aAssoc[0] + 1]
				$aAssoc[$aAssoc[0]] = $sections[$k]
				ExitLoop
			EndIf
		Next
	Next
	Return $aAssoc
EndFunc

Func _AITIndexToWindowsIndex($index)
	If $index > 0 Then
		$index = ($index * -1)
	ElseIf $index < 0 Then
		$index = ($index * -1) - 1
	EndIf
	Return $index
EndFunc

Func _WindowsIndexToAITIndex($index)
	If $index > 0 Then
		$index = ($index + 1) * -1
	ElseIf $index < 0 Then
		$index = ($index * -1)
	EndIf
	Return $index
EndFunc

Func _FtypeToEXE($ftype)
	Local $sections, $i, $modearray, $j

	$sections = _ReadINISections()

	For $i = 1 To $sections[0]
		$modearray = _SplitAssociationModes(IniRead($associni, $sections[$i], "mode", ""))
		For $j = 1 To $modearray[0]
			If $modearray[$j] = $ftype Then
				Return _GetExePath(IniRead($associni, $sections[$i], "command", ""))
			EndIf
		Next
	Next
EndFunc

Func _FtypeToArray($sections)
	Local $modearray[1] = [0], $i, $j, $modes
	For $i = 1 To $sections[0]
		$modes = _SplitAssociationModes(IniRead($associni, $sections[$i], "mode", ""))
		If $modes[0] = 0 Then ContinueLoop
		For $j = 1 To $modes[0]
			_AddUniqueFtype($modearray, $modes[$j])
		Next
	Next
	Return $modearray ; contains only unique, configurable file extensions
EndFunc

Func _CopyHostToggle()
	If BitAND(GUICtrlRead($copyhost), $GUI_CHECKED) Then
		GUICtrlSetState($hostoverride, $GUI_ENABLE)
	Else
		GUICtrlSetState($hostoverride, BitOR($GUI_UNCHECKED, $GUI_DISABLE))
	EndIf
EndFunc

Func _tGUICancel()
	; close button (X): leave without applying anything and without asking (the Done button applies icon changes)
	GUISetState(@SW_HIDE, $teGUI)
	GUISetState(@SW_HIDE, $tGUI)
	GUISetState(@SW_ENABLE, $nGUI)
	WinActivate($nGUI) ; bring to front
EndFunc

Func _tGUIClose()
	If Not _GlobalSave() Then Return ; Global Icon / Global Default of the selected association
	If $iconchange And $state = 1 Then ; if icons changed and active
		If 6 = _LanguageMsgBox(4 + 32, "File Types", "Changes have been made while associations are active" & @CRLF & "and will be applied now.  Continue?", 0, $tGUI) Then
			$iconchange = False
			_RemoveFtypeSettings()
			_WriteFtypeSettings()
			_RefreshNow()
		Else
			Return
		EndIf
	EndIf
	GUISetState(@SW_HIDE, $tGUI)
	GUISetState(@SW_ENABLE, $nGUI)
	WinActivate($nGUI) ; bring to front
EndFunc
#EndRegion Types GUI Functions
#Region SendTo GUI Functions
Func _SendToGUI()
	$sChanges = False
	; empty listview
	_GUICtrlListView_DeleteAllItems($hsLV)
	; get listview items from ini
	Local $aItems = IniReadSection($sendtoini, "sendto")
	If IsArray($aItems) Then
		For $i = 1 To $aItems[0][0]
			_GUICtrlListView_AddSubItem($hsLV, _GUICtrlListView_AddItem($hsLV, $aItems[$i][0]), _GetFullCommand($aItems[$i][1]), 1)
		Next
	EndIf
	GUISetState(@SW_DISABLE, $nGUI)
	GUISetState(@SW_SHOW, $sGUI)
EndFunc

Func _MY_WINDOW_PROC($hWnd, $Msg, $wParam, $lParam)
	#forceref $lParam
	Switch $hWnd
		Case $hsLV
			Switch $Msg
				Case $FAP_WM_DROPFILES
					WinActivate($sGUI)
					Dim $aDropFiles[1] = [0]
					; string buffer for file path
					Local $tDrop = DllStructCreate("char[260]")
					; get file count
					Local $aRet = DllCall("shell32.dll", "int", "DragQueryFile", _
												"ptr", $wParam, _
												"uint", -1, _
												"ptr", DllStructGetPtr($tDrop), _
												"int", DllStructGetSize($tDrop) _
												)
					Local $iCount = $aRet[0]

					; get file paths
					For $i = 0 To $iCount - 1
						$aRet = DllCall("shell32.dll", "int", "DragQueryFile", _
												"ptr", $wParam, _
												"uint", $i, _
												"ptr", DllStructGetPtr($tDrop), _
												"int", DllStructGetSize($tDrop) _
												)
						; add dropped file path to array
						$aDropFiles[0] += 1
						_ArrayAdd($aDropFiles, DllStructGetData($tDrop, 1))
					Next
					; set the event for the drop action
					GUICtrlSendToDummy($sDummy)
					; finalize
					DllCall("shell32.dll", "int", "DragFinish", "hwnd", $wParam)

					Return 0
			EndSwitch
	EndSwitch

	Return _WinAPI_CallWindowProc($oldWndProc, $hWnd, $Msg, $wParam, $lParam)
EndFunc

Func _sDropAction()
	If $aDropFiles[0] < 1 Then Return
	GUISetState(@SW_DISABLE, $sGUI)
	; change to MSG mode and create our GUI
	Opt("GUIOnEventMode", 0)

	Local $gui = GUICreate("Shortcut Name", 418, 174, -1, -1, $WS_CAPTION, $WS_EX_TOOLWINDOW, $sGUI)
	_AppGUIFont($gui)
	GUICtrlCreateLabel("Enter a name for this shortcut and any optional parameters:", 8, 8, 402, 17)
	Local $scLabel = GUICtrlCreateLabel("", 20, 36, 402, 17)
	GUICtrlCreateLabel("Shortcut Name:", 8, 84, 78, 17)
	GUICtrlCreateLabel("Parameters (optional):", 8, 116, 106, 17)
	Local $scName = GUICtrlCreateInput("New Shortcut", 96, 78, 313, 21)
	Local $scParams = GUICtrlCreateInput("", 120, 110, 289, 21)
	Local $scOK = GUICtrlCreateButton("OK", 152, 140, 49, 25)
	Local $scCancel = GUICtrlCreateButton("Cancel", 216, 140, 49, 25)
	_LanguageApplyGUI($gui)
	_ThemeApply($gui)

	GUISetState()

	Local $msg, $path, $err, $name, $file, $param

	For $i = 1 To $aDropFiles[0]
		$file = $aDropFiles[$i]
		$path = DllCall("shlwapi.dll", "int", "PathCompactPathW", "hwnd", 0, "wstr", $file, "uint", 525)
		$path = $path[2]
		GUICtrlSetData($scLabel, $path)
		GUICtrlSetData($scName, "New Shortcut")
		GUICtrlSetData($scParams, "")

		While 1
			$msg = GUIGetMsg()
			Switch $msg
				Case $scOK
					$name = GUICtrlRead($scName)
					If $name <> "" Then
						; check if the name exists
						$err = 0 ; reset err condition
						For $j = 0 To _GUICtrlListView_GetItemCount($hsLV) - 1
							If $name = _GUICtrlListView_GetItemText($hsLV, $j) Then
								_LanguageMsgBox(48, "Error", "This shortcut name already exists." & @CRLF & "Please choose another name.", 0, $sGUI)
								$err = 1
								ExitLoop ; exit for loop
							EndIf
						Next
						If Not $err Then
							; create the listview item and move to next item in array
							If StringInStr($file, ' ') Then $file = '"' & $file & '"'
							$param = GUICtrlRead($scParams)
							If $param <> "" Then
								$file &= " " & $param
							EndIf
							_GUICtrlListView_AddSubItem($hsLV, _GUICtrlListView_AddItem($hsLV, $name), $file, 1)
							$sChanges = True
							ExitLoop ; exit while loop, next item
						EndIf
					EndIf
				Case $scCancel
					ExitLoop 2 ; exit main for loop
			EndSwitch
		WEnd
	Next

	GUIDelete($gui)
	; return to OnEvent mode
	Opt("GUIOnEventMode", 1)
	_GUICtrlListView_SetColumnWidth($hsLV, 1, $LVSCW_AUTOSIZE_USEHEADER)
	GUISetState(@SW_ENABLE, $sGUI)
	WinActivate($sGUI)
EndFunc

Func _AddSendTo()
	Local $sFile = FileOpenDialog("Add File", @WorkingDir, "All Files (*.*)", 3, "", $sGUI)
	If @error Then Return
	Dim $aDropFiles[2] = [1, $sFile]
	_sDropAction()
EndFunc

Func _ClearSendTo()
	_GUICtrlListView_DeleteAllItems($hsLV)
	$sChanges = True
EndFunc

Func _RemoveSendTo()
	_GUICtrlListView_DeleteItemsSelected($hsLV)
	$sChanges = True
EndFunc

Func _SaveSendTo()
	If Not $sChanges Then Return True
	; check for state
	If $state = 1 Then
		; running
		If 6 = _LanguageMsgBox(4 + 32, "SendTo", "Saving while associations are active will immediately apply" & @CRLF & "the new settings.  Continue?", 0, $sGUI) Then
			; remove current shortcuts
			_DoSendToShortcuts(False)
		Else
			Return False ; don't close the dialog from close func
		EndIf
	EndIf
	; remove old INI section
	IniDelete($sendtoini, "sendto")
	; write new section
	For $i = 0 To _GUICtrlListView_GetItemCount($hsLV) - 1
		IniWrite($sendtoini, "sendto", _GUICtrlListView_GetItemText($hsLV, $i), _GetRelCommand(_GUICtrlListView_GetItemText($hsLV, $i, 1)))
	Next
	$sChanges = False
	If $state = 1 Then _DoSendToShortcuts() ; apply new shortcuts
	_LanguageMsgBox(64, "SendTo", "Saved.", 0, $sGUI)
	Return True ; close the dialog from close func
EndFunc

Func _sCancelGUI()
	; close button (X): leave without saving and without asking (the list is read from the INI again next time)
	$sChanges = False
	GUISetState(@SW_HIDE, $sGUI)
	GUISetState(@SW_ENABLE, $nGUI)
	WinActivate($nGUI)
EndFunc

Func _sCloseGUI()
	If $sChanges Then
		If 6 = _LanguageMsgBox(4 + 32, "SendTo", "Save changes before closing?", 0, $sGUI) Then
			If Not _SaveSendTo() Then Return ; don't close if we canceled applying settings
		EndIf
	EndIf
	$sChanges = False
	GUISetState(@SW_HIDE, $sGUI)
	GUISetState(@SW_ENABLE, $nGUI)
	WinActivate($nGUI)
EndFunc
#EndRegion SendTo GUI Functions
#Region Main Functions
;=======================================================================================
; Main Functions
;=======================================================================================

Func _ConfigureShellNew($sExtension, $fEnable, $sTemplate = "")
	Local $sExtKey = "HKCU\Software\Classes\." & $sExtension
	Local $sShellNew = $sExtKey & "\ShellNew"
	Local $sBackup = $sExtKey & "\ShellNew_FAP_BACKUP"
	Local $sMarker = RegRead($sExtKey, "_FAP_ShellNewBackup")

	If $fEnable Then
		; Back up the host ShellNew key only once, so disabling FAP can restore it.
		If $sMarker = "" Then
			If _RegKeyExists($sShellNew) Then
				_RegCopyKey($sShellNew, $sBackup)
				RegWrite($sExtKey, "_FAP_ShellNewBackup", "REG_SZ", "1")
			Else
				RegWrite($sExtKey, "_FAP_ShellNewBackup", "REG_SZ", "0")
			EndIf
		EndIf
		If $sTemplate <> "" And FileExists($sTemplate) Then
			RegDelete($sShellNew, "NullFile")
			RegWrite($sShellNew, "FileName", "REG_SZ", $sTemplate)
		Else
			RegDelete($sShellNew, "FileName")
			RegWrite($sShellNew, "NullFile", "REG_SZ", "")
		EndIf
	Else
		_RestoreShellNew($sExtension)
	EndIf
EndFunc

Func _RestoreShellNew($sExtension)
	Local $sExtKey = "HKCU\Software\Classes\." & $sExtension
	Local $sShellNew = $sExtKey & "\ShellNew"
	Local $sBackup = $sExtKey & "\ShellNew_FAP_BACKUP"
	Local $sMarker = RegRead($sExtKey, "_FAP_ShellNewBackup")

	If $sMarker = "" Then Return
	RegDelete($sShellNew)
	If $sMarker = "1" And _RegKeyExists($sBackup) Then _RegCopyKey($sBackup, $sShellNew)
	RegDelete($sBackup)
	RegDelete($sExtKey, "_FAP_ShellNewBackup")
EndFunc

Func _RegRenameKey($sKey, $sNewName)
	; Renames the last part of an HKCU key, e.g. _RegRenameKey("HKCU\...\FileExts\.zip", ".zip_FAP").
	; Unlike copy + delete this keeps every subkey, value and last-write time as it is.  Returns True on success.
	Local $iPos = StringInStr($sKey, "\", 0, -1)
	If $iPos = 0 Or StringLeft($sKey, 5) <> "HKCU\" Then Return SetError(1, 0, False)
	Local $sParent = StringMid($sKey, 6, $iPos - 6)
	Local $sOld = StringTrimLeft($sKey, $iPos)
	Local $aOpen = DllCall("advapi32.dll", "long", "RegOpenKeyExW", "handle", 0x80000001, "wstr", $sParent, "dword", 0, "dword", 0xF003F, "handle*", 0) ; HKCU, KEY_ALL_ACCESS
	If @error Or $aOpen[0] <> 0 Then Return SetError(2, 0, False)
	Local $hParent = $aOpen[5], $iErr = 1
	Local $aRen = DllCall("advapi32.dll", "long", "RegRenameKey", "handle", $hParent, "wstr", $sOld, "wstr", $sNewName)
	If Not @error Then $iErr = $aRen[0]
	DllCall("advapi32.dll", "long", "RegCloseKey", "handle", $hParent)
	If $iErr <> 0 Then Return SetError(3, $iErr, False)
	Return True
EndFunc

Func _IsOwnFtype($sFtype)
	; a file type (class) made by this program: FAP_<ext> (older versions: PortableFileAssoc_<ext>)
	Return (StringLeft($sFtype, 4) = "FAP_" Or StringLeft($sFtype, 17) = "PortableFileAssoc")
EndFunc

Func _WriteFtypeSettings()
	Local $aExts = IniReadSectionNames($typesini)
	If IsArray($aExts) Then
		For $i = 1 To $aExts[0]
			If $aExts[$i] = "exe" Or $aExts[$i] = "com" Or $aExts[$i] = "" Then ContinueLoop
			Local $icon = _GetFullIcon(_FtypeIconRaw($aExts[$i])) ; get icon (Global Icon of an association, else the own icon)
			Local $fHide = (Number(IniRead($typesini, $aExts[$i], "hide", $GUI_UNCHECKED)) = $GUI_CHECKED)
			Local $fCopyhost = (Number(IniRead($typesini, $aExts[$i], "copyhost", $GUI_UNCHECKED)) = $GUI_CHECKED)
			Local $fHostoverride = (Number(IniRead($typesini, $aExts[$i], "hostoverride", $GUI_UNCHECKED)) = $GUI_CHECKED)
			Local $ftype = "FAP_" & $aExts[$i]
			Local $origftype = RegRead("HKCR\." & $aExts[$i], "")
			Local $origdefaultassoc = RegRead("HKCR\" & $origftype & "\shell", "")
			Local $defFAPassoc = _FtypeDefaultAssoc($aExts[$i]) ; Global Default of an association, else the own setting
			; Windows' own default app for the extension is stored in FileExts\.ext\UserChoice.  It is protected by a hash that
			; includes the key's last write time, so a key that is deleted and written back later is rejected by Windows and the
			; default app is reset (ie WinRAR is no longer the default for zip after Remove).  UserChoice is therefore left
			; untouched unless a FAP default association must take over the double-click action of this extension.
			Local $bHostDef = ($fCopyhost And ($origdefaultassoc <> "" Or ($origftype <> "" And _RegKeyExists("HKCR\" & $origftype & "\shell\open"))))
			Local $bFAPdefault = ($defFAPassoc <> "(no default)" And Not ($fHostoverride And $bHostDef))
			Local $sUserChoiceKey = "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\." & $aExts[$i]
			Local $bKeepUC = (_RegKeyExists($sUserChoiceKey & "\UserChoice") Or _RegKeyExists($sUserChoiceKey & "\UserChoiceLatest"))
			; Extensions that already have an entry in Explorer's "New" menu (docx, xlsx, pptx, zip, rar, txt, ...) lose or break that
			; entry when their file type is replaced by FAP_<ext>: Office entries disappear, others get a wrong icon
			; or name.  Such an extension is therefore left alone (the context-menu entries are still added, see _FileAssociations)
			; unless a setting of the File Types dialog needs the file type: FAP default association, Hide extension,
			; Copy Host Associations or Show in New menu.
			Local $bWantNew = (Number(IniRead($typesini, $aExts[$i], "shownew", $GUI_UNCHECKED)) = $GUI_CHECKED)
			Local $bHostNew = (_RegKeyExists("HKCR\." & $aExts[$i] & "\ShellNew") Or _
					($origftype <> "" And _RegKeyExists("HKCR\." & $aExts[$i] & "\" & $origftype & "\ShellNew")))
			If $bHostNew And Not ($bFAPdefault Or $fHide Or $fCopyhost Or $bWantNew) Then ContinueLoop
			; write extension data
			If _RegKeyExists("HKCU\Software\Classes\." & $aExts[$i]) Then
				; extension exists
				If _RegValueExists("HKCU\Software\Classes\." & $aExts[$i], "") Then
					; default value exists (original file type), back up first
					_RegMoveValue("HKCU\Software\Classes\." & $aExts[$i], "", "HKCU\Software\Classes\." & $aExts[$i], "_old_default_")
				Else
					; no default value, set flag
					RegWrite("HKCU\Software\Classes\." & $aExts[$i], "_old_default_", "REG_SZ", "_none_")
				EndIf
			Else
				; extension does not exist, set _delete_ flag
				RegWrite("HKCU\Software\Classes\." & $aExts[$i], "_delete_", "REG_SZ", "")
			EndIf
			; set extension ftype
			RegWrite("HKCU\Software\Classes\." & $aExts[$i], "", "REG_SZ", $ftype)
			; Optional Explorer > New submenu entry (creates an empty file).
			Local $fShowNew = (Number(IniRead($typesini, $aExts[$i], "shownew", $GUI_UNCHECKED)) = $GUI_CHECKED)
			; Set the file type display name.  Explorer's New menu shows this name for every ShellNew entry that the host already has
			; for the extension (ie zip, rar), so the "FAP_<ext> File" name is only used when "Show in New menu" is ticked.
			; Otherwise the display name of the original (host) file type is kept.
			Local $newDisplayName = "", $sFriendly = ""
			If $fShowNew Then
				$newDisplayName = StringStripWS(IniRead($typesini, $aExts[$i], "newname", ""), 3)
				If $newDisplayName = "" Then $newDisplayName = "FAP_" & $aExts[$i] & " File"
			Else
				If $origftype <> "" And Not _IsOwnFtype($origftype) Then
					$newDisplayName = RegRead("HKCR\" & $origftype, "")
					$sFriendly = RegRead("HKCR\" & $origftype, "FriendlyTypeName")
				EndIf
				If $newDisplayName = "" Then $newDisplayName = StringUpper($aExts[$i]) & " File"
			EndIf
			RegWrite("HKCU\Software\Classes\" & $ftype, "", "REG_SZ", $newDisplayName)
			If $sFriendly <> "" Then RegWrite("HKCU\Software\Classes\" & $ftype, "FriendlyTypeName", "REG_SZ", $sFriendly)
			Local $fUseTemplate = ($fShowNew And Number(IniRead($typesini, $aExts[$i], "usetemplate", $GUI_UNCHECKED)) = $GUI_CHECKED)
			Local $sTemplate = ""
			If $fUseTemplate Then
				$sTemplate = _GetNewItemsTemplatePath($aExts[$i])
				If Not FileExists($sTemplate) Then
					_LanguageMsgBox(48, "File Types - Template Missing", "Please add the file with this name:" & @CRLF & @CRLF & _
						StringUpper($aExts[$i]) & "." & $aExts[$i] & @CRLF & @CRLF & "Folder: Data\newitems")
					; Keep the rest of this extension's association setup intact, but do not add it to New.
					_RestoreShellNew($aExts[$i])
					$fShowNew = False
				EndIf
			EndIf
			_ConfigureShellNew($aExts[$i], $fShowNew, $sTemplate)
			; the host's New-menu entry of this extension is stored below its file type (ie .docx\Word.Document.12\ShellNew) and is only
			; used while that file type is the extension's file type: copy it to the FAP file type so the entry stays in the New menu
			If Not $fShowNew And $origftype <> "" And Not _IsOwnFtype($origftype) And _
					_RegKeyExists("HKCR\." & $aExts[$i] & "\" & $origftype & "\ShellNew") Then _
				_RegCopyKey("HKCR\." & $aExts[$i] & "\" & $origftype & "\ShellNew", "HKCU\Software\Classes\." & $aExts[$i] & "\" & $ftype & "\ShellNew")
			; backup FileExts key
			Local $sFE = "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\." & $aExts[$i]
			Local $fFeDone = True
			If $bKeepUC Then
				; Preserve Windows' protected default app choice, even when FAP has a preferred handler.
				; Windows 8+ requires the user to change UserChoice through Windows Settings.
			ElseIf _RegKeyExists("HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\." & $aExts[$i]) Then ; key exists
				; backup
				If _RegKeyExists($sFE & "\UserChoice") Or _RegKeyExists($sFE & "\UserChoiceLatest") Then
					; the FAP default association takes over this extension.  Windows' own default app (UserChoice) is protected by a hash
					; that includes the key's last write time, so a COPY of it is rejected when it is put back on Remove (the default app,
					; ie WinRAR for zip, is lost).  The key is therefore RENAMED, its subkeys keep their data and time.
					; If Windows does not allow the rename, the user's choice is left untouched (the FAP default may then not take effect).
					$fFeDone = _RegRenameKey($sFE, "." & $aExts[$i] & "_FAP")
				Else
					_RegMoveKey($sFE, $sFE & "_FAP")
				EndIf
				If $fFeDone Then
					; don't copy any defaut "Open With..." settings
					_RegCopyKey($sFE & "_FAP\OpenWithList", $sFE & "\OpenWithList")
					_RegCopyKey($sFE & "_FAP\OpenWithProgids", $sFE & "\OpenWithProgids")
				EndIf
			Else
				; fake backup
				RegWrite("HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\." & $aExts[$i] & "_none")
			EndIf
			; copy host associations if checked and they exist
			If $fCopyhost And $origftype <> "" Then
				Local $j = 1, $key, $displayname
				While 1
					; loop all keys
					$key = RegEnumKey("HKCR\" & $origftype & "\shell", $j)
					If @error Then ExitLoop
					; copy key to new ftype
					_RegCopyKey("HKCR\" & $origftype & "\shell\" & $key, "HKCU\Software\Classes\" & $ftype & "\shell\Host_" & $key)
					; rename display value
					$displayname = RegRead("HKCU\Software\Classes\" & $ftype & "\shell\Host_" & $key, "")
					If $displayname = "" Then
						$displayname = "HOST: " & _StringProper($key)
					Else
						$displayname = "HOST: " & _StringProper($displayname)
					EndIf
					RegWrite("HKCU\Software\Classes\" & $ftype & "\shell\Host_" & $key, "", "REG_SZ", $displayname)
					$j += 1
				WEnd
			EndIf
			; default association value
			If $defFAPassoc = "(no default)" Or $fHostoverride Then
				; try host default first
				If $fCopyhost And $origdefaultassoc <> "" Then
					; write default host association
					RegWrite("HKCU\Software\Classes\" & $ftype & "\shell", "", "REG_SZ", "Host_" & $origdefaultassoc)
				ElseIf $fCopyhost Then
					; try to use open verb for host default
					If _RegKeyExists("HKCR\" & $origftype & "\shell\open") Then _
						RegWrite("HKCU\Software\Classes\" & $ftype & "\shell", "", "REG_SZ", "Host_open")
				EndIf
			EndIf
			; host override true if originally true and successfully set a host default association
			$fHostoverride = $fHostoverride And (RegRead("HKCU\Software\Classes\" & $ftype & "\shell", "") <> "")
			; set FAP default if not empty and host did not override
			If $defFAPassoc <> "(no default)" And Not $fHostoverride Then
				; write default FAP association
				For $j = 1 To $aDefaultAssociations[0]
					Local $aSplit = StringSplit($aDefaultAssociations[$j], ",")
					; aSplit: [1] = extension, [2] = association name, [3] = association command
					If $aExts[$i] = $aSplit[1] And $defFAPassoc = $aSplit[2] Then
						; extension and association match, write command
						RegWrite("HKCU\Software\Classes\" & $ftype & "\shell", "", "REG_SZ", $aSplit[3])
						ExitLoop
					EndIf
				Next
			EndIf
			; create 'open' key for XP 'New' menu hack if there is a 'ShellNew' key for the extension
			If Not $fVistaOrBetter And _RegKeyExists("HKCR\." & $aExts[$i] & "\ShellNew") Then
				; find a suitable open default
				Local $opencmd
				; if default exists
				Local $openverb = RegRead("HKCU\Software\Classes\" & $ftype & "\shell", "")
				If $openverb <> "" Then
					$opencmd = RegRead("HKCU\Software\Classes\" & $ftype & "\shell\" & $openverb & "\command", "")
				Else
					; we have to write something, so use FAP's first association
					Local $sections = _ReadINISections()
					For $k = 1 To $sections[0]
						; search mode array of each section for matching filetype, use that command
						Local $aMode = _SplitAssociationModes(IniRead($associni, $sections[$k], "mode", "none"))
						_ArraySearch($aMode, $aExts[$i])
						If Not @error Then
							$opencmd = _GetFullCommand(IniRead($associni, $sections[$k], "command", "none"))
							ExitLoop
						EndIf
					Next
				EndIf
				; write default command if found
				If $opencmd <> "" And $opencmd <> "none" Then RegWrite("HKCU\Software\Classes\" & $ftype & "\shell\open\command", "", "REG_SZ", _RegCommandFor($opencmd))
			EndIf
			; write icon
			Local $failover = False
			; FAP default association overrides host icon, if host doesn't take precedence
			; if host associations are active and no FAP default set or host takes precedence, use host icon if it exists, otherwise failover to FAP icon
			If $fCopyhost And ($fHostoverride Or $defFAPassoc = "(no default)") Then
				If _RegKeyExists("HKCR\" & $origftype & "\DefaultIcon") Then
					_RegCopyKey("HKCR\" & $origftype & "\DefaultIcon", "HKCU\Software\Classes\" & $ftype & "\DefaultIcon")
				Else
					$failover = True
				EndIf
			EndIf
			; write FAP icon if it exists and host associations are not active, there is a FAP default association, or the host icon was not found
			If $icon <> "" And (Not $fCopyhost Or ($defFAPassoc <> "(no default)" And Not $fHostoverride) Or $failover) Then _
				RegWrite("HKCU\Software\Classes\" & $ftype & "\DefaultIcon", "", "REG_SZ", $icon)
			; write NeverShowExt value
			If $fHide Then RegWrite("HKCU\Software\Classes\" & $ftype, "NeverShowExt", "REG_SZ", "")
			; special key for URL filetype (always exists by default)
			If StringUpper($aExts[$i]) = "URL" Then _
				RegWrite("HKCU\Software\Classes\" & $ftype & "\shellex\IconHandler", "", "REG_SZ", "{FBF23B40-E3F0-101B-8488-00AA003E56F8}")
		Next
	EndIf
EndFunc

Func _RemoveFtypeSettings($fFinal = False)
	Local $i, $ftype, $j, $key

	Local $aExts = IniReadSectionNames($typesini)
	If IsArray($aExts) Then
		For $i = 1 To $aExts[0]
			If $aExts[$i] = "exe" Or $aExts[$i] = "com" Or $aExts[$i] = "" Then ContinueLoop
			$ftype = "FAP_" & $aExts[$i]
			If $fFinal Then
				;; ====== do these only on final removal
				; remove FAP New-menu registration value and file type
				_RestoreShellNew($aExts[$i])
				RegDelete("HKCU\Software\Classes\" & $ftype)
				RegDelete("HKCU\Software\Classes\." & $aExts[$i] & "\" & $ftype) ; copy of the host's New-menu entry
				If _RegValueExists("HKCU\Software\Classes\." & $aExts[$i], "_delete_") Then
					; delete extension
					RegDelete("HKCU\Software\Classes\." & $aExts[$i])
				EndIf
			Else
				;; ====== do these only on ftype settings changes
				_RestoreShellNew($aExts[$i])
				; remove host associations
				$j = 1
				While 1
					$key = RegEnumKey("HKCU\Software\Classes\" & $ftype & "\shell", $j)
					If @error Then ExitLoop
					; check for Host_ key
					If StringLeft($key, 5) = "Host_" Then RegDelete("HKCU\Software\Classes\" & $ftype & "\shell\" & $key)
					$j += 1
				WEnd
				; remove default value
				RegDelete("HKCU\Software\Classes\" & $ftype & "\shell", "")
				; remove DefaultIcon setting
				RegDelete("HKCU\Software\Classes\" & $ftype & "\DefaultIcon")
				; remove NeverShowExt setting
				RegDelete("HKCU\Software\Classes\" & $ftype, "NeverShowExt")
			EndIf
			;; ====== do these every time
			; restore default value
			If _RegKeyExists("HKCU\Software\Classes\." & $aExts[$i]) Then
				If RegRead("HKCU\Software\Classes\." & $aExts[$i], "_old_default_") = "_none_" Then
					RegDelete("HKCU\Software\Classes\." & $aExts[$i], "")
					RegDelete("HKCU\Software\Classes\." & $aExts[$i], "_old_default_")
				Else
					_RegMoveValue("HKCU\Software\Classes\." & $aExts[$i], "_old_default_", "HKCU\Software\Classes\." & $aExts[$i], "")
				EndIf
			EndIf
			; restore FileExts key
			If _RegKeyExists("HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\." & $aExts[$i] & "_none") Then ; fake key exists
				; delete .ext and fake
				RegDelete("HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\." & $aExts[$i])
				RegDelete("HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\." & $aExts[$i] & "_none")
			; fake key does not exist, restore backup if it exists
			ElseIf _RegKeyExists("HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\." & $aExts[$i] & "_FAP") Then ; key exists
				RegDelete("HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\." & $aExts[$i]) ; FAP's temporary .ext key
				; rename the original key back (keeps UserChoice valid), copy only if the rename is not possible
				If Not _RegRenameKey("HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\." & $aExts[$i] & "_FAP", "." & $aExts[$i]) Then _
						_RegMoveKey("HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\." & $aExts[$i] & "_FAP", _
								"HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\." & $aExts[$i])
			; else already in original state
			EndIf
		Next
	EndIf
EndFunc

Func _DoSendToShortcuts($fAdd = True)
	Local $aSplit
	Local Const $CSIDL_SENDTO = 0x0009
	Local Const $CSIDL_FLAG_NO_ALIAS = 0x1000
	Local Const $SHGFP_TYPE_CURRENT = 0x0000
	Local $aItems = IniReadSection($sendtoini, "sendto")
	If IsArray($aItems) Then
		Local $SendTo = _WinAPI_SHGetFolderPath(BitOR($CSIDL_FLAG_NO_ALIAS, $CSIDL_SENDTO), $SHGFP_TYPE_CURRENT)
		If @error Then Return ; some error getting SendTo location
		For $i = 1 To $aItems[0][0]
			If $fAdd Then
				; [0] = exe path, [1] = args
				$aSplit = _CommandSplit(_GetFullCommand($aItems[$i][1]))
				FileCreateShortcut($aSplit[0], $SendTo & "\" & $aItems[$i][0] & " FAP.lnk", "", $aSplit[1])
			Else
				FileDelete($SendTo & "\" & $aItems[$i][0] & " FAP.lnk")
			EndIf
		Next
	EndIf
EndFunc

Func _FileAssociations($work)
	Local $section, $mode, $title, $cmdRaw, $cmdDrive, $command, $bSingle, $j, $icon, $verbKey, $targetClass, $sRaw, $sBase
	Local $bFiles, $bFolders, $bDrives, $bRecycle, $bBackground, $bExt, $bNeedMain, $cmdFolder, $bAdmin, $sGroup, $sGroupIcon, $sRecycleCommand, $sMixedCommand
	Local $sAssocINI, $sTypesINI, $sSendToINI

	Switch $work
		Case "add" ; add context menu entries
			If $state = 1 Then Return ; don't do anything if already installed
			If Not _SaveMachineSnapshot() Then Return
			; write state data and set variable
			If Not _WriteMachineState(1) Then Return
			$oGrp = 0 ; group submenus are written once per run
			$sPAEnv = _PAEnvEncode() ; values supplied by the PortableApps.com Platform for child applications
			$section = _ReadINISections()
			For $i = 1 To $section[0]
				If Number(IniRead($associni, $section[$i], "disabled", $GUI_UNCHECKED)) = $GUI_CHECKED Then ContinueLoop ; disabled association
				$mode = _SplitAssociationModes(IniRead($associni, $section[$i], "mode", "")) ; file extensions
				$title = IniRead($associni, $section[$i], "title", "none")
				$cmdRaw = ""
				$sRaw = IniRead($associni, $section[$i], "command", "")
				If $sRaw <> "" Then $cmdRaw = _GetFullCommand($sRaw) ; resolve relative path
				$cmdDrive = ""
				$sRaw = IniRead($associni, $section[$i], "drivecommand", "")
				If $sRaw <> "" Then $cmdDrive = _GetFullCommand($sRaw)
				If $cmdDrive = "" Then $cmdDrive = $cmdRaw ; drives use the Command when there is no Drive Command
				$cmdFolder = ""
				$sRaw = IniRead($associni, $section[$i], "foldercommand", "")
				If $sRaw <> "" Then $cmdFolder = _GetFullCommand($sRaw)
				If $cmdFolder = "" Then $cmdFolder = $cmdRaw ; folders use the Command when there is no Folder Command
				$icon = _GetFullIcon(IniRead($associni, $section[$i], "icon", ""))
				$sGroup = IniRead($associni, $section[$i], "group", "")
				$sGroupIcon = ""
				If $sGroup <> "" Then
					If _GroupExists($sGroup) Then
						$sGroupIcon = _GetFullIcon(IniRead($associni, _GroupSec($sGroup), "icon", ""))
					Else
						$sGroup = "" ; group does not exist (any more): direct entry
					EndIf
				EndIf
				$bFiles = _AssocFlag($section[$i], "files")
				$bFolders = _AssocFlag($section[$i], "folders")
				$bDrives = _AssocFlag($section[$i], "drives")
				$bRecycle = _AssocFlag($section[$i], "recycle")
				$bBackground = _AssocFlag($section[$i], "background")
				$bExt = _AssocHasExt($mode)
				$bNeedMain = ($bFiles Or $bRecycle Or $bBackground Or $bExt) ; targets that use the Command
				If $section[$i] = "" Or $title = "none" Or Not ($bNeedMain Or $bDrives Or $bFolders) Or _
						($bNeedMain And $cmdRaw = "") Or ($bDrives And $cmdDrive = "") Or ($bFolders And $cmdFolder = "") Then ; if any errors reading INI, goto next section
					_LanguageMsgBox(0, "Error", "Error reading INI section." & @CRLF & "Section = `" & $section[$i] & "`")
					ContinueLoop
				EndIf
				$bAdmin = _AssocFlag($section[$i], "admin") ; run as administrator
				$bSingle = _AssocFlag($section[$i], "single") ; single selected item only (files, folders, drives, extensions)
				$command = _RegCommandFor($cmdRaw, $bAdmin) ; commands with %%1 get the multi-file launcher
				$sBase = "HKCU\Software\Classes\"
				; special targets
				If $bFiles And $bFolders Then
					$sMixedCommand = _RegCommandMixed($cmdRaw, $cmdFolder, $bAdmin)
					_WriteVerb(_GroupVerbKey($sBase & "AllFilesystemObjects\shell", "FAP_" & $section[$i], $sGroup, $sGroupIcon, $bSingle), $title, $sMixedCommand, $icon, $bSingle)
				Else
					If $bFiles Then _WriteVerb(_GroupVerbKey($sBase & "*\shell", "FAP_" & $section[$i], $sGroup, $sGroupIcon, $bSingle), $title, $command, $icon, $bSingle)
					If $bFolders Then _WriteVerb(_GroupVerbKey($sBase & "Directory\shell", "FAP_" & $section[$i], $sGroup, $sGroupIcon, $bSingle), $title, _RegCommandFor($cmdFolder, $bAdmin), $icon, $bSingle)
				EndIf
				If $bDrives Then _WriteVerb(_GroupVerbKey($sBase & "Drive\shell", "FAP_" & $section[$i], $sGroup, $sGroupIcon, $bSingle), $title, _RegCommandFor($cmdDrive, $bAdmin), $icon, $bSingle)
				If $bBackground Then _WriteVerb(_GroupVerbKey($sBase & "Directory\Background\shell", "FAP_" & $section[$i], $sGroup, $sGroupIcon, False), $title, _RegCommandBg($cmdRaw, $bAdmin), $icon)
				If $bRecycle Then
					$sRecycleCommand = _RegCommand($cmdRaw)
					If $sPAEnv <> "" And Not StringInStr($cmdRaw, "%%1") Then $sRecycleCommand = _RegCommandEnv($cmdRaw)
					_WriteVerb(_GroupVerbKey($sBase & "CLSID\{645FF040-5081-101B-9F08-00AA002F954E}\shell", $title, $sGroup, $sGroupIcon, False), $title, $sRecycleCommand, $icon)
				EndIf
				; file extensions
				For $j = 1 To $mode[0]
					If $mode[$j] = "" Then ContinueLoop ; no blank extension
					; EXE/COM get a context-menu verb on their existing Windows class.
					; This does not replace or modify their default open action.
					Switch StringLower($mode[$j])
						Case "exe"
							$targetClass = "exefile"
						Case "com"
							$targetClass = "comfile"
						Case Else
							$targetClass = "FAP_" & $mode[$j]
					EndSwitch
					; write association data
					$verbKey = _GroupVerbKey($sBase & $targetClass & "\shell", "FAP_" & $i & "_" & $j, $sGroup, $sGroupIcon, $bSingle)
					_WriteVerb($verbKey, $title, $command, $icon, $bSingle)
					; Also write the same verb to SystemFileAssociations\.ext.  Windows ignores the .ext -> FAP_ext
					; link when the user has a default app chosen (FileExts\.ext\UserChoice, usual for mp3, mp4, ...), so the verb
					; in the FAP_ext class would not be shown.  SystemFileAssociations is always merged into the menu.
					If StringLower($mode[$j]) <> "exe" And StringLower($mode[$j]) <> "com" Then _
						_WriteVerb(_GroupVerbKey($sBase & "SystemFileAssociations\." & $mode[$j] & "\shell", "FAP_" & $i & "_" & $j, $sGroup, $sGroupIcon, $bSingle), $title, $command, $icon, $bSingle)
					; Only normal extensions are listed as configurable FAP file types.
					If StringLower($mode[$j]) <> "exe" And StringLower($mode[$j]) <> "com" And $sGroup = "" Then ; (entries in a group have no top level verb: no default action)
						$aDefaultAssociations[0] += 1
						_ArrayAdd($aDefaultAssociations, $mode[$j] & "," & $section[$i] & ",FAP_" & $i & "_" & $j)
					EndIf
				Next
				; backup Applications keys
				If $cmdRaw <> "" Then _AppKeyBackup(_GetExeName($cmdRaw))
				If $bDrives And $cmdDrive <> $cmdRaw Then _AppKeyBackup(_GetExeName($cmdDrive))
				If $bFolders And $cmdFolder <> $cmdRaw Then _AppKeyBackup(_GetExeName($cmdFolder))
			Next
			_WriteFtypeSettings()
			_RefreshNow()
			_DoSendToShortcuts()
		Case "remove" ; remove context menu entries
			If $state = 0 Then Return ; don't do anything if not installed
			; change state status
			If Not _WriteMachineState(0) Then Return
			; Use the exact profile data applied on this computer, even if the portable profile has since changed.
			$sAssocINI = $associni
			$sTypesINI = $typesini
			$sSendToINI = $sendtoini
			If FileExists(_MachineSnapshotPath("_assoc.ini")) Then
				$associni = _MachineSnapshotPath("_assoc.ini")
				$typesini = _MachineSnapshotPath("_types.ini")
				$sendtoini = _MachineSnapshotPath("_sendto.ini")
			EndIf
			$section = _ReadINISections()
			For $i = 1 To $section[0]
				If Number(IniRead($associni, $section[$i], "disabled", $GUI_UNCHECKED)) = $GUI_CHECKED Then ContinueLoop ; disabled association
				$mode = _SplitAssociationModes(IniRead($associni, $section[$i], "mode", "")) ; file extensions
				$title = IniRead($associni, $section[$i], "title", "none")
				If $section[$i] = "" Or $title = "none" Then ContinueLoop ; if any errors reading INI, goto next section
				$bFiles = _AssocFlag($section[$i], "files")
				$bFolders = _AssocFlag($section[$i], "folders")
				$cmdRaw = ""
				$sRaw = IniRead($associni, $section[$i], "command", "")
				If $sRaw <> "" Then $cmdRaw = _GetFullCommand($sRaw)
				$cmdDrive = ""
				$sRaw = IniRead($associni, $section[$i], "drivecommand", "")
				If $sRaw <> "" Then $cmdDrive = _GetFullCommand($sRaw)
				If $cmdDrive = "" Then $cmdDrive = $cmdRaw
				$cmdFolder = ""
				$sRaw = IniRead($associni, $section[$i], "foldercommand", "")
				If $sRaw <> "" Then $cmdFolder = _GetFullCommand($sRaw)
				If $cmdFolder = "" Then $cmdFolder = $cmdRaw
				$sBase = "HKCU\Software\Classes\"
				If $bFiles And $bFolders Then
					; remove legacy per-class entries as well as the shared mixed-selection verb
					_RegDeleteItem($sBase & "*\shell", "FAP_" & $section[$i], $sBase & "*")
					_RegDeleteItem($sBase & "Directory\shell", "FAP_" & $section[$i], $sBase & "Directory")
					_RegDeleteItem($sBase & "AllFilesystemObjects\shell", "FAP_" & $section[$i], $sBase & "AllFilesystemObjects")
				Else
					If $bFiles Then _RegDeleteItem($sBase & "*\shell", "FAP_" & $section[$i], $sBase & "*")
					If $bFolders Then _RegDeleteItem($sBase & "Directory\shell", "FAP_" & $section[$i], $sBase & "Directory")
				EndIf
				If _AssocFlag($section[$i], "drives") Then _RegDeleteItem($sBase & "Drive\shell", "FAP_" & $section[$i], $sBase & "Drive")
				If _AssocFlag($section[$i], "background") Then _RegDeleteItem($sBase & "Directory\Background\shell", "FAP_" & $section[$i], $sBase & "Directory")
				If _AssocFlag($section[$i], "recycle") Then _
						_RegDeleteItem($sBase & "CLSID\{645FF040-5081-101B-9F08-00AA002F954E}\shell", $title, $sBase & "CLSID")
				For $j = 1 To $mode[0]
					If $mode[$j] = "" Then ContinueLoop
					Switch StringLower($mode[$j])
						Case "exe"
							$targetClass = "exefile"
						Case "com"
							$targetClass = "comfile"
						Case Else
							$targetClass = "FAP_" & $mode[$j]
					EndSwitch
					_RegDeleteItem($sBase & $targetClass & "\shell", "FAP_" & $i & "_" & $j, "")
					If StringLower($mode[$j]) <> "exe" And StringLower($mode[$j]) <> "com" Then _
						_RegDeleteItem($sBase & "SystemFileAssociations\." & $mode[$j] & "\shell", "FAP_" & $i & "_" & $j, _
								$sBase & "SystemFileAssociations\." & $mode[$j]) ; also removes the empty parent keys
				Next
				; reset default association array
				Dim $aDefaultAssociations[1] = [0]
				; restore Applications keys
				If $cmdRaw <> "" Then _AppKeyRestore(_GetExeName($cmdRaw))
				If _AssocFlag($section[$i], "drives") And $cmdDrive <> $cmdRaw Then _AppKeyRestore(_GetExeName($cmdDrive))
				If _AssocFlag($section[$i], "folders") And $cmdFolder <> $cmdRaw Then _AppKeyRestore(_GetExeName($cmdFolder))
			Next
			_RemoveFtypeSettings(True)
			_RefreshNow()
			_DoSendToShortcuts(False)
			$associni = $sAssocINI
			$typesini = $sTypesINI
			$sendtoini = $sSendToINI
		Case Else ; invalid commandline
			_LanguageMsgBox(16, "Error", "Invalid argument.")
			Exit
	EndSwitch
EndFunc

Func _Exit()
	If $fExiting Then Return
	$fExiting = True
	; Hide the UI before synchronous association cleanup so a closing window is not left frozen onscreen.
	If $nGUI Then GUISetState(@SW_HIDE, $nGUI)
	TraySetState(2)
	AdlibUnRegister("_ThemeSecondPass")
	AdlibUnRegister("_ThemeFollowSystem")
	AdlibUnRegister("_AssocDblClick")
	AdlibUnRegister("_TypeDblClick")
	AdlibUnRegister("_ShowFromSecondInstance")
	If $onclose = 1 Then _FileAssociations("remove") ; remove entries
	; reset original listview window procedure and free the callback
	If $oldWndProc Then _WinAPI_SetWindowLong($hsLV, $GWL_WNDPROC, $oldWndProc)
	If $pWndProc Then DllCallbackFree($pWndProc)
	If $hThemeProc Then DllCallbackFree($hThemeProc)
	_ProfileIconsFree()
	Exit
EndFunc
#EndRegion Main Functions

#Region Groups (submenus of the context menu)
;=======================================================================================
; Entries can be put in a group.  A group has a name and an icon; its entries are shown in a submenu with that
; name and icon, entries without a group are shown directly in the context menu.
; INI ([<profile>_assoc.ini]):   [@group:<name>]  name=<name>  icon=<path[,index]>      and, in an association,  group=<name>
; Registry:  <class>\shell\FAPGroup_<name>  (MUIVerb, Icon, SubCommands="")  with the entries in  ...\shell\FAPGroup_<name>\shell\<entry>
;=======================================================================================
Func _GroupSec($sName)
	Return "@group:" & $sName
EndFunc

Func _GroupExists($sName)
	If $sName = "" Then Return False
	IniReadSection($associni, _GroupSec($sName))
	Return Not @error
EndFunc

Func _GroupNames()
	Local $aSec = IniReadSectionNames($associni), $aOut[1] = [0], $k
	If @error Then Return $aOut
	For $k = 1 To $aSec[0]
		If StringLeft($aSec[$k], 7) = "@group:" Then
			$aOut[0] += 1
			ReDim $aOut[$aOut[0] + 1]
			$aOut[$aOut[0]] = StringTrimLeft($aSec[$k], 7)
		EndIf
	Next
	If $aOut[0] > 1 Then _ArraySort($aOut, 0, 1)
	Return $aOut
EndFunc

Func _GroupUsage($sName)
	Local $aSec = _ReadINISections(), $k, $n = 0
	For $k = 1 To $aSec[0]
		If IniRead($associni, $aSec[$k], "group", "") = $sName Then $n += 1
	Next
	Return $n
EndFunc

Func _GroupComboFill($sSelect = "")
	; group drop-down of the association editor
	Local $aN = _GroupNames(), $s = "(none)", $k, $sDef = "(none)"
	For $k = 1 To $aN[0]
		$s &= "|" & $aN[$k]
		If $aN[$k] = $sSelect Then $sDef = $aN[$k]
	Next
	GUICtrlSetData($eGroup, "") ; clear first: GUICtrlSetData adds to the list of a combo
	GUICtrlSetData($eGroup, $s, $sDef)
EndFunc

Func _GroupsOpen($hBack)
	$hGroupBack = $hBack
	_RefreshGroupLV()
	GUISetState(@SW_DISABLE, $hBack)
	GUISetState(@SW_SHOW, $gmGUI)
EndFunc

Func _GroupsFromList()
	_GroupsOpen($aGUI)
EndFunc

Func _GroupsFromEditor()
	_GroupsOpen($eGUI)
EndFunc

Func _GroupsClose()
	Local $sCur = GUICtrlRead($eGroup)
	GUISetState(@SW_HIDE, $gmGUI)
	GUISetState(@SW_ENABLE, $hGroupBack)
	WinActivate($hGroupBack)
	_GroupComboFill($sCur) ; groups may have been added, renamed or deleted
	_RefreshAssocGUI()
EndFunc

Func _GroupSelected()
	Local $aSel = _GUICtrlListView_GetSelectedIndices($hGroupLV, True)
	If Not IsArray($aSel) Then Return ""
	If $aSel[0] < 1 Then Return ""
	Return _GUICtrlListView_GetItemText($hGroupLV, $aSel[1], 0)
EndFunc

Func _RefreshGroupLV($sSelect = "")
	Local $aN = _GroupNames(), $k, $idx, $hIL, $hOld, $iSel = -1, $sSel = $sSelect
	If $sSel = "" Then $sSel = _GroupSelected()
	$hIL = _GUIImageList_Create(16, 16, 5, 1)
	$hOld = _GUICtrlListView_SetImageList($hGroupLV, $hIL, 1)
	If $hOld Then _GUIImageList_Destroy($hOld)
	_GUICtrlListView_BeginUpdate($hGroupLV)
	_GUICtrlListView_DeleteAllItems($hGroupLV)
	For $k = 1 To $aN[0]
		$idx = _GUICtrlListView_AddItem($hGroupLV, $aN[$k], _IconToImage($hIL, IniRead($associni, _GroupSec($aN[$k]), "icon", "")))
		_GUICtrlListView_AddSubItem($hGroupLV, $idx, _GroupUsage($aN[$k]), 1)
		If $aN[$k] = $sSel Then $iSel = $idx
	Next
	If $iSel = -1 And $aN[0] > 0 Then $iSel = 0
	If $iSel >= 0 Then _GUICtrlListView_SetItemSelected($hGroupLV, $iSel, True, True)
	_GUICtrlListView_EndUpdate($hGroupLV)
EndFunc

Func _GroupOpenEditor()
	GUISetState(@SW_DISABLE, $gmGUI)
	GUISetState(@SW_SHOW, $geGUI)
	GUICtrlSetState($geName, $GUI_FOCUS)
EndFunc

Func _GroupAdd()
	$sGroupEdit = ""
	GUICtrlSetData($geName, "")
	GUICtrlSetData($geIcon, "")
	GUICtrlSetData($geIconIdx, "0")
	_GroupIconPreview()
	WinSetTitle($geGUI, "", "Add Group")
	_GroupOpenEditor()
EndFunc

Func _GroupEdit()
	Local $sName = _GroupSelected(), $aIcon
	If $sName = "" Then
		_LanguageMsgBox(0 + 64, "Edit Group", "Select a group in the list first.", 0, $gmGUI)
		Return
	EndIf
	$sGroupEdit = $sName
	$aIcon = _ParseAssocIcon(IniRead($associni, _GroupSec($sName), "icon", ""))
	GUICtrlSetData($geName, $sName)
	GUICtrlSetData($geIcon, $aIcon[0])
	GUICtrlSetData($geIconIdx, $aIcon[1])
	_GroupIconPreview()
	WinSetTitle($geGUI, "", "Edit Group - " & $sName)
	_GroupOpenEditor()
EndFunc

Func _GroupIconPreview()
	Local $sPath = GUICtrlRead($geIcon)
	If $sPath <> "" And FileExists($sPath) Then
		GUICtrlSetImage($gePreview, $sPath, Number(GUICtrlRead($geIconIdx)))
	Else
		GUICtrlSetImage($gePreview, "", 0)
	EndIf
EndFunc

Func _GroupBrowseIcon()
	Local $sPath = GUICtrlRead($geIcon), $sInitial = @ScriptDir
	If $sPath <> "" And FileExists($sPath) Then $sInitial = $sPath
	$sPath = FileOpenDialog("Choose group icon", $sInitial, "Icon and resource files (*.ico;*.exe;*.dll)|All files (*.*)", 1, "", $geGUI)
	If @error Then Return
	GUICtrlSetData($geIcon, $sPath)
	GUICtrlSetData($geIconIdx, "0")
	_GroupIconPreview()
EndFunc

Func _GroupCancel()
	GUISetState(@SW_HIDE, $geGUI)
	GUISetState(@SW_ENABLE, $gmGUI)
	WinActivate($gmGUI)
EndFunc

Func _GroupSave()
	Local $sName = StringStripWS(GUICtrlRead($geName), 3), $sIcon = "", $aSec, $k
	If $sName = "" Then
		_LanguageMsgBox(0 + 48, "Error", "The group name cannot be blank.", 0, $geGUI)
		Return
	EndIf
	If StringRegExp($sName, '[\\/:*?"<>|]') Or $sName = "(none)" Then
		_LanguageMsgBox(0 + 48, "Error", "The group name cannot contain these characters:" & @CRLF & @TAB & '\ / : * ? " < > |' & @CRLF & "and cannot be (none).", 0, $geGUI)
		Return
	EndIf
	If $sName <> $sGroupEdit And _GroupExists($sName) Then
		_LanguageMsgBox(0 + 48, "Error", "A group named '" & $sName & "' already exists.", 0, $geGUI)
		Return
	EndIf
	If GUICtrlRead($geIcon) <> "" Then
		$sIcon = _GetRelAssocIcon(GUICtrlRead($geIcon), Number(GUICtrlRead($geIconIdx)))
		If @error Then
			_LanguageMsgBox(48, "Group icon", "The selected icon file does not exist:" & @CRLF & GUICtrlRead($geIcon), 0, $geGUI)
			Return
		EndIf
	EndIf
	IniWrite($associni, _GroupSec($sName), "name", $sName)
	If $sIcon = "" Then
		IniDelete($associni, _GroupSec($sName), "icon")
	Else
		IniWrite($associni, _GroupSec($sName), "icon", $sIcon)
	EndIf
	If $sGroupEdit <> "" And $sGroupEdit <> $sName Then ; renamed: move the entries to the new name
		$aSec = _ReadINISections()
		For $k = 1 To $aSec[0]
			If IniRead($associni, $aSec[$k], "group", "") = $sGroupEdit Then IniWrite($associni, $aSec[$k], "group", $sName)
		Next
		IniDelete($associni, _GroupSec($sGroupEdit))
	EndIf
	_GroupCancel()
	_RefreshGroupLV($sName)
EndFunc

Func _GroupDelete()
	Local $sName = _GroupSelected(), $aSec, $k, $n
	If $sName = "" Then
		_LanguageMsgBox(0 + 64, "Delete Group", "Select a group in the list first.", 0, $gmGUI)
		Return
	EndIf
	$n = _GroupUsage($sName)
	Local $sMsg = "Delete the group '" & $sName & "'?"
	If $n > 0 Then $sMsg &= @CRLF & @CRLF & "Its " & $n & " entries are not deleted, they are shown directly in the context menu."
	If 7 = _LanguageMsgBox(4 + 32 + 256, "Delete Group", $sMsg, 0, $gmGUI) Then Return
	$aSec = _ReadINISections()
	For $k = 1 To $aSec[0]
		If IniRead($associni, $aSec[$k], "group", "") = $sName Then IniDelete($associni, $aSec[$k], "group")
	Next
	IniDelete($associni, _GroupSec($sName))
	_RefreshGroupLV()
EndFunc

Func _RegSafeName($s)
	Return StringRegExpReplace($s, '[\\/]', "_")
EndFunc

Func _GroupVerbKey($sShellKey, $sItem, $sGroup, $sGroupIcon, $bSingle)
	; registry key of one entry.  Without a group: <shell>\<entry>.  With a group the entry is inside the submenu verb
	; <shell>\FAPGroup_<name>\shell\<entry>; the submenu verb is written the first time it is needed.
	If $sGroup = "" Then Return $sShellKey & "\" & $sItem
	Local $sParent = $sShellKey & "\FAPGroup_" & _RegSafeName($sGroup)
	If Not IsObj($oGrp) Then $oGrp = ObjCreate("Scripting.Dictionary")
	If Not $oGrp.Exists($sParent) Then
		RegWrite($sParent, "MUIVerb", "REG_SZ", $sGroup)
		RegWrite($sParent, "SubCommands", "REG_SZ", "") ; empty: the entries are in the "shell" subkey of this verb
		If $sGroupIcon <> "" Then
			RegWrite($sParent, "Icon", "REG_SZ", $sGroupIcon)
		Else
			RegDelete($sParent, "Icon")
		EndIf
		If $bSingle Then
			RegWrite($sParent, "MultiSelectModel", "REG_SZ", "Single")
		Else
			RegDelete($sParent, "MultiSelectModel")
		EndIf
		$oGrp.Add($sParent, $bSingle)
	ElseIf Not $bSingle Then
		If $oGrp.Item($sParent) Then ; an entry for several items: the submenu is shown for several items
			RegDelete($sParent, "MultiSelectModel")
			$oGrp.Item($sParent) = False
		EndIf
	EndIf
	Return $sParent & "\shell\" & $sItem
EndFunc

Func _RegDeleteItem($sShellKey, $sItem, $sStopKey)
	; removes the entry from the shell key: directly and from every group submenu (a submenu without entries is removed too).
	; $sStopKey: empty parent keys are removed up to this key, "" = only the entry itself.
	Local $aGrp[1] = [0], $k = 1, $sName, $g
	While 1
		$sName = RegEnumKey($sShellKey, $k)
		If @error Then ExitLoop
		If StringLeft($sName, 9) = "FAPGroup_" Then
			$aGrp[0] += 1
			ReDim $aGrp[$aGrp[0] + 1]
			$aGrp[$aGrp[0]] = $sName
		EndIf
		$k += 1
	WEnd
	For $g = 1 To $aGrp[0]
		RegDelete($sShellKey & "\" & $aGrp[$g] & "\shell\" & $sItem)
		RegEnumKey($sShellKey & "\" & $aGrp[$g] & "\shell", 1)
		If @error Then RegDelete($sShellKey & "\" & $aGrp[$g]) ; no entries left in this submenu
	Next
	If $sStopKey = "" Then
		RegDelete($sShellKey & "\" & $sItem)
	Else
		_RegDeleteVerb($sShellKey & "\" & $sItem, $sStopKey)
	EndIf
EndFunc
#EndRegion Groups (submenus of the context menu)

#Region Association targets (tick boxes, Drive Command)
;=======================================================================================
; Special targets are stored as flags in the association INI section (1 = on):
;   files, folders, drives, recycle, background      (+ single = single selected item only)
; "mode" only holds file extensions.  "drivecommand" is the command for drives (empty = use "command").
;=======================================================================================
Func _IsChk($idCtrl)
	Return BitAND(GUICtrlRead($idCtrl), $GUI_CHECKED) = $GUI_CHECKED
EndFunc

Func _AssocSetChk($idCtrl, $bOn)
	If $bOn Then
		GUICtrlSetState($idCtrl, $GUI_CHECKED)
	Else
		GUICtrlSetState($idCtrl, $GUI_UNCHECKED)
	EndIf
EndFunc

Func _AssocFlag($sSection, $sKey)
	Return Number(IniRead($associni, $sSection, $sKey, 0)) = 1
EndFunc

Func _AssocWriteFlag($sSection, $sKey, $bOn)
	If $bOn Then
		IniWrite($associni, $sSection, $sKey, "1")
	Else
		IniDelete($associni, $sSection, $sKey)
	EndIf
EndFunc

Func _AssocHasExt($aMode) ; $aMode = _SplitAssociationModes() array
	Local $k
	For $k = 1 To $aMode[0]
		If StringStripWS($aMode[$k], 3) <> "" Then Return True
	Next
	Return False
EndFunc

Func _AssocUpdateControls()
	; Files = every file (* wildcard): no extensions needed.
	; Drives and Folders have their own command. Only folders / drives: the main Command is not needed.
	Local $bFiles = _IsChk($chkFiles), $bFolders = _IsChk($chkFolders), $bDrives = _IsChk($chkDrives)
	Local $bRecycle = _IsChk($chkRecycle), $bBackground = _IsChk($chkBackground)
	Local $bUsesMain = ($bFiles Or $bRecycle Or $bBackground Or StringStripWS(GUICtrlRead($iMode), 8) <> "")
	Local $iState

	If $bFiles Then
		GUICtrlSetState($iMode, $GUI_DISABLE)
	Else
		GUICtrlSetState($iMode, $GUI_ENABLE)
	EndIf

	$iState = $GUI_DISABLE
	If $bDrives Then $iState = $GUI_ENABLE
	GUICtrlSetState($iDriveCmd, $iState)
	GUICtrlSetState($bBtnDrive, $iState)

	$iState = $GUI_DISABLE
	If $bFolders Then $iState = $GUI_ENABLE
	GUICtrlSetState($iFolderCmd, $iState)
	GUICtrlSetState($bBtnFolder, $iState)

	$iState = $GUI_ENABLE
	If Not $bUsesMain And ($bDrives Or $bFolders) Then $iState = $GUI_DISABLE
	GUICtrlSetState($iCommand, $iState)
	GUICtrlSetState($bBtn, $iState)
EndFunc

Func _MigrateAssocINI()
	; older INI files kept drives / files / folders / recycle / background in "mode":  convert them to the flags
	Local $aSec = IniReadSectionNames($associni), $i, $j, $aMode, $sKeep, $sTok, $aFlag[5], $bAny, $sCmd
	If @error Then Return
	For $i = 1 To $aSec[0]
		$aMode = _SplitAssociationModes(IniRead($associni, $aSec[$i], "mode", ""))
		$sKeep = ""
		$bAny = False
		For $j = 0 To 4
			$aFlag[$j] = 0
		Next
		For $j = 1 To $aMode[0]
			$sTok = StringStripWS($aMode[$j], 3)
			Switch StringLower($sTok)
				Case "file", "files"
					$aFlag[0] = 1
					$bAny = True
				Case "folder", "folders"
					$aFlag[1] = 1
					$bAny = True
				Case "drive", "drives"
					$aFlag[2] = 1
					$bAny = True
				Case "recycle"
					$aFlag[3] = 1
					$bAny = True
				Case "background"
					$aFlag[4] = 1
					$bAny = True
				Case ""
					; skip
				Case Else
					If $sKeep <> "" Then $sKeep &= "|"
					$sKeep &= $sTok
			EndSwitch
		Next
		If Not $bAny Then ContinueLoop
		If $aFlag[0] Then $sKeep = "" ; "files" = every file, extensions are not needed
		IniWrite($associni, $aSec[$i], "mode", $sKeep)
		_AssocWriteFlag($aSec[$i], "files", $aFlag[0])
		_AssocWriteFlag($aSec[$i], "folders", $aFlag[1])
		_AssocWriteFlag($aSec[$i], "drives", $aFlag[2])
		_AssocWriteFlag($aSec[$i], "recycle", $aFlag[3])
		_AssocWriteFlag($aSec[$i], "background", $aFlag[4])
		; only for drives: the old command becomes the Drive Command
		If $aFlag[2] And Not $aFlag[0] And Not $aFlag[1] And Not $aFlag[3] And Not $aFlag[4] And $sKeep = "" Then
			$sCmd = IniRead($associni, $aSec[$i], "command", "")
			If $sCmd <> "" Then IniWrite($associni, $aSec[$i], "drivecommand", "'" & $sCmd & "'")
			IniDelete($associni, $aSec[$i], "command")
		EndIf
	Next
EndFunc

Func _MigrateFolderCmd()
	; older INI: a folders-only association used "command"; folders now have their own "foldercommand"
	Local $aSec = IniReadSectionNames($associni), $i, $sCmd, $sMode
	If @error Then Return
	For $i = 1 To $aSec[0]
		If Not _AssocFlag($aSec[$i], "folders") Then ContinueLoop
		If IniRead($associni, $aSec[$i], "foldercommand", "") <> "" Then ContinueLoop
		If _AssocFlag($aSec[$i], "files") Or _AssocFlag($aSec[$i], "recycle") Or _AssocFlag($aSec[$i], "background") Then ContinueLoop
		$sMode = StringStripWS(IniRead($associni, $aSec[$i], "mode", ""), 8)
		If $sMode <> "" Then ContinueLoop
		$sCmd = IniRead($associni, $aSec[$i], "command", "")
		If $sCmd = "" Then ContinueLoop
		IniWrite($associni, $aSec[$i], "foldercommand", "'" & $sCmd & "'")
		If _AssocFlag($aSec[$i], "drives") And IniRead($associni, $aSec[$i], "drivecommand", "") = "" Then _
			IniWrite($associni, $aSec[$i], "drivecommand", "'" & $sCmd & "'")
		IniDelete($associni, $aSec[$i], "command")
	Next
EndFunc

Func _WriteVerb($verbKey, $title, $command, $icon, $bSingleOnly = False)
	RegWrite($verbKey, "", "REG_SZ", $title)
	If $bSingleOnly Then
		RegWrite($verbKey, "MultiSelectModel", "REG_SZ", "Single") ; hidden when several items are selected
	Else
		RegDelete($verbKey, "MultiSelectModel")
	EndIf
	RegWrite($verbKey & "\command", "", "REG_SZ", $command)
	; Windows shell verbs support an Icon value on the verb key.
	If $icon <> "" Then
		RegWrite($verbKey, "Icon", "REG_SZ", $icon)
	Else
		RegDelete($verbKey, "Icon")
	EndIf
EndFunc

Func _RegDeleteVerb($sVerbKey, $sStopKey)
	; delete the verb key, then delete empty parent keys up to (and including) $sStopKey
	Local $sKey = $sVerbKey, $iPos
	RegDelete($sVerbKey)
	While 1
		$iPos = StringInStr($sKey, "\", 0, -1)
		If $iPos = 0 Then ExitLoop
		$sKey = StringLeft($sKey, $iPos - 1)
		If Not _RegKeyEmpty($sKey) Then ExitLoop
		RegDelete($sKey)
		If $sKey = $sStopKey Then ExitLoop
	WEnd
EndFunc

Func _AppKeyBackup($exename)
	If $exename = "" Then Return
	; if key and fake do not exist, backup original if it exists
	If Not _RegKeyExists("HKCU\Software\Classes\Applications\" & $exename & "_FAP") And _
			Not _RegKeyExists("HKCU\Software\Classes\Applications\" & $exename & "_none") Then
		If _RegKeyExists("HKCU\Software\Classes\Applications\" & $exename) Then ; key exists
			_RegMoveKey("HKCU\Software\Classes\Applications\" & $exename, _
					"HKCU\Software\Classes\Applications\" & $exename & "_FAP")
		Else
			; fake backup
			RegWrite("HKCU\Software\Classes\Applications\" & $exename & "_none")
		EndIf
	; else already backed up, leave it alone
	EndIf
	If IsAdmin() Then ; admin account
		If Not _RegKeyExists("HKLM\Software\Classes\Applications\" & $exename & "_FAP") And _
				Not _RegKeyExists("HKLM\Software\Classes\Applications\" & $exename & "_none") Then
			If _RegKeyExists("HKLM\Software\Classes\Applications\" & $exename) Then ; key exists
				_RegMoveKey("HKLM\Software\Classes\Applications\" & $exename, _
						"HKLM\Software\Classes\Applications\" & $exename & "_FAP")
			Else
				; fake backup
				RegWrite("HKLM\Software\Classes\Applications\" & $exename & "_none")
			EndIf
		; else already backed up, leave it alone
		EndIf
	EndIf
EndFunc

Func _AppKeyRestore($exename)
	If $exename = "" Then Return
	If _RegKeyExists("HKCU\Software\Classes\Applications\" & $exename & "_none") Then ; fake key exists
		; delete key and fake
		RegDelete("HKCU\Software\Classes\Applications\" & $exename)
		RegDelete("HKCU\Software\Classes\Applications\" & $exename & "_none")
	; fake key does not exist, restore backup if it exists
	ElseIf _RegKeyExists("HKCU\Software\Classes\Applications\" & $exename & "_FAP") Then ; key exists
		RegDelete("HKCU\Software\Classes\Applications\" & $exename)
		_RegMoveKey("HKCU\Software\Classes\Applications\" & $exename & "_FAP", _
				"HKCU\Software\Classes\Applications\" & $exename)
	; else already in original state
	EndIf
	If IsAdmin() Then ; admin account
		If _RegKeyExists("HKLM\Software\Classes\Applications\" & $exename & "_none") Then ; fake key exists
			; delete key and fake
			RegDelete("HKLM\Software\Classes\Applications\" & $exename)
			RegDelete("HKLM\Software\Classes\Applications\" & $exename & "_none")
		; fake key does not exist, restore backup if it exists
		ElseIf _RegKeyExists("HKLM\Software\Classes\Applications\" & $exename & "_FAP") Then ; key exists
			RegDelete("HKLM\Software\Classes\Applications\" & $exename)
			_RegMoveKey("HKLM\Software\Classes\Applications\" & $exename & "_FAP", _
					"HKLM\Software\Classes\Applications\" & $exename)
		; else already in original state
		EndIf
	EndIf
EndFunc
#EndRegion Association targets (tick boxes, Drive Command)

#Region Multi-file launcher (%%1)
;=======================================================================================
; A command that contains %%1 receives ALL selected files in ONE run:
;     "FastCopy.exe" %%1      ->      FastCopy.exe "file1" "file2" "file3"
; Explorer starts one process per selected file, so for such commands the registry entry is a small
; wrapper:  FAP.exe multi_open <PortableApps.com values> <hex command> "%1"
; The wrapper processes pool their files (temp queue files); the first one starts the real command.
; Files are passed in name order (same as Explorer's default sort).
;=======================================================================================
Func _RegCommand($command, $bAdmin = False)
	If Not StringInStr($command, "%%1") Then Return $command
	Local $sSelf = '"' & @ScriptFullPath & '"', $sMode = "multi_open"
	If Not @Compiled Then $sSelf = '"' & @AutoItExe & '" ' & $sSelf
	If $bAdmin Then $sMode = "multi_open_admin"
	; "%1." : the added dot keeps a drive root like E:\ from ending in \" (read as an escaped quote); the launcher removes it again
	Return $sSelf & " " & $sMode & " " & _PAEnvArg() & " " & StringTrimLeft(StringToBinary($command, 4), 2) & ' "%1."'
EndFunc

Func _RegCommandMixed($sFileCommand, $sFolderCommand, $bAdmin = False)
	Local $sSelf = '"' & @ScriptFullPath & '"', $sMode = "mixed_open"
	If Not @Compiled Then $sSelf = '"' & @AutoItExe & '" ' & $sSelf
	If $bAdmin Then $sMode = "mixed_open_admin"
	Return $sSelf & " " & $sMode & " " & _PAEnvArg() & " " & _
			StringTrimLeft(StringToBinary($sFileCommand, 4), 2) & " " & _
			StringTrimLeft(StringToBinary($sFolderCommand, 4), 2) & ' "%1."'
EndFunc

Func _RegCommandFor($command, $bAdmin = False)
	; %%1 -> multi-file launcher, Run as Admin / PortableApps.com values -> per-process launcher
	If StringInStr($command, "%%1") Then Return _RegCommand($command, $bAdmin)
	If $bAdmin Then Return _RegCommandBg($command, True, '"%1."')
	If $sPAEnv <> "" Then Return _RegCommandBg($command, False, '"%1."')
	Return $command
EndFunc

Func _RegCommandEnv($command)
	Local $sSelf = '"' & @ScriptFullPath & '"'
	If Not @Compiled Then $sSelf = '"' & @AutoItExe & '" ' & $sSelf
	Return $sSelf & " env_open " & _PAEnvArg() & " " & StringTrimLeft(StringToBinary($command, 4), 2)
EndFunc

Func _EnvOpen()
	If $CmdLine[0] < 3 Then Return
	_PAEnvApplyHex($CmdLine[2])
	Local $sCommand = BinaryToString(Binary("0x" & $CmdLine[3]), 4)
	If $sCommand = "" Then Return
	_Launch($sCommand, @WorkingDir)
EndFunc

Func _MixedOpen($bAdmin = False)
	If $CmdLine[0] < 5 Then Return
	_PAEnvApplyHex($CmdLine[2])
	Local $sFileCommand = BinaryToString(Binary("0x" & $CmdLine[3]), 4)
	Local $sFolderCommand = BinaryToString(Binary("0x" & $CmdLine[4]), 4)
	Local $sPath = "", $sTemplate, $sWork = @WorkingDir, $sQ, $i, $iPos
	For $i = 5 To $CmdLine[0]
		If $sPath <> "" Then $sPath &= " "
		$sPath &= $CmdLine[$i]
	Next
	$sPath = StringReplace($sPath, '"', "")
	If StringRight($sPath, 1) = "." Then $sPath = StringTrimRight($sPath, 1)
	If $sPath = "" Then Return

	$sTemplate = $sFileCommand
	If FileExists($sPath) And StringInStr(FileGetAttrib($sPath), "D") Then
		$sTemplate = $sFolderCommand
		$sWork = $sPath
	Else
		$iPos = StringInStr($sPath, "\", 0, -1)
		If $iPos > 2 Then $sWork = StringLeft($sPath, $iPos)
	EndIf
	If $sTemplate = "" Then Return
	If StringInStr($sTemplate, "%%1") Then
		_MultiQueueRun($sTemplate, $CmdLine[2], $sPath & @LF, $bAdmin)
		Return
	EndIf

	$sQ = $sPath
	If StringRight($sQ, 1) = "\" Then $sQ &= "\"
	$sQ = '"' & $sQ & '"'
	$sTemplate = StringReplace($sTemplate, '"%1"', "%1")
	_Launch(StringReplace($sTemplate, "%1", $sQ), $sWork, $bAdmin)
EndFunc

Func _Launch($sCmd, $sWork, $bAdmin = False)
	; ShellExecute (not Run): programs that need administrator rights cannot be started by Run(),
	; ShellExecute shows the UAC prompt for them.  "runas" = always elevated.
	Local $aCmd = _CommandSplit($sCmd), $sVerb = "", $iRet
	Local $sExe = StringReplace($aCmd[0], '"', '')
	If $bAdmin Then $sVerb = "runas"
	$iRet = ShellExecute($sExe, $aCmd[1], $sWork, $sVerb)
	If Not $iRet And Not $bAdmin Then Run($sCmd, $sWork)
	Return $iRet
EndFunc

Func _MultiStamp() ; seconds counter, good enough to age out stale queue files
	Return @YEAR * 31622400 + @YDAY * 86400 + @HOUR * 3600 + @MIN * 60 + @SEC
EndFunc

Func _MultiHash($s)
	Local $h = 5381, $i
	For $i = 1 To StringLen($s)
		$h = Mod($h * 33 + Asc(StringMid($s, $i, 1)), 4294967291)
	Next
	Return Hex($h, 8)
EndFunc

Func _MultiCount($sBase)
	Local $hS = FileFindFirstFile($sBase & "*.q"), $n = 0
	If $hS = -1 Then Return 0
	While 1
		FileFindNextFile($hS)
		If @error Then ExitLoop
		$n += 1
	WEnd
	FileClose($hS)
	Return $n
EndFunc

Func _MultiCollect($sBase) ; read + delete all queue files, return sorted paths: [0] = count
	Local $aOut[64], $iN = 0, $hS, $hF, $sName, $sFile, $sData, $aLines, $i, $k, $lo, $hi, $mid, $r, $iNow = _MultiStamp()
	Local $aEmpty[1] = [0]
	$hS = FileFindFirstFile($sBase & "*.q")
	If $hS = -1 Then Return $aEmpty
	While 1
		$sName = FileFindNextFile($hS)
		If @error Then ExitLoop
		$sFile = @TempDir & "\" & $sName
		$hF = FileOpen($sFile, 128) ; UTF-8
		$sData = ""
		If $hF <> -1 Then
			$sData = FileRead($hF)
			FileClose($hF)
		EndIf
		FileDelete($sFile)
		$aLines = StringSplit(StringStripCR($sData), @LF, 2)
		If UBound($aLines) < 2 Then ContinueLoop
		If Number($aLines[0]) < $iNow - 60 Then ContinueLoop ; stale file from an old run
		For $i = 1 To UBound($aLines) - 1
			If $aLines[$i] = "" Then ContinueLoop
			If $iN >= UBound($aOut) Then ReDim $aOut[UBound($aOut) * 2]
			; binary insertion = natural name order
			$lo = 0
			$hi = $iN - 1
			While $lo <= $hi
				$mid = Int(($lo + $hi) / 2)
				$r = DllCall("shlwapi.dll", "int", "StrCmpLogicalW", "wstr", $aLines[$i], "wstr", $aOut[$mid])
				If @error Then ExitLoop
				If $r[0] < 0 Then
					$hi = $mid - 1
				Else
					$lo = $mid + 1
				EndIf
			WEnd
			For $k = $iN To $lo + 1 Step -1
				$aOut[$k] = $aOut[$k - 1]
			Next
			$aOut[$lo] = $aLines[$i]
			$iN += 1
		Next
	WEnd
	FileClose($hS)
	Local $aRes[$iN + 1]
	$aRes[0] = $iN
	For $i = 0 To $iN - 1
		$aRes[$i + 1] = $aOut[$i]
	Next
	Return $aRes
EndFunc

Func _MultiRun($sTemplate, $aPaths, $bAdmin = False)
	; replace %%1 with "file1" "file2" ... (split into several runs if the command line would get too long)
	Local $sWork = @WorkingDir, $i, $sList = "", $sItem, $iPos
	$sTemplate = StringReplace($sTemplate, '"%%1"', "%%1") ; "%%1" and %%1 mean the same
	$iPos = StringInStr($aPaths[1], "\", 0, -1)
	If $iPos >= 3 And FileExists(StringLeft($aPaths[1], $iPos)) Then $sWork = StringLeft($aPaths[1], $iPos)
	For $i = 1 To $aPaths[0]
		$sItem = $aPaths[$i]
		If StringRight($sItem, 1) = "\" Then $sItem &= "\" ; drive root E:\ must not escape the closing quote
		$sItem = '"' & $sItem & '"'
		If $sList <> "" And StringLen($sTemplate) + StringLen($sList) + StringLen($sItem) > 30000 Then
			_Launch(StringReplace($sTemplate, "%%1", $sList), $sWork, $bAdmin)
			$sList = ""
		EndIf
		If $sList <> "" Then $sList &= " "
		$sList &= $sItem
	Next
	If $sList <> "" Then _Launch(StringReplace($sTemplate, "%%1", $sList), $sWork, $bAdmin)
EndFunc

Func _MultiOpen($bAdmin = False)
	; $CmdLine: [1] = "multi_open", [2] = PortableApps.com values, [3] = hex command template, [4...] = paths + "."
	If $CmdLine[0] < 4 Then Return
	_PAEnvApplyHex($CmdLine[2])
	Local $sTemplate = BinaryToString(Binary("0x" & $CmdLine[3]), 4)
	If $sTemplate = "" Or Not StringInStr($sTemplate, "%%1") Then Return
	Local $sList = "", $sArg, $i
	For $i = 4 To $CmdLine[0]
		$sArg = $CmdLine[$i]
		If StringRight($sArg, 1) = "." Then $sArg = StringTrimRight($sArg, 1) ; remove the protective dot
		If $sArg <> "" Then $sList &= $sArg & @LF
	Next
	If $sList = "" Then Return
	_MultiQueueRun($sTemplate, $CmdLine[2], $sList, $bAdmin)
EndFunc

Func _MultiQueueRun($sTemplate, $sEnvHex, $sList, $bAdmin = False)
	Local $sTemplateHex = StringTrimLeft(StringToBinary($sTemplate, 4), 2)
	Local $sKey = _MultiHash($sEnvHex & "|" & $sTemplateHex)
	Local $sBase = @TempDir & "\FAP_multi_" & $sKey & "_"
	Local $sMine = $sBase & @AutoItPID
	Local $hFile, $aErr, $iLast, $iCount, $hQuiet, $hTotal, $aPaths

	; publish this process' path(s)
	$hFile = FileOpen($sMine & ".tmp", 2 + 128)
	If $hFile = -1 Then Return
	FileWrite($hFile, _MultiStamp() & @LF & $sList)
	FileClose($hFile)
	FileMove($sMine & ".tmp", $sMine & ".q", 1)

	; only the first process (mutex owner) collects the files and starts the command
	DllCall("kernel32.dll", "handle", "CreateMutexW", "ptr", 0, "bool", False, "wstr", "FAP_multi_" & $sKey)
	$aErr = DllCall("kernel32.dll", "dword", "GetLastError")
	If Not @error And $aErr[0] = 183 Then Return ; ERROR_ALREADY_EXISTS: another process is collecting

	While 1
		; wait until no new file has been published for 1500 ms (max 30 s)
		$iLast = -1
		$hQuiet = TimerInit()
		$hTotal = TimerInit()
		While TimerDiff($hTotal) < 30000
			$iCount = _MultiCount($sBase)
			If $iCount <> $iLast Then
				$iLast = $iCount
				$hQuiet = TimerInit()
			ElseIf TimerDiff($hQuiet) >= 1500 Then
				ExitLoop
			EndIf
			Sleep(50)
		WEnd
		$aPaths = _MultiCollect($sBase)
		If $aPaths[0] = 0 Then ExitLoop
		_MultiRun($sTemplate, $aPaths, $bAdmin)
	WEnd
EndFunc
#EndRegion Multi-file launcher (%%1)

#Region Background launcher (%V)
;=======================================================================================
; "background" = empty space of a folder window / the desktop (like "Open Terminal here").
; The command gets the current folder through %V, e.g.   "wt.exe" -d "%V"   or   cmd.exe /k cd /d "%V"
; Registry entry:  FAP.exe bg_open <PortableApps.com values> <hex command> "%V."   (the added dot keeps a drive root like C:\ from
; ending in \" which most programs read as an escaped quote). The launcher removes the dot again,
; starts the command in that folder and passes the path safely quoted (C:\ becomes "C:\\").
;=======================================================================================
Func _RegCommandBg($command, $bAdmin = False, $sArg = '"%V."')
	Local $sSelf = '"' & @ScriptFullPath & '"', $sMode = "bg_open"
	If Not @Compiled Then $sSelf = '"' & @AutoItExe & '" ' & $sSelf
	If $bAdmin Then $sMode = "bg_open_admin"
	Return $sSelf & " " & $sMode & " " & _PAEnvArg() & " " & StringTrimLeft(StringToBinary($command, 4), 2) & " " & $sArg
EndFunc

Func _BgOpen($bAdmin = False)
	; $CmdLine: [1] = "bg_open", [2] = PortableApps.com values, [3] = hex command template, [4...] = path + "."
	If $CmdLine[0] < 4 Then Return
	_PAEnvApplyHex($CmdLine[2])
	Local $sTemplate = BinaryToString(Binary("0x" & $CmdLine[3]), 4)
	Local $sPath = "", $sWork = @WorkingDir, $sQ, $i, $iP
	If $sTemplate = "" Then Return
	For $i = 4 To $CmdLine[0] ; join, in case the path was split at spaces
		If $sPath <> "" Then $sPath &= " "
		$sPath &= $CmdLine[$i]
	Next
	$sPath = StringReplace($sPath, '"', "")
	If StringRight($sPath, 1) = "." Then $sPath = StringTrimRight($sPath, 1) ; remove the protective dot
	If $sPath <> "" And FileExists($sPath) Then
		If StringInStr(FileGetAttrib($sPath), "D") Then
			$sWork = $sPath
		Else ; a file: work in its folder
			$iP = StringInStr($sPath, "\", 0, -1)
			If $iP > 2 Then $sWork = StringLeft($sPath, $iP)
		EndIf
	EndIf
	If $sPath = "" Then $sPath = $sWork
	; path as one quoted argument; a trailing \ is doubled so it cannot escape the closing quote
	$sQ = $sPath
	If StringRight($sQ, 1) = "\" Then $sQ &= "\"
	$sQ = '"' & $sQ & '"'
	; %V, %1 and %%1 all mean "this item", with or without quotes
	$sTemplate = StringReplace($sTemplate, '"%V"', "%V")
	$sTemplate = StringReplace($sTemplate, '"%%1"', "%V")
	$sTemplate = StringReplace($sTemplate, '"%1"', "%V")
	$sTemplate = StringReplace($sTemplate, "%%1", "%V")
	$sTemplate = StringReplace($sTemplate, "%1", "%V")
	_Launch(StringReplace($sTemplate, "%V", $sQ), $sWork, $bAdmin)
EndFunc

Func _PAEnvEncode()
	Local $i, $s = "", $v, $bAny = False
	For $i = 0 To UBound($aPAEnvNames) - 1
		$v = EnvGet($aPAEnvNames[$i])
		If $aPAEnvNames[$i] = "PortableApps.comLocaleglibc" And $v <> "" And Not _LanguageLocaleSupported($v) Then $v = $sLanguageCode
		If $v <> "" Then $bAny = True
		If $i > 0 Then $s &= "|"
		$s &= StringReplace($v, "|", " ")
	Next
	If Not $bAny Then Return ""
	Return StringTrimLeft(StringToBinary($s, 4), 2)
EndFunc

Func _PAEnvArg()
	If $sPAEnv = "" Then Return "-"
	Return $sPAEnv
EndFunc

Func _PAEnvApplyHex($sHex)
	If $sHex = "" Or $sHex = "-" Then Return
	Local $a = StringSplit(BinaryToString(Binary("0x" & $sHex), 4), "|", 2), $i
	If Not IsArray($a) Then Return
	For $i = 0 To UBound($a) - 1
		If $i >= UBound($aPAEnvNames) Or $a[$i] = "" Then ContinueLoop
		If $aPAEnvNames[$i] = "PortableApps.comLocaleglibc" And Not _LanguageLocaleSupported($a[$i]) Then
			EnvSet($aPAEnvNames[$i], "en_US")
		Else
			EnvSet($aPAEnvNames[$i], $a[$i])
		EndIf
	Next
EndFunc
#EndRegion Background launcher (%V)

#Region Theme (light / dark)
;=======================================================================================
; Theme: System / Light / Dark. Saved in Data\settings\profile.ini ([profile] theme=system|light|dark)
;=======================================================================================
Func _ThemeModeName()
	Switch $iThemeMode
		Case 1
			Return "light"
		Case 2
			Return "dark"
	EndSwitch
	Return "system"
EndFunc

Func _BGR($iRGB) ; swap RGB <-> BGR (COLORREF)
	Return BitOR(BitShift(BitAND($iRGB, 0xFF), -16), BitAND($iRGB, 0xFF00), BitShift(BitAND($iRGB, 0xFF0000), 16))
EndFunc

Func _ThemeLoad($sMode = "")
	Local $s = IniRead($settingsini, "settings", "theme", "system"), $aRet, $v, $i
	If $sMode <> "" Then $s = $sMode ; preview from the Settings window (saved with Done)
	Switch $s
		Case "light"
			$iThemeMode = 1
		Case "dark"
			$iThemeMode = 2
		Case Else
			$iThemeMode = 0
	EndSwitch
	; current system dialog colour (used for light mode)
	$aRet = DllCall("user32.dll", "int", "GetSysColor", "int", 15) ; COLOR_3DFACE
	If Not @error Then $iLightBg = _BGR($aRet[0])
	$fDark = ($iThemeMode = 2)
	If $iThemeMode = 0 Then
		$v = RegRead("HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize", "AppsUseLightTheme")
		If Not @error And $v = 0 Then $fDark = True
	EndIf
	If $fDark Then
		$iBgCol = 0x202020
		$iCtrlCol = 0x2B2B2B
		$iTextCol = 0xF0F0F0
	Else
		$iBgCol = $iLightBg
		$iCtrlCol = 0xFFFFFF
		$iTextCol = 0x000000
	EndIf
	For $i = 0 To UBound($aMutedLbl) - 1
		$aMutedLbl[$i][2] = 0xA0A0A0 ; muted label colour in dark mode
	Next
EndFunc

Func _ThemeEvent()
	Local $m = "system"
	Switch GUICtrlRead($stTheme)
		Case _LanguageText("Light")
			$m = "light"
		Case _LanguageText("Dark")
			$m = "dark"
	EndSwitch
	If $m = _ThemeModeName() Then Return
	_ThemeLoad($m) ; preview only, it is saved with Done
	_ThemeApply()
EndFunc

Func _OSBuildNumber()
	; real Windows build number (RtlGetVersion is not changed by compatibility settings, @OSBuild can be).
	; Windows 7 = 7600 / 7601, Windows 10 1809 = 17763, 1903 = 18362, Windows 11 = 22000+
	Static $iBuild = 0
	If $iBuild = 0 Then
		Local $tVI = DllStructCreate("dword Size;dword Major;dword Minor;dword Build;dword Platform;wchar CSD[128]")
		DllStructSetData($tVI, "Size", DllStructGetSize($tVI))
		Local $aRet = DllCall("ntdll.dll", "long", "RtlGetVersion", "struct*", $tVI)
		If Not @error And $aRet[0] = 0 Then $iBuild = DllStructGetData($tVI, "Build")
		If $iBuild = 0 Then $iBuild = Number(@OSBuild)
	EndIf
	Return $iBuild
EndFunc

Func _OSBuildAtLeast($iBuild)
	Return (_OSBuildNumber() >= $iBuild)
EndFunc

Func _ThemeClass($h)
	Local $tBuf = DllStructCreate("wchar[64]")
	Local $a = DllCall("user32.dll", "int", "GetClassNameW", "hwnd", $h, "struct*", $tBuf, "int", 64)
	If @error Or $a[0] = 0 Then Return ""
	Return DllStructGetData($tBuf, 1)
EndFunc

Func _ThemeSetWT($h, $sTheme)
	; $sTheme: "" = default visual style, "classic" = no visual style, otherwise a theme name
	If $sTheme = "" Then
		DllCall("uxtheme.dll", "long", "SetWindowTheme", "hwnd", $h, "ptr", 0, "ptr", 0)
	ElseIf $sTheme = "classic" Then
		DllCall("uxtheme.dll", "long", "SetWindowTheme", "hwnd", $h, "wstr", "", "wstr", "")
	Else
		DllCall("uxtheme.dll", "long", "SetWindowTheme", "hwnd", $h, "wstr", $sTheme, "ptr", 0)
	EndIf
EndFunc

Func _ThemeRoundEdit($h)
	If Not _OSBuildAtLeast(22000) Then Return
	Local $tRect = DllStructCreate("long Left;long Top;long Right;long Bottom")
	Local $aRect = DllCall("user32.dll", "bool", "GetWindowRect", "hwnd", $h, "struct*", $tRect)
	If @error Or Not $aRect[0] Then Return
	Local $iWidth = DllStructGetData($tRect, "Right") - DllStructGetData($tRect, "Left")
	Local $iHeight = DllStructGetData($tRect, "Bottom") - DllStructGetData($tRect, "Top")
	If $iWidth < 1 Or $iHeight < 1 Then Return
	Local $aRegion = DllCall("gdi32.dll", "handle", "CreateRoundRectRgn", "int", 0, "int", 0, _
			"int", $iWidth, "int", $iHeight, "int", 8, "int", 8)
	If @error Or Not $aRegion[0] Then Return
	Local $aSet = DllCall("user32.dll", "int", "SetWindowRgn", "hwnd", $h, "handle", $aRegion[0], "bool", True)
	If @error Or Not $aSet[0] Then DllCall("gdi32.dll", "bool", "DeleteObject", "handle", $aRegion[0])
EndFunc

Func _ThemeListView($hLV)
	Local $hHdr = _GUICtrlListView_GetHeader($hLV)
	If $hLV = $hsLV Then $hsHdr = $hHdr
	If $hLV = $hAssocLV Then $hAssocHdr = $hHdr
	If $hLV = $hGroupLV Then $hGroupHdr = $hHdr
	If $hLV = $hTypeLV Then $hTypeHdr = $hHdr
	If $fDarkApi Then DllCall("uxtheme.dll", "bool", 133, "hwnd", $hLV, "bool", $fDark) ; AllowDarkModeForWindow (Windows 10 1903+ only)
	If $fDark And $fDarkApi Then
		_ThemeSetWT($hLV, "DarkMode_Explorer")
	Else
		_ThemeSetWT($hLV, "")
	EndIf
	If $hHdr Then
		If $fDarkApi Then DllCall("uxtheme.dll", "bool", 133, "hwnd", $hHdr, "bool", $fDark)
		If $fDark And $fDarkApi Then
			_ThemeSetWT($hHdr, "DarkMode_ItemsView")
		Else
			_ThemeSetWT($hHdr, "ItemsView")
		EndIf
	EndIf
	DllCall("user32.dll", "lresult", "SendMessageW", "hwnd", $hLV, "uint", 0x1001, "wparam", 0, "lparam", _BGR($iCtrlCol)) ; LVM_SETBKCOLOR
	DllCall("user32.dll", "lresult", "SendMessageW", "hwnd", $hLV, "uint", 0x1026, "wparam", 0, "lparam", _BGR($iCtrlCol)) ; LVM_SETTEXTBKCOLOR
	DllCall("user32.dll", "lresult", "SendMessageW", "hwnd", $hLV, "uint", 0x1024, "wparam", 0, "lparam", _BGR($iTextCol)) ; LVM_SETTEXTCOLOR
	If $fDarkApi Then
		_ThemeNotify($hLV)
		If $hHdr Then _ThemeNotify($hHdr)
	EndIf
	If $hHdr Then DllCall("user32.dll", "bool", "InvalidateRect", "hwnd", $hHdr, "ptr", 0, "bool", True)
EndFunc

Func _ThemeFillRect($hDC, $iLeft, $iTop, $iRight, $iBottom, $iRGB)
	Local $tRC = DllStructCreate("long Left;long Top;long Right;long Bottom")
	DllStructSetData($tRC, "Left", $iLeft)
	DllStructSetData($tRC, "Top", $iTop)
	DllStructSetData($tRC, "Right", $iRight)
	DllStructSetData($tRC, "Bottom", $iBottom)
	Local $aBr = DllCall("gdi32.dll", "handle", "CreateSolidBrush", "dword", _BGR($iRGB))
	If @error Then Return
	DllCall("user32.dll", "int", "FillRect", "handle", $hDC, "struct*", $tRC, "handle", $aBr[0])
	DllCall("gdi32.dll", "bool", "DeleteObject", "handle", $aBr[0])
EndFunc

Func _ThemeDrawRoundRect($hDC, $iLeft, $iTop, $iRight, $iBottom, $iFill, $iBorder, $iRadius)
	If $fGDIP Then
		Local $hGraphics = _GDIPlus_GraphicsCreateFromHDC($hDC)
		If $hGraphics Then
			Local $iWidth = $iRight - $iLeft, $iHeight = $iBottom - $iTop
			Local $iRadiusSafe = $iRadius
			If $iRadiusSafe > $iWidth / 2 Then $iRadiusSafe = Int($iWidth / 2)
			If $iRadiusSafe > $iHeight / 2 Then $iRadiusSafe = Int($iHeight / 2)
			Local $iDiameter = $iRadiusSafe * 2
			Local $hPath = _GDIPlus_PathCreate(), $hBrush = _GDIPlus_BrushCreateSolid(BitOR(0xFF000000, $iFill))
			Local $hPen = _GDIPlus_PenCreate(BitOR(0xFF000000, $iBorder), 1)
			If $hPath And $hBrush And $hPen And $iDiameter > 0 Then
				_GDIPlus_GraphicsSetSmoothingMode($hGraphics, 2)
				_GDIPlus_PathAddArc($hPath, $iLeft, $iTop, $iDiameter, $iDiameter, 180, 90)
				_GDIPlus_PathAddArc($hPath, $iRight - $iDiameter, $iTop, $iDiameter, $iDiameter, 270, 90)
				_GDIPlus_PathAddArc($hPath, $iRight - $iDiameter, $iBottom - $iDiameter, $iDiameter, $iDiameter, 0, 90)
				_GDIPlus_PathAddArc($hPath, $iLeft, $iBottom - $iDiameter, $iDiameter, $iDiameter, 90, 90)
				_GDIPlus_PathCloseFigure($hPath)
				_GDIPlus_GraphicsFillPath($hGraphics, $hPath, $hBrush)
				_GDIPlus_GraphicsDrawPath($hGraphics, $hPath, $hPen)
				_GDIPlus_PenDispose($hPen)
				_GDIPlus_BrushDispose($hBrush)
				_GDIPlus_PathDispose($hPath)
				_GDIPlus_GraphicsDispose($hGraphics)
				Return
			EndIf
			If $hPen Then _GDIPlus_PenDispose($hPen)
			If $hBrush Then _GDIPlus_BrushDispose($hBrush)
			If $hPath Then _GDIPlus_PathDispose($hPath)
			_GDIPlus_GraphicsDispose($hGraphics)
		EndIf
	EndIf
	Local $aPen = DllCall("gdi32.dll", "handle", "CreatePen", "int", 0, "int", 1, "dword", _BGR($iBorder))
	Local $aBrush = DllCall("gdi32.dll", "handle", "CreateSolidBrush", "dword", _BGR($iFill))
	If @error Or Not $aPen[0] Or Not $aBrush[0] Then Return
	Local $aOldPen = DllCall("gdi32.dll", "handle", "SelectObject", "handle", $hDC, "handle", $aPen[0])
	Local $aOldBrush = DllCall("gdi32.dll", "handle", "SelectObject", "handle", $hDC, "handle", $aBrush[0])
	DllCall("gdi32.dll", "bool", "RoundRect", "handle", $hDC, "int", $iLeft, "int", $iTop, "int", $iRight, _
			"int", $iBottom, "int", $iRadius, "int", $iRadius)
	DllCall("gdi32.dll", "handle", "SelectObject", "handle", $hDC, "handle", $aOldPen[0])
	DllCall("gdi32.dll", "handle", "SelectObject", "handle", $hDC, "handle", $aOldBrush[0])
	DllCall("gdi32.dll", "bool", "DeleteObject", "handle", $aPen[0])
	DllCall("gdi32.dll", "bool", "DeleteObject", "handle", $aBrush[0])
EndFunc

Func _ThemeWindowText($hWnd)
	Local $tText = DllStructCreate("wchar[1024]")
	DllCall("user32.dll", "int", "GetWindowTextW", "hwnd", $hWnd, "ptr", DllStructGetPtr($tText), "int", 1024)
	Return DllStructGetData($tText, 1)
EndFunc

Func _ThemeDrawText($hDC, $sText, $tRect, $iColor, $iFlags)
	DllCall("gdi32.dll", "int", "SetBkMode", "handle", $hDC, "int", 1)
	DllCall("gdi32.dll", "dword", "SetTextColor", "handle", $hDC, "dword", _BGR($iColor))
	DllCall("user32.dll", "int", "DrawTextW", "handle", $hDC, "wstr", $sText, "int", -1, "struct*", $tRect, "uint", $iFlags)
EndFunc

Func _ThemeDrawCheckMark($hDC, $iLeft, $iTop, $iRight, $iBottom, $iColor, $bMixed)
	If $fGDIP Then
		Local $hGraphics = _GDIPlus_GraphicsCreateFromHDC($hDC)
		If $hGraphics Then
			Local $hPen = _GDIPlus_PenCreate(BitOR(0xFF000000, $iColor), 2)
			If $hPen Then
				_GDIPlus_GraphicsSetSmoothingMode($hGraphics, 2)
				If $bMixed Then
					_GDIPlus_GraphicsDrawLine($hGraphics, $iLeft + 3, Int(($iTop + $iBottom) / 2), $iRight - 3, Int(($iTop + $iBottom) / 2), $hPen)
				Else
					_GDIPlus_GraphicsDrawLine($hGraphics, $iLeft + 3, $iTop + 7, $iLeft + 6, $iBottom - 3, $hPen)
					_GDIPlus_GraphicsDrawLine($hGraphics, $iLeft + 6, $iBottom - 3, $iRight - 2, $iTop + 3, $hPen)
				EndIf
				_GDIPlus_PenDispose($hPen)
				_GDIPlus_GraphicsDispose($hGraphics)
				Return
			EndIf
			_GDIPlus_GraphicsDispose($hGraphics)
		EndIf
	EndIf
	Local $aPen = DllCall("gdi32.dll", "handle", "CreatePen", "int", 0, "int", 2, "dword", _BGR($iColor))
	If @error Or Not $aPen[0] Then Return
	Local $aOldPen = DllCall("gdi32.dll", "handle", "SelectObject", "handle", $hDC, "handle", $aPen[0])
	If $bMixed Then
		DllCall("gdi32.dll", "bool", "MoveToEx", "handle", $hDC, "int", $iLeft + 3, "int", Int(($iTop + $iBottom) / 2), "ptr", 0)
		DllCall("gdi32.dll", "bool", "LineTo", "handle", $hDC, "int", $iRight - 3, "int", Int(($iTop + $iBottom) / 2))
	Else
		DllCall("gdi32.dll", "bool", "MoveToEx", "handle", $hDC, "int", $iLeft + 3, "int", $iTop + 7, "ptr", 0)
		DllCall("gdi32.dll", "bool", "LineTo", "handle", $hDC, "int", $iLeft + 6, "int", $iBottom - 3)
		DllCall("gdi32.dll", "bool", "LineTo", "handle", $hDC, "int", $iRight - 2, "int", $iTop + 3)
	EndIf
	DllCall("gdi32.dll", "handle", "SelectObject", "handle", $hDC, "handle", $aOldPen[0])
	DllCall("gdi32.dll", "bool", "DeleteObject", "handle", $aPen[0])
EndFunc

Func _ThemeDrawChevron($hDC, $iLeft, $iTop, $iRight, $iBottom, $iColor)
	Local $iMidX = Int(($iLeft + $iRight) / 2), $iMidY = Int(($iTop + $iBottom) / 2)
	If $fGDIP Then
		Local $hGraphics = _GDIPlus_GraphicsCreateFromHDC($hDC)
		If $hGraphics Then
			Local $hPen = _GDIPlus_PenCreate(BitOR(0xFF000000, $iColor), 1.7)
			If $hPen Then
				_GDIPlus_GraphicsSetSmoothingMode($hGraphics, 2)
				_GDIPlus_GraphicsDrawLine($hGraphics, $iMidX - 4, $iMidY - 1, $iMidX, $iMidY + 3, $hPen)
				_GDIPlus_GraphicsDrawLine($hGraphics, $iMidX, $iMidY + 3, $iMidX + 4, $iMidY - 1, $hPen)
				_GDIPlus_PenDispose($hPen)
				_GDIPlus_GraphicsDispose($hGraphics)
				Return
			EndIf
			_GDIPlus_GraphicsDispose($hGraphics)
		EndIf
	EndIf
	DllCall("gdi32.dll", "bool", "MoveToEx", "handle", $hDC, "int", $iMidX - 4, "int", $iMidY - 1, "ptr", 0)
	DllCall("gdi32.dll", "bool", "LineTo", "handle", $hDC, "int", $iMidX, "int", $iMidY + 3)
	DllCall("gdi32.dll", "bool", "LineTo", "handle", $hDC, "int", $iMidX + 4, "int", $iMidY - 1)
EndFunc

Func _ThemeSelectControlFont($hDC, $hWnd)
	Local $aFont = DllCall("user32.dll", "lresult", "SendMessageW", "hwnd", $hWnd, "uint", 0x0031, "wparam", 0, "lparam", 0)
	If @error Or Not $aFont[0] Then Return 0
	Local $aOldFont = DllCall("gdi32.dll", "handle", "SelectObject", "handle", $hDC, "handle", $aFont[0])
	If @error Then Return 0
	Return $aOldFont[0]
EndFunc

Func _ThemeDrawButtonItem($hDC, $hItem, $tRect, $iState)
	Local $iLeft = DllStructGetData($tRect, "Left"), $iTop = DllStructGetData($tRect, "Top")
	Local $iRight = DllStructGetData($tRect, "Right"), $iBottom = DllStructGetData($tRect, "Bottom")
	Local $bDisabled = BitAND($iState, 0x4) <> 0, $bPressed = BitAND($iState, 0x1) <> 0
	Local $bHot = BitAND($iState, 0x40) <> 0, $iFill = 0xFFFFFF, $iBorder = 0xC8C8C8, $iText = $iTextCol
	If $fDark Then
		$iFill = 0x303030
		$iBorder = 0x555555
		If $bHot Then $iFill = 0x3A3A3A
		If $bPressed Then $iFill = 0x454545
	Else
		If $bHot Then $iFill = 0xF2F7FC
		If $bPressed Then $iFill = 0xE2ECF6
	EndIf
	If BitAND($iState, 0x20) Then $iBorder = 0x0078D4
	If $bDisabled Then $iText = 0x808080
	_ThemeDrawRoundRect($hDC, $iLeft + 1, $iTop + 1, $iRight - 1, $iBottom - 1, $iFill, $iBorder, 8)
	If BitAND($iState, 0x10) Then _
			_ThemeDrawRoundRect($hDC, $iLeft + 5, $iTop + 4, $iRight - 5, $iBottom - 4, $iFill, 0x0078D4, 6)
	Local $sText = _ThemeWindowText($hItem)
	Local $tText = DllStructCreate("long Left;long Top;long Right;long Bottom")
	DllStructSetData($tText, "Left", $iLeft + 8)
	DllStructSetData($tText, "Top", $iTop + 2)
	DllStructSetData($tText, "Right", $iRight - 8)
	DllStructSetData($tText, "Bottom", $iBottom - 2)
	Local $tMeasure = DllStructCreate("long Left;long Top;long Right;long Bottom")
	DllStructSetData($tMeasure, "Right", $iRight - $iLeft - 16)
	Local $aMeasure = DllCall("user32.dll", "int", "DrawTextW", "handle", $hDC, "wstr", $sText, "int", -1, "struct*", $tMeasure, "uint", 0xC10)
	If Not @error Then
		Local $iTextHeight = $aMeasure[0], $iAvailableHeight = $iBottom - $iTop - 4
		If $iTextHeight > 0 And $iTextHeight < $iAvailableHeight Then
			Local $iTextTop = $iTop + Int(($iBottom - $iTop - $iTextHeight) / 2)
			DllStructSetData($tText, "Top", $iTextTop)
			DllStructSetData($tText, "Bottom", $iTextTop + $iTextHeight)
		EndIf
	EndIf
	If $hItem = GUICtrlGetHandle($Button3) Then
		_ThemeDrawText($hDC, $sText, $tText, $iText, 0x8825) ; centered, single-line, end-ellipsized
	Else
		_ThemeDrawText($hDC, $sText, $tText, $iText, 0x811)
	EndIf
EndFunc

Func _ThemeDrawCheckItem($hDC, $hItem, $tRect, $iState)
	Local $iLeft = DllStructGetData($tRect, "Left"), $iTop = DllStructGetData($tRect, "Top")
	Local $iRight = DllStructGetData($tRect, "Right"), $iBottom = DllStructGetData($tRect, "Bottom")
	Local $iSize = 14, $iBoxLeft = $iLeft + 3, $iBoxTop = Int(($iTop + $iBottom - $iSize) / 2)
	Local $iCheck = 0, $aCheck, $iFill = $iCtrlCol, $iBorder = 0x888888, $iText = $iTextCol
	$aCheck = DllCall("user32.dll", "lresult", "SendMessageW", "hwnd", $hItem, "uint", 0x00F0, "wparam", 0, "lparam", 0) ; BM_GETCHECK
	If Not @error Then $iCheck = $aCheck[0]
	If $iCheck Then
		$iFill = 0x0078D4
		$iBorder = 0x0078D4
	EndIf
	If BitAND($iState, 0x4) Then $iText = 0x808080
	_ThemeFillRect($hDC, $iLeft, $iTop, $iRight, $iBottom, $iBgCol)
	_ThemeDrawRoundRect($hDC, $iBoxLeft, $iBoxTop, $iBoxLeft + $iSize, $iBoxTop + $iSize, $iFill, $iBorder, 4)
	If $iCheck Then _ThemeDrawCheckMark($hDC, $iBoxLeft, $iBoxTop, $iBoxLeft + $iSize, $iBoxTop + $iSize, 0xFFFFFF, $iCheck = 2)
	Local $tText = DllStructCreate("long Left;long Top;long Right;long Bottom")
	DllStructSetData($tText, "Left", $iBoxLeft + $iSize + 8)
	DllStructSetData($tText, "Top", $iTop)
	DllStructSetData($tText, "Right", $iRight - 3)
	DllStructSetData($tText, "Bottom", $iBottom)
	_ThemeDrawText($hDC, _ThemeWindowText($hItem), $tText, $iText, 0x8824)
EndFunc

Func _ThemeSubclassControl($hWnd, $id)
	If Not $hThemeProc Then
		$hThemeProc = DllCallbackRegister("_ThemeSubclassProc", "lresult", "hwnd;uint;wparam;lparam;uint_ptr;dword_ptr")
		If @error Then Return SetError(1, 0, False)
	EndIf
	Local $a = DllCall("comctl32.dll", "bool", "SetWindowSubclass", "hwnd", $hWnd, "ptr", DllCallbackGetPtr($hThemeProc), _
			"uint_ptr", $id, "dword_ptr", 0)
	If @error Or Not $a[0] Then Return SetError(2, 0, False)
	Return True
EndFunc

Func _ThemeSubclassProc($hWnd, $uMsg, $wParam, $lParam, $uIdSubclass, $dwRefData)
	#forceref $dwRefData
	If $uMsg = 0x000F Then ; WM_PAINT
		If IsObj($oCustomDraw) And $oCustomDraw.Exists(String($uIdSubclass)) Then
			Switch $oCustomDraw.Item(String($uIdSubclass))
				Case "button", "check"
					_ThemePaintButton($hWnd, $uIdSubclass)
				Case "combo"
					_ThemePaintCombo($hWnd)
			EndSwitch
		EndIf
		Return 0
	EndIf
	If $uMsg = 0x0014 Then Return 1 ; WM_ERASEBKGND
	If $uMsg = 0x0082 Then DllCall("comctl32.dll", "bool", "RemoveWindowSubclass", "hwnd", $hWnd, "ptr", DllCallbackGetPtr($hThemeProc), "uint_ptr", $uIdSubclass)
	Local $a = DllCall("comctl32.dll", "lresult", "DefSubclassProc", "hwnd", $hWnd, "uint", $uMsg, "wparam", $wParam, "lparam", $lParam)
	If @error Then Return 0
	Return $a[0]
EndFunc

Func _ThemePaintButton($hWnd, $id)
	Local $tPS = DllStructCreate("hwnd hdc;bool fErase;long Left;long Top;long Right;long Bottom;bool fRestore;bool fIncUpdate;byte Reserved[32]")
	Local $aBegin = DllCall("user32.dll", "handle", "BeginPaint", "hwnd", $hWnd, "struct*", $tPS)
	If @error Or Not $aBegin[0] Then Return
	Local $hDC = $aBegin[0], $tRect = DllStructCreate("long Left;long Top;long Right;long Bottom")
	DllCall("user32.dll", "bool", "GetClientRect", "hwnd", $hWnd, "struct*", $tRect)
	Local $sKind = $oCustomDraw.Item(String($id)), $aState, $iState = 0, $aStyle, $aEnabled, $aFocus, $hFont, $aFont, $aOldFont
	$aState = DllCall("user32.dll", "lresult", "SendMessageW", "hwnd", $hWnd, "uint", 0x00F2, "wparam", 0, "lparam", 0) ; BM_GETSTATE
	If Not @error Then
		If BitAND($aState[0], 0x4) Then $iState = BitOR($iState, 0x1) ; pressed
		If BitAND($aState[0], 0x200) Then $iState = BitOR($iState, 0x40) ; hot
	EndIf
	$aEnabled = DllCall("user32.dll", "bool", "IsWindowEnabled", "hwnd", $hWnd)
	If @error Or Not $aEnabled[0] Then $iState = BitOR($iState, 0x4)
	$aFocus = DllCall("user32.dll", "hwnd", "GetFocus")
	If Not @error And $aFocus[0] = $hWnd Then $iState = BitOR($iState, 0x10)
	If $sKind = "button" Then
		$aStyle = DllCall("user32.dll", "long", "GetWindowLongW", "hwnd", $hWnd, "int", -16)
		If Not @error And BitAND($aStyle[0], 0xF) = 1 Then $iState = BitOR($iState, 0x20) ; default button
	EndIf
	$aFont = DllCall("user32.dll", "lresult", "SendMessageW", "hwnd", $hWnd, "uint", 0x0031, "wparam", 0, "lparam", 0) ; WM_GETFONT
	If Not @error And $aFont[0] Then
		$hFont = $aFont[0]
		$aOldFont = DllCall("gdi32.dll", "handle", "SelectObject", "handle", $hDC, "handle", $hFont)
	EndIf
	If $sKind = "button" Then
		_ThemeDrawButtonItem($hDC, $hWnd, $tRect, $iState)
	Else
		_ThemeDrawCheckItem($hDC, $hWnd, $tRect, $iState)
	EndIf
	If IsArray($aOldFont) Then DllCall("gdi32.dll", "handle", "SelectObject", "handle", $hDC, "handle", $aOldFont[0])
	DllCall("user32.dll", "bool", "EndPaint", "hwnd", $hWnd, "struct*", $tPS)
EndFunc

Func _ThemeDrawComboItem($hDC, $hItem, $iItem, $tRect, $iState)
	Local $sText = "", $tBuf = DllStructCreate("wchar[1024]"), $hOldFont
	If $iItem < 0 Then
		Local $aSel = DllCall("user32.dll", "lresult", "SendMessageW", "hwnd", $hItem, "uint", 0x0147, "wparam", 0, "lparam", 0) ; CB_GETCURSEL
		If Not @error Then $iItem = $aSel[0]
	EndIf
	If $iItem >= 0 Then
		DllCall("user32.dll", "lresult", "SendMessageW", "hwnd", $hItem, "uint", 0x0148, "wparam", $iItem, "ptr", DllStructGetPtr($tBuf)) ; CB_GETLBTEXT
		$sText = DllStructGetData($tBuf, 1)
	EndIf
	Local $iFill = $iCtrlCol, $iText = $iTextCol
	If BitAND($iState, 0x1) Then
		If $fDark Then
			$iFill = 0x3A3A3A
		Else
			$iFill = 0xDCEBFA
		EndIf
	EndIf
	If BitAND($iState, 0x4) Then $iText = 0x808080
	_ThemeFillRect($hDC, DllStructGetData($tRect, "Left"), DllStructGetData($tRect, "Top"), _
			DllStructGetData($tRect, "Right"), DllStructGetData($tRect, "Bottom"), $iFill)
	Local $tText = DllStructCreate("long Left;long Top;long Right;long Bottom")
	DllStructSetData($tText, "Left", DllStructGetData($tRect, "Left") + 8)
	DllStructSetData($tText, "Top", DllStructGetData($tRect, "Top"))
	DllStructSetData($tText, "Right", DllStructGetData($tRect, "Right") - 4)
	DllStructSetData($tText, "Bottom", DllStructGetData($tRect, "Bottom"))
	$hOldFont = _ThemeSelectControlFont($hDC, $hItem)
	_ThemeDrawText($hDC, $sText, $tText, $iText, 0x8824)
	If $hOldFont Then DllCall("gdi32.dll", "handle", "SelectObject", "handle", $hDC, "handle", $hOldFont)
EndFunc

Func _ThemePaintCombo($hWnd)
	Local $tPS = DllStructCreate("hwnd hdc;bool fErase;long Left;long Top;long Right;long Bottom;bool fRestore;bool fIncUpdate;byte Reserved[32]")
	Local $aBegin = DllCall("user32.dll", "handle", "BeginPaint", "hwnd", $hWnd, "struct*", $tPS)
	If @error Or Not $aBegin[0] Then Return
	Local $hDC = $aBegin[0], $tRect = DllStructCreate("long Left;long Top;long Right;long Bottom")
	DllCall("user32.dll", "bool", "GetClientRect", "hwnd", $hWnd, "struct*", $tRect)
	Local $iLeft = DllStructGetData($tRect, "Left"), $iTop = DllStructGetData($tRect, "Top")
	Local $iRight = DllStructGetData($tRect, "Right"), $iBottom = DllStructGetData($tRect, "Bottom")
	Local $iArrow = 22, $iBorder = 0x888888, $iText = $iTextCol, $sText = "", $aSel, $tBuf = DllStructCreate("wchar[1024]")
	Local $hOldFont = _ThemeSelectControlFont($hDC, $hWnd)
	Local $aEnabled = DllCall("user32.dll", "bool", "IsWindowEnabled", "hwnd", $hWnd)
	If $fDark Then $iBorder = 0x555555
	If @error Or Not $aEnabled[0] Then $iText = 0x808080
	_ThemeFillRect($hDC, $iLeft, $iTop, $iRight, $iBottom, $iCtrlCol)
	_ThemeDrawRoundRect($hDC, $iLeft, $iTop, $iRight, $iBottom, $iCtrlCol, $iBorder, 5)
	$aSel = DllCall("user32.dll", "lresult", "SendMessageW", "hwnd", $hWnd, "uint", 0x0147, "wparam", 0, "lparam", 0) ; CB_GETCURSEL
	If Not @error And $aSel[0] >= 0 Then
		DllCall("user32.dll", "lresult", "SendMessageW", "hwnd", $hWnd, "uint", 0x0148, "wparam", $aSel[0], "ptr", DllStructGetPtr($tBuf)) ; CB_GETLBTEXT
		$sText = DllStructGetData($tBuf, 1)
	EndIf
	Local $tText = DllStructCreate("long Left;long Top;long Right;long Bottom")
	DllStructSetData($tText, "Left", $iLeft + 7)
	DllStructSetData($tText, "Top", $iTop + 1)
	DllStructSetData($tText, "Right", $iRight - $iArrow)
	DllStructSetData($tText, "Bottom", $iBottom - 1)
	_ThemeDrawText($hDC, $sText, $tText, $iText, 0x8824)
	_ThemeFillRect($hDC, $iRight - $iArrow, $iTop + 5, $iRight - $iArrow + 1, $iBottom - 5, $iBorder)
	DllStructSetData($tText, "Left", $iRight - $iArrow)
	DllStructSetData($tText, "Right", $iRight)
	_ThemeDrawChevron($hDC, $iRight - $iArrow, $iTop, $iRight, $iBottom, $iText)
	If $hOldFont Then DllCall("gdi32.dll", "handle", "SelectObject", "handle", $hDC, "handle", $hOldFont)
	DllCall("user32.dll", "bool", "EndPaint", "hwnd", $hWnd, "struct*", $tPS)
EndFunc

Func _MY_WM_DRAWITEM($hWnd, $Msg, $wParam, $lParam)
	#forceref $hWnd, $Msg, $wParam
	If Not IsObj($oCustomDraw) Or $lParam = 0 Then Return $GUI_RUNDEFMSG
	Local $tDI = DllStructCreate("uint CtlType;uint CtlID;int ItemID;uint ItemAction;uint ItemState;hwnd ItemHandle;handle hDC;long Left;long Top;long Right;long Bottom;uint_ptr ItemData", $lParam)
	Local $sKey = String(DllStructGetData($tDI, "CtlID"))
	If Not $oCustomDraw.Exists($sKey) Then Return $GUI_RUNDEFMSG
	Local $sKind = $oCustomDraw.Item($sKey), $hItem = DllStructGetData($tDI, "ItemHandle")
	Local $hDC = DllStructGetData($tDI, "hDC"), $iState = DllStructGetData($tDI, "ItemState")
	Local $tRect = DllStructCreate("long Left;long Top;long Right;long Bottom")
	DllStructSetData($tRect, "Left", DllStructGetData($tDI, "Left"))
	DllStructSetData($tRect, "Top", DllStructGetData($tDI, "Top"))
	DllStructSetData($tRect, "Right", DllStructGetData($tDI, "Right"))
	DllStructSetData($tRect, "Bottom", DllStructGetData($tDI, "Bottom"))
	Switch $sKind
		Case "button"
			_ThemeDrawButtonItem($hDC, $hItem, $tRect, $iState)
		Case "check"
			_ThemeDrawCheckItem($hDC, $hItem, $tRect, $iState)
		Case "combo"
			_ThemeDrawComboItem($hDC, $hItem, DllStructGetData($tDI, "ItemID"), $tRect, $iState)
	EndSwitch
	Return 1
EndFunc

Func _ThemeHeaderDraw($hHdr, $lParam)
	; Dark theme: the themed list view header keeps dark text on the dark background, so every header item is painted here.
	; (the header sends NM_CUSTOMDRAW, the list view forwards it to its parent window, see _MY_WM_NOTIFY)
	Local $tCD
	If @AutoItX64 Then ; NMHDR is padded to 24 bytes in the 64 bit structure
		$tCD = DllStructCreate("hwnd hWndFrom;uint_ptr IDFrom;int Code;int Pad;dword DrawStage;handle hdc;long Left;long Top;long Right;long Bottom;dword_ptr ItemSpec;uint ItemState;lparam ItemParam", $lParam)
	Else
		$tCD = DllStructCreate("hwnd hWndFrom;uint_ptr IDFrom;int Code;dword DrawStage;handle hdc;long Left;long Top;long Right;long Bottom;dword_ptr ItemSpec;uint ItemState;lparam ItemParam", $lParam)
	EndIf
	Local $iStage = DllStructGetData($tCD, "DrawStage")
	If $iStage = 1 Then Return 0x20 ; CDDS_PREPAINT -> CDRF_NOTIFYITEMDRAW
	If $iStage <> 0x10001 Then Return 0 ; only CDDS_ITEMPREPAINT
	Local $hDC = DllStructGetData($tCD, "hdc"), $iItem = DllStructGetData($tCD, "ItemSpec")
	Local $iL = DllStructGetData($tCD, "Left"), $iT = DllStructGetData($tCD, "Top"), $iR = DllStructGetData($tCD, "Right"), $iB = DllStructGetData($tCD, "Bottom")
	_ThemeFillRect($hDC, $iL, $iT, $iR, $iB, 0x333333) ; header background
	_ThemeFillRect($hDC, $iR - 1, $iT + 4, $iR, $iB - 4, 0x5A5A5A) ; separator
	; text of the header item (HDM_GETITEMW)
	Local $tBuf = DllStructCreate("wchar[128]")
	Local $tHDI = DllStructCreate("uint mask;int cxy;ptr pszText;handle hbm;int cchTextMax;int fmt;lparam lParam;int iImage;int iOrder;uint type;ptr pvFilter;uint state")
	DllStructSetData($tHDI, "mask", 0x2) ; HDI_TEXT
	DllStructSetData($tHDI, "pszText", DllStructGetPtr($tBuf))
	DllStructSetData($tHDI, "cchTextMax", 128)
	DllCall("user32.dll", "lresult", "SendMessageW", "hwnd", $hHdr, "uint", 0x120B, "wparam", $iItem, "struct*", $tHDI)
	Local $tTR = DllStructCreate("long Left;long Top;long Right;long Bottom")
	DllStructSetData($tTR, "Left", $iL + 8)
	DllStructSetData($tTR, "Top", $iT)
	DllStructSetData($tTR, "Right", $iR - 6)
	DllStructSetData($tTR, "Bottom", $iB)
	DllCall("gdi32.dll", "int", "SetBkMode", "handle", $hDC, "int", 1) ; TRANSPARENT
	DllCall("gdi32.dll", "dword", "SetTextColor", "handle", $hDC, "dword", _BGR($iTextCol))
	DllCall("user32.dll", "int", "DrawTextW", "handle", $hDC, "wstr", DllStructGetData($tBuf, 1), "int", -1, "struct*", $tTR, "uint", 0x8824) ; DT_LEFT | DT_VCENTER | DT_SINGLELINE | DT_NOPREFIX | DT_END_ELLIPSIS
	Return 4 ; CDRF_SKIPDEFAULT
EndFunc

Func _ThemeAppMode()
	; dark / light popup and tray menus and the base of the dark controls (uxtheme ordinals: 135 = SetPreferredAppMode,
	; 104 = RefreshImmersiveColorPolicyState, 136 = FlushMenuThemes).  These ordinals only exist as such in Windows 10
	; 1903 (build 18362) and newer.  On older Windows the same ordinals are other functions, calling them crashes the
	; program (APPCRASH), so they are skipped there ($fDarkApi).
	If Not $fDarkApi Then Return
	If $fDark Then
		DllCall("uxtheme.dll", "int", 135, "int", 2) ; ForceDark
	Else
		DllCall("uxtheme.dll", "int", 135, "int", 3) ; ForceLight
	EndIf
	DllCall("uxtheme.dll", "none", 104)
	DllCall("uxtheme.dll", "none", 136)
EndFunc

Func _ThemeNotify($h)
	; Windows 11 keeps the theme data of a control until it gets WM_THEMECHANGED: without it buttons, input boxes etc.
	; keep the old (light / dark) look until the program is restarted
	DllCall("user32.dll", "lresult", "SendMessageW", "hwnd", $h, "uint", 0x031A, "wparam", 0, "lparam", 0) ; WM_THEMECHANGED
EndFunc

Func _ThemeSecondPass()
	; some controls only take the new look at the second try (Windows 11)
	AdlibUnRegister("_ThemeSecondPass")
	If $fExiting Then Return
	$fThemeSecond = True
	_ThemeApply()
	$fThemeSecond = False
EndFunc

Func _ThemeApply($hOnly = 0)
	; $hOnly = 0: all main GUIs (+ tray/menus, SendTo list, icons); otherwise only the given GUI (e.g. a dialog)
	Local $aTargets[10] = [$nGUI, $aGUI, $tGUI, $sGUI, $stGUI, $rdGUI, $eGUI, $gmGUI, $geGUI, $teGUI], $iCount = 10
	Local $sBtn = "", $sEdit = "", $sList = "", $sClassic = ""
	Local $id, $iMax, $h, $sClass, $iStyle, $iType, $j, $aRet, $bMuted, $iBk, $iVal = 0, $hHdr, $sKey, $sDrawKind
	If Not $fGDIP Then $fGDIP = _GDIPlus_Startup()
	If Not IsObj($oCustomDraw) Then $oCustomDraw = ObjCreate("Scripting.Dictionary")
	If $hOnly Then
		$aTargets[0] = $hOnly
		$iCount = 1
	EndIf
	If $fDark Then
		If $fDarkApi Then ; dark visual styles only exist in Windows 10 1903 and newer
			$sBtn = "DarkMode_Explorer"
			$sEdit = "DarkMode_CFD"
			$sList = "DarkMode_Explorer"
		Else
			$sBtn = "classic"
			$sEdit = "classic"
			$sList = "classic"
		EndIf
		$sClassic = "classic" ; check boxes / group boxes: no visual style, so their text colour can be set
		$iVal = 1
	EndIf

	If Not $hOnly Then _ThemeAppMode()

	; window background + title bar
	For $j = 0 To $iCount - 1
		GUISetBkColor($iBgCol, $aTargets[$j])
		If $fDarkApi Then DllCall("uxtheme.dll", "bool", 133, "hwnd", $aTargets[$j], "bool", $fDark) ; AllowDarkModeForWindow
		If $fDwmDark Then ; dark title bar attributes exist since Windows 10 1809
			DllCall("dwmapi.dll", "long", "DwmSetWindowAttribute", "hwnd", $aTargets[$j], "dword", 20, "int*", $iVal, "dword", 4)
			DllCall("dwmapi.dll", "long", "DwmSetWindowAttribute", "hwnd", $aTargets[$j], "dword", 19, "int*", $iVal, "dword", 4)
			DllCall("user32.dll", "bool", "SetWindowPos", "hwnd", $aTargets[$j], "hwnd", 0, "int", 0, "int", 0, "int", 0, "int", 0, "uint", 0x37) ; SWP_FRAMECHANGED: the title bar takes the new look
		EndIf
		If $fDarkApi Then _ThemeNotify($aTargets[$j])
	Next

	; controls
	$iMax = GUICtrlCreateDummy()
	GUICtrlDelete($iMax)
	For $id = 3 To $iMax
		$h = GUICtrlGetHandle($id)
		If Not $h Then ContinueLoop
		If $hOnly Then
			$aRet = DllCall("user32.dll", "hwnd", "GetAncestor", "hwnd", $h, "uint", 2) ; GA_ROOT
			If @error Or $aRet[0] <> $hOnly Then ContinueLoop
		EndIf
		$sClass = _ThemeClass($h)
		If $sClass = "" Then ContinueLoop
		$aRet = DllCall("user32.dll", "long", "GetWindowLongW", "hwnd", $h, "int", -16) ; GWL_STYLE
		If @error Then ContinueLoop
		$iStyle = $aRet[0]
		If $fDarkApi Then DllCall("uxtheme.dll", "bool", 133, "hwnd", $h, "bool", $fDark) ; AllowDarkModeForWindow (before its theme is set)
		Switch $sClass
			Case "Button"
				$iType = BitAND($iStyle, 0xF)
				$sKey = String($id)
				$sDrawKind = ""
				If $oCustomDraw.Exists($sKey) Then $sDrawKind = $oCustomDraw.Item($sKey)
				If $sDrawKind = "" Then
					Switch $iType
						Case 0, 1
							$sDrawKind = "button"
						Case 2, 3, 4, 5, 6, 9
							$sDrawKind = "check"
					EndSwitch
					If $sDrawKind <> "" Then
						If _ThemeSubclassControl($h, $id) Then
							$oCustomDraw.Add($sKey, $sDrawKind)
						Else
							$sDrawKind = ""
						EndIf
					EndIf
				EndIf
				If $sDrawKind <> "" Then
					_ThemeSetWT($h, "classic")
					If $sDrawKind = "check" Then GUICtrlSetColor($id, $iTextCol)
				ElseIf $iType = 7 Then ; group box
					_ThemeSetWT($h, $sClassic)
					GUICtrlSetColor($id, $iTextCol)
				EndIf
			Case "Edit", "ComboBox"
				If $sClass = "ComboBox" Then
					$sKey = String($id)
					If Not $oCustomDraw.Exists($sKey) Then
						If _ThemeSubclassControl($h, $id) Then
							$oCustomDraw.Add($sKey, "combo")
							_WinAPI_SetWindowLong($h, -16, BitOR($iStyle, 0x210)) ; CBS_OWNERDRAWFIXED | CBS_HASSTRINGS
							DllCall("user32.dll", "bool", "SetWindowPos", "hwnd", $h, "hwnd", 0, "int", 0, "int", 0, _
									"int", 0, "int", 0, "uint", 0x37)
						EndIf
					EndIf
				EndIf
				_ThemeSetWT($h, $sEdit)
				$iBk = $iCtrlCol
				If Not $fDark And BitAND($iStyle, 0x800) Then $iBk = $iLightBg ; read-only edit keeps its grey
				GUICtrlSetBkColor($id, $iBk)
				GUICtrlSetColor($id, $iTextCol)
				If $sClass = "Edit" Then _ThemeRoundEdit($h)
			Case "ListBox"
				_ThemeSetWT($h, $sList)
				GUICtrlSetBkColor($id, $iCtrlCol)
				GUICtrlSetColor($id, $iTextCol)
			Case "msctls_updown32"
				_ThemeSetWT($h, $sBtn)
			Case "Static"
				$iType = BitAND($iStyle, 0x1F)
				If $iType <= 2 Then ; text labels only (skip icons, bitmaps and frames)
					$bMuted = False
					For $j = 0 To UBound($aMutedLbl) - 1
						If $aMutedLbl[$j][0] = $id Then $bMuted = True
					Next
					If Not $bMuted Then GUICtrlSetColor($id, $iTextCol)
				EndIf
		EndSwitch
		If $fDarkApi Then _ThemeNotify($h) ; the control reloads its theme
	Next

	If Not $hOnly Then
		; muted labels
		For $j = 0 To UBound($aMutedLbl) - 1
			If $fDark Then
				GUICtrlSetColor($aMutedLbl[$j][0], $aMutedLbl[$j][2])
			Else
				GUICtrlSetColor($aMutedLbl[$j][0], $aMutedLbl[$j][1])
			EndIf
		Next
		; list views (not AutoIt controls): SendTo list, association list
		_ThemeListView($hsLV)
		_ThemeListView($hAssocLV)
		_ThemeListView($hGroupLV)
		_ThemeListView($hTypeLV)
		; profile action icons in the matching colour (black on light, white on dark)
		_ProfileIconsReload()
	EndIf

	; repaint (RDW_INVALIDATE | RDW_ERASE | RDW_FRAME | RDW_ALLCHILDREN | RDW_UPDATENOW)
	For $j = 0 To $iCount - 1
		DllCall("user32.dll", "bool", "RedrawWindow", "hwnd", $aTargets[$j], "ptr", 0, "ptr", 0, "uint", 0x585)
	Next
	If Not $hOnly And Not $fThemeSecond And $fDarkApi And _OSBuildAtLeast(22000) Then AdlibRegister("_ThemeSecondPass", 300) ; Windows 11: once more shortly after
EndFunc
#EndRegion Theme (light / dark)

#Region Settings (Data\settings\settings.ini)
;=======================================================================================
; Settings window (gear icon).  Saved in Data\settings\settings.ini, section [settings]:
;     theme=system | light | dark
;     addassociationonstart=true / false     add the associations when FAP starts (without command line arguments)
;     removeonexit=true / false              remove the associations when FAP is closed
;     checkupdateonstartup=true / false      look for a new version in the background when FAP starts
;     startminimized=true / false            true = start minimized to the tray, false = show the main window
;     closetotray=true / false               true = the close button (X) minimizes to the tray
; (true, 1, yes, on = on;  false, 0, blank = off).  Only the splash setting is in <exe name>.ini next to the exe
; (DisableSplash=true).  profile.ini only keeps profile data ([profile] active=<last profile>).
;=======================================================================================
Func _SettingGet($sKey, $bDefault)
	Local $s = IniRead($settingsini, "settings", $sKey, "__none__")
	If $s = "__none__" Then Return $bDefault
	$s = StringLower(StringStripWS($s, 8))
	Return ($s = "true" Or $s = "1" Or $s = "yes" Or $s = "on")
EndFunc

Func _SettingSet($sKey, $bOn)
	If $bOn Then
		IniWrite($settingsini, "settings", $sKey, "true")
	Else
		IniWrite($settingsini, "settings", $sKey, "false")
	EndIf
EndFunc

Func _LanguageInitialize()
	If @Compiled Then
		$languageDir = @ScriptDir & "\App\Languages"
	Else
		FileChangeDir(@ScriptDir)
		$languageDir = @ScriptDir & "\Languages"
	EndIf
	If StringLower(StringRight(@ScriptDir, 4)) = "\app" Then $languageDir = @ScriptDir & "\Languages"
	Local $sEmbeddedDir = @TempDir & "\FileAssociatorPortable"
	If Not FileExists($sEmbeddedDir) Then DirCreate($sEmbeddedDir)
	$sEmbeddedLanguageFile = $sEmbeddedDir & "\en_US.ini"
	If Not FileInstall("Languages\en_US.ini", $sEmbeddedLanguageFile, 1) Then _
			_LanguageMsgBox(48, "Language", "Could not extract the built-in en_US.ini language file.")
	$oLanguageControlSources = ObjCreate("Scripting.Dictionary")
	$oLanguageWindowSources = ObjCreate("Scripting.Dictionary")
	If Not IsObj($oLanguageControlSources) Or Not IsObj($oLanguageWindowSources) Then
		_LanguageMsgBox(48, "Language", "The language system could not initialize. English text will be used.")
		$oLanguageStrings = 0
		Return False
	EndIf
	_LanguageEnumerate()
	Local $sPlatformLocale = EnvGet("PortableApps.comLocaleglibc")
	$fPortableAppsLocale = ($sPlatformLocale <> "")
	If _LanguageLocaleSupported($sPlatformLocale) Then $sLanguageCode = $sPlatformLocale
	If Not _LanguageLoad($sLanguageCode) Then
		Local $sRequested = $sLanguageCode
		If Not _LanguageLoad("en_US") Then
			$sLanguageCode = "en_US"
			$sLanguageName = "English (United States)"
			$oLanguageStrings = ObjCreate("Scripting.Dictionary")
			_LanguageMsgBox(48, "Language", "The selected language and the built-in en_US.ini file could not be loaded. English source text will be used.")
		Else
			_LanguageMsgBox(48, "Language", "Could not load language '" & $sRequested & "'. English (United States) is being used.")
		EndIf
	EndIf
	_LanguageSyncPortableAppsLocale()
	Return True
EndFunc

Func _LanguageLocaleSupported($sCode)
	Return StringInStr($sSupportedLocaleGlibc, "|" & $sCode & "|", 1) > 0
EndFunc

Func _LanguageCodeValid($sCode)
	Return StringRegExp($sCode, "^[A-Za-z]{2,3}([_-][A-Za-z0-9]{2,8})*(@[A-Za-z0-9_-]+)?$") = 1
EndFunc

Func _LanguageFilePath($sCode)
	If $sCode = "en_US" Then Return $sEmbeddedLanguageFile
	Return $languageDir & "\" & $sCode & ".ini"
EndFunc

Func _LanguageEnumerate()
	$iLanguageCount = 1
	ReDim $aLanguageCodes[1]
	$aLanguageCodes[0] = "en_US"
	If Not FileExists($languageDir) Then Return True
	Local $hSearch = FileFindFirstFile($languageDir & "\*.ini")
	If $hSearch = -1 Then Return True
	While 1
		Local $sFile = FileFindNextFile($hSearch)
		If @error Then ExitLoop
		Local $sCode = StringTrimRight($sFile, 4)
		Local $sAttributes = FileGetAttrib($languageDir & "\" & $sFile)
		If @error Then ContinueLoop
		If $sCode <> "en_US" And _LanguageCodeValid($sCode) And Not StringInStr($sAttributes, "D") Then
			ReDim $aLanguageCodes[$iLanguageCount + 1]
			$aLanguageCodes[$iLanguageCount] = $sCode
			$iLanguageCount += 1
		EndIf
	WEnd
	FileClose($hSearch)
	Return True
EndFunc

Func _LanguageLoad($sCode)
	If Not _LanguageCodeValid($sCode) Then Return SetError(1, 0, False)
	Local $sFile = _LanguageFilePath($sCode)
	If Not FileExists($sFile) Then Return SetError(2, 0, False)
	Local $oStrings = _LanguageReadSection($sFile, "Strings")
	If @error Or Not IsObj($oStrings) Then Return SetError(3, 0, False)
	Local $oLanguage = _LanguageReadSection($sFile, "Language")
	$oLanguageStrings = $oStrings
	$sLanguageCode = $sCode
	$sLanguageName = $sCode
	If IsObj($oLanguage) And $oLanguage.Exists("Name") Then $sLanguageName = $oLanguage.Item("Name")
	Return True
EndFunc

Func _LanguageReadSection($sFile, $sSection)
	; Detect BOM-less UTF-8/UTF-16 packs as well as explicitly marked Unicode files.
	Local $hFile = FileOpen($sFile, BitOR($FO_READ, $FO_FULLFILE_DETECT))
	If $hFile = -1 Then Return SetError(1, 0, 0)
	Local $sContents = FileRead($hFile)
	Local $iReadError = @error
	FileClose($hFile)
	If $iReadError Then Return SetError(2, 0, 0)
	If StringLeft($sContents, 1) = ChrW(0xFEFF) Then $sContents = StringTrimLeft($sContents, 1)
	$sContents = StringReplace(StringReplace($sContents, @CRLF, @LF), @CR, @LF)

	Local $oValues = ObjCreate("Scripting.Dictionary")
	If Not IsObj($oValues) Then Return SetError(3, 0, 0)
	Local $bInSection = False, $iEquals, $sLine, $sKey, $aLines = StringSplit($sContents, @LF, 2)
	For $i = 0 To UBound($aLines) - 1
		$sLine = StringStripWS($aLines[$i], 3)
		If $sLine = "" Or StringLeft($sLine, 1) = ";" Or StringLeft($sLine, 1) = "#" Then ContinueLoop
		If StringLeft($sLine, 1) = "[" And StringRight($sLine, 1) = "]" Then
			$bInSection = (StringLower(StringStripWS(StringTrimRight(StringTrimLeft($sLine, 1), 1), 3)) = StringLower($sSection))
			ContinueLoop
		EndIf
		If Not $bInSection Then ContinueLoop
		$iEquals = StringInStr($sLine, "=")
		If $iEquals < 2 Then ContinueLoop
		$sKey = StringStripWS(StringLeft($sLine, $iEquals - 1), 3)
		If $sKey = "" Then ContinueLoop
		$oValues.Item($sKey) = StringStripWS(StringTrimLeft($sLine, $iEquals), 3)
	Next
	If $oValues.Count = 0 Then Return SetError(4, 0, 0)
	Return $oValues
EndFunc

Func _LanguageReadValue($sFile, $sSection, $sKey, $sDefault = "")
	Local $oValues = _LanguageReadSection($sFile, $sSection)
	If @error Or Not IsObj($oValues) Then Return $sDefault
	If $oValues.Exists($sKey) Then Return $oValues.Item($sKey)
	Return $sDefault
EndFunc

Func _LanguageText($sEnglish)
	If IsObj($oLanguageStrings) Then
		Local $sKey = $sEnglish
		If Not $oLanguageStrings.Exists($sKey) Then $sKey = StringStripWS($sEnglish, 3)
		If $oLanguageStrings.Exists($sKey) Then
			Local $sTranslated = $oLanguageStrings.Item($sKey)
			If $sTranslated <> "" Then Return $sTranslated
		EndIf
	EndIf
	Return $sEnglish
EndFunc

Func _LanguageTextBlock($sEnglish)
	Local $aLines = StringSplit($sEnglish, @CRLF, 2), $sTranslated = ""
	For $i = 0 To UBound($aLines) - 1
		If $i > 0 Then $sTranslated &= @CRLF
		$sTranslated &= _LanguageText($aLines[$i])
	Next
	Return $sTranslated
EndFunc

Func _LanguageMsgBox($iFlags, $sTitle, $sText, $nTimeout = -1, $hWnd = 0)
	Return MsgBox($iFlags, _LanguageText($sTitle), _LanguageTextBlock($sText), $nTimeout, $hWnd)
EndFunc

Func _LanguageSetTip($id, $sText, $sTitle = "", $iIcon = 0)
	Return GUICtrlSetTip($id, _LanguageTextBlock($sText), _LanguageText($sTitle), $iIcon)
EndFunc

Func _LanguageApplyGUI($hGUI)
	If Not $hGUI Or Not IsObj($oLanguageControlSources) Or Not IsObj($oLanguageWindowSources) Then Return
	Local $sWindowKey = String($hGUI)
	If Not $oLanguageWindowSources.Exists($sWindowKey) Then
		Local $sWindowSource = WinGetTitle($hGUI)
		If $hGUI = $nGUI Then $sWindowSource = "FileAssociatorPortable"
		$oLanguageWindowSources.Add($sWindowKey, $sWindowSource)
	EndIf
	Local $sWindowTitle = _LanguageText($oLanguageWindowSources.Item($sWindowKey))
	Switch $hGUI
		Case $aGUI
			$sWindowTitle = _LanguageText("Associations") & " - " & $curProfile
		Case $tGUI
			$sWindowTitle = _LanguageText("Configure File Types") & " - " & $curProfile
	EndSwitch
	WinSetTitle($hGUI, "", $sWindowTitle)
	Local $iMax = GUICtrlCreateDummy(), $id, $h, $sClass, $sKey, $sSource, $aRoot
	GUICtrlDelete($iMax)
	For $id = 3 To $iMax
		$h = GUICtrlGetHandle($id)
		If Not $h Then ContinueLoop
		$aRoot = DllCall("user32.dll", "hwnd", "GetAncestor", "hwnd", $h, "uint", 2) ; GA_ROOT
		If @error Then ContinueLoop
		If $aRoot[0] <> $hGUI Then ContinueLoop
		$sClass = _ThemeClass($h)
		If $sClass <> "Button" And $sClass <> "Static" Then ContinueLoop
		$sKey = String($id)
		If Not $oLanguageControlSources.Exists($sKey) Then
			$sSource = _ThemeWindowText($h)
			If $sSource = "" Then ContinueLoop
			$oLanguageControlSources.Add($sKey, $sSource)
		EndIf
		GUICtrlSetData($id, _LanguageText($oLanguageControlSources.Item($sKey)))
	Next
	If $hGUI = $nGUI Then GUICtrlSetTip($Button3, _LanguageText("Associations"))
EndFunc

Func _LanguageApplyAll()
	Local $aWindows[11] = [$contextGUI, $nGUI, $aGUI, $eGUI, $gmGUI, $geGUI, $tGUI, $teGUI, $sGUI, $stGUI, $rdGUI]
	For $i = 0 To UBound($aWindows) - 1
		_LanguageApplyGUI($aWindows[$i])
	Next
	_LanguageSyncPortableAppsLocale()
	_LanguageUpdateListViewHeaders()
	If $hAssocLV Then _RefreshAssocGUI()
	_LanguageUpdateCombos()
	_LanguageApplyTray()
	_LanguageUpdateTrayTip()
EndFunc

Func _LanguageSyncPortableAppsLocale()
	If Not $fPortableAppsLocale Then Return True
	If Not _LanguageLocaleSupported($sLanguageCode) Then Return False
	EnvSet("PortableApps.comLocaleglibc", $sLanguageCode)
	Return True
EndFunc

Func _LanguageUpdateListViewHeaders()
	_LanguageSetListViewHeaders($hAssocLV, "Name|Group|Targets|Options|State")
	_LanguageSetListViewHeaders($hGroupLV, "Name|Entries")
	_LanguageSetListViewHeaders($hTypeLV, "File Type|Association|Default FAP Association|Icon|Options")
	_LanguageSetListViewHeaders($hsLV, "Shortcut Name|Path")
EndFunc

Func _LanguageSetListViewHeaders($hListView, $sHeaders)
	If Not $hListView Then Return
	Local $aHeaders = StringSplit($sHeaders, "|", 2)
	For $i = 0 To UBound($aHeaders) - 1
		_GUICtrlListView_SetColumn($hListView, $i, _LanguageText($aHeaders[$i]))
		Local $aOldWidth = DllCall("user32.dll", "lresult", "SendMessageW", "hwnd", $hListView, "uint", 0x101D, "wparam", $i, "lparam", 0)
		If @error Or Not IsArray($aOldWidth) Then ContinueLoop
		_GUICtrlListView_SetColumnWidth($hListView, $i, $LVSCW_AUTOSIZE_USEHEADER)
		Local $aHeaderWidth = DllCall("user32.dll", "lresult", "SendMessageW", "hwnd", $hListView, "uint", 0x101D, "wparam", $i, "lparam", 0)
		If @error Or Not IsArray($aHeaderWidth) Then ContinueLoop
		If $aOldWidth[0] > $aHeaderWidth[0] Then _GUICtrlListView_SetColumnWidth($hListView, $i, $aOldWidth[0])
	Next
EndFunc

Func _LanguageUpdateCombos()
	If $stTheme Then
		Local $sSelected = "System"
		Switch _ThemeModeName()
			Case "light"
				$sSelected = "Light"
			Case "dark"
				$sSelected = "Dark"
		EndSwitch
		GUICtrlSetData($stTheme, "")
		GUICtrlSetData($stTheme, _LanguageText("System") & "|" & _LanguageText("Light") & "|" & _LanguageText("Dark"), _LanguageText($sSelected))
	EndIf
	_LanguagePopulateCombo()
EndFunc

Func _LanguagePopulateCombo()
	If Not $stLanguage Then Return
	Local $sList = "", $sSelected = "", $sName, $sCode
	For $i = 0 To $iLanguageCount - 1
		$sCode = $aLanguageCodes[$i]
		$sName = _LanguageReadValue(_LanguageFilePath($sCode), "Language", "Name", $sCode)
		$sName = StringReplace($sName, "|", "/")
		$sName &= " (" & $sCode & ")"
		If $sList <> "" Then $sList &= "|"
		$sList &= $sName
		If $sCode = $sLanguageCode Then $sSelected = $sName
	Next
	GUICtrlSetData($stLanguage, "")
	If $sList = "" Then
		GUICtrlSetState($stLanguage, $GUI_DISABLE)
		Return
	EndIf
	GUICtrlSetData($stLanguage, $sList, $sSelected)
	GUICtrlSetState($stLanguage, $GUI_ENABLE)
EndFunc

Func _LanguageSelectedCode()
	Local $aSel = DllCall("user32.dll", "lresult", "SendMessageW", "hwnd", GUICtrlGetHandle($stLanguage), "uint", 0x0147, "wparam", 0, "lparam", 0) ; CB_GETCURSEL
	If @error Or $aSel[0] < 0 Or $aSel[0] >= $iLanguageCount Then Return ""
	Return $aLanguageCodes[$aSel[0]]
EndFunc

Func _LanguageEvent()
	Local $sCode = _LanguageSelectedCode()
	If $sCode = "" Or $sCode = $sLanguageCode Then Return
	If Not _LanguageLoad($sCode) Then
		_LanguageMsgBox(48, "Language", "Could not load language '" & $sCode & "'.")
		_LanguagePopulateCombo()
		Return
	EndIf
	_LanguageApplyAll()
EndFunc

Func _LanguageApplyTray()
	If Not $traysettings Then Return
	TrayItemSetText($traysettings, _LanguageText("Settings"))
	TrayItemSetText($refreshnow, _LanguageText("Refresh icons now"))
	TrayItemSetText($trayupdate, _LanguageText("Check for updates"))
	TrayItemSetText($trayexit, _LanguageText("Exit"))
EndFunc

Func _LanguageUpdateTrayTip()
	Local $sText = _LanguageText("FileAssociatorPortable")
	If $state = 1 Then
		$sText &= " (" & _LanguageText("Enabled") & ")" & @CRLF & _LanguageText("Profile") & ":  " & $curProfile
	Else
		$sText &= " (" & _LanguageText("Disabled") & ")"
	EndIf
	TraySetToolTip($sText)
EndFunc

Func _SettingsLoad()
	; The dark mode APIs of Windows 10 / 11 are called by ordinal number (uxtheme.dll 133, 135, 136).  On older Windows these
	; ordinals are other functions and calling them crashes the program (APPCRASH / BEX), so they are only used from
	; Windows 10 1903 (build 18362).  darkmodeapi=false disables these OS-specific APIs; custom-drawn controls remain themed.
	$fDarkApi = (_OSBuildAtLeast(18362) And _SettingGet("darkmodeapi", True))
	$fDwmDark = (_OSBuildAtLeast(17763) And _SettingGet("darkmodeapi", True)) ; dark title bar
	$fSetAddStart = _SettingGet("addassociationonstart", False)
	$fSetRemoveExit = _SettingGet("removeonexit", True)
	$fSetCheckUpd = _SettingGet("checkupdateonstartup", True)
	$fSetStartMin = _SettingGet("startminimized", False)
	$fSetCloseTray = _SettingGet("closetotray", False)
	$sLanguageCode = IniRead($settingsini, "settings", "language", "en_US")
	$onclose = Number($fSetRemoveExit)
EndFunc

Func _SettingsMigrate()
	; First start with settings.ini: take over the settings of older versions so nothing is lost by the update.
	;   profile.ini  [profile] theme=            -> theme
	;   profile.ini  [profile] commandline=add_gui [profile]  -> addassociationonstart + startminimized (+ active profile)
	;   <profile>_state.ini [state] onclose=     -> removeonexit   (it used to be saved per profile)
	;   <exe name>.ini DisableUpdateCheck=true   -> checkupdateonstartup=false
	; The old commandline / theme lines are removed from profile.ini.
	If FileExists($settingsini) Then Return
	Local $sTheme = IniRead($profileini, "profile", "theme", "system")
	Local $sCmd = StringStripWS(IniRead($profileini, "profile", "commandline", ""), 3)
	Local $sProf = IniRead($profileini, "profile", "active", "")
	Local $bAdd = False, $bMin = False, $bRemove = True, $bUpd = True, $sMode = $sCmd, $sArg = "", $iSp, $iOld
	If $sCmd <> "" Then
		$iSp = StringInStr($sCmd, " ")
		If $iSp > 0 Then
			$sMode = StringLeft($sCmd, $iSp - 1)
			$sArg = StringStripWS(StringReplace(StringTrimLeft($sCmd, $iSp), '"', ""), 3)
		EndIf
		If $sMode = "add_gui" Then
			$bAdd = True
			$bMin = True
			If $sArg <> "" And FileExists($settingsdir & "\" & $sArg & "_assoc.ini") Then
				IniWrite($profileini, "profile", "active", $sArg) ; add_gui <profile>: that profile is the active one
				$sProf = $sArg
			EndIf
		EndIf
	EndIf
	If $sProf <> "" Then
		$iOld = Number(IniRead($settingsdir & "\" & $sProf & "_state.ini", "state", "onclose", "-1"))
		If $iOld = 0 Then $bRemove = False
	EndIf
	If _ExeIniFlag("DisableUpdateCheck") Then $bUpd = False
	If $sTheme <> "light" And $sTheme <> "dark" Then $sTheme = "system"
	IniWrite($settingsini, "settings", "theme", $sTheme)
	_SettingSet("addassociationonstart", $bAdd)
	_SettingSet("removeonexit", $bRemove)
	_SettingSet("checkupdateonstartup", $bUpd)
	_SettingSet("startminimized", $bMin)
	_SettingSet("closetotray", False)
	IniDelete($profileini, "profile", "commandline")
	IniDelete($profileini, "profile", "theme")
EndFunc

Func _SettingsSync()
	; show the current settings in the Settings window
	_LanguageUpdateCombos()
	GUICtrlSetState($stTheme, $GUI_ENABLE)
	GUICtrlSetState($aMutedLbl[5][0], $GUI_SHOW)
	_AssocSetChk($stAddStart, $fSetAddStart)
	_AssocSetChk($stRemoveExit, $fSetRemoveExit)
	_AssocSetChk($stCheckUpd, $fSetCheckUpd)
	_AssocSetChk($stStartMin, $fSetStartMin)
	_AssocSetChk($stNoSplash, _ExeIniFlag("DisableSplash"))
	_AssocSetChk($stCloseTray, $fSetCloseTray)
EndFunc

Func _SettingsSave()
	$fSetAddStart = _IsChk($stAddStart)
	$fSetRemoveExit = _IsChk($stRemoveExit)
	$fSetCheckUpd = _IsChk($stCheckUpd)
	$fSetStartMin = _IsChk($stStartMin)
	$fSetCloseTray = _IsChk($stCloseTray)
	_SettingSet("addassociationonstart", $fSetAddStart)
	_SettingSet("removeonexit", $fSetRemoveExit)
	_SettingSet("checkupdateonstartup", $fSetCheckUpd)
	_SettingSet("startminimized", $fSetStartMin)
	_SettingSet("closetotray", $fSetCloseTray)
	IniWrite($settingsini, "settings", "language", $sLanguageCode)
	IniWrite($settingsini, "settings", "theme", _ThemeModeName())
	$onclose = Number($fSetRemoveExit)
	If _IsChk($stNoSplash) <> _ExeIniFlag("DisableSplash") Then _ExeIniSet("DisableSplash", _IsChk($stNoSplash))
	$sLanguageBeforeSettings = $sLanguageCode
	Return True
EndFunc

Func _SettingsGUI()
	$sLanguageBeforeSettings = $sLanguageCode
	$sThemeBeforeSettings = _ThemeModeName()
	_LanguageEnumerate()
	_SettingsSync()
	GUISetState(@SW_DISABLE, $nGUI) ; disable main GUI
	GUISetState(@SW_SHOW, $stGUI)
EndFunc

Func _TraySettings()
	; Settings directly from the tray menu.  The Settings window belongs to the main window, so that is shown first.
	If BitAND(WinGetState($stGUI), 2) Then ; already open
		WinActivate($stGUI)
		Return
	EndIf
	If Not BitAND(WinGetState($nGUI), 4) Then Return ; the main window is disabled: another window is open
	_RestoreMainGUI()
	_SettingsGUI()
EndFunc

Func _SettingsHide()
	GUISetState(@SW_HIDE, $stGUI)
	GUISetState(@SW_ENABLE, $nGUI)
	WinActivate($nGUI)
EndFunc

Func _SettingsDone()
	If Not _SettingsSave() Then Return
	_SettingsHide()
EndFunc

Func _SettingsCancel()
	; Cancel / close button (X): unsaved language and theme previews are undone
	If $sLanguageCode <> $sLanguageBeforeSettings Then
		If Not _LanguageLoad($sLanguageBeforeSettings) Then _LanguageLoad("en_US")
		_LanguageApplyAll()
	EndIf
	If _ThemeModeName() <> $sThemeBeforeSettings Then
		_ThemeLoad() ; saved theme
		_ThemeApply()
	EndIf
	_SettingsHide()
EndFunc

Func _ExeIniMigrateOldName()
	; The program was called PortableFileAssociator before: copy its PortableFileAssociator.ini (DisableSplash,
	; DisableUpdateCheck) to the new <exe name>.ini once, so these settings are not lost by the rename.
	Local $sOld = @ScriptDir & "\PortableFileAssociator.ini", $sNew = _ExeIniPath()
	If FileExists($sOld) And Not FileExists($sNew) And StringLower($sOld) <> StringLower($sNew) Then FileCopy($sOld, $sNew)
EndFunc

Func _ExeIniPath()
	; <exe name>.ini in the folder of the exe (ie FileAssociatorPortable.ini), see _ExeIniFlag
	Return @ScriptDir & "\" & StringRegExpReplace(@ScriptName, "\.[^.]*$", "") & ".ini"
EndFunc

Func _ExeIniSet($sKey, $bOn)
	; writes  <key>=true / false  into <exe name>.ini (changes an existing line, otherwise adds it)
	Local $sIni = _ExeIniPath(), $sTxt = "", $sVal = "false", $iEnc = 0, $hFile
	If $bOn Then $sVal = "true"
	If FileExists($sIni) Then
		$iEnc = FileGetEncoding($sIni)
		If $iEnc < 0 Then $iEnc = 0
		$sTxt = FileRead($sIni)
		If StringRegExp($sTxt, "(?im)^\s*" & $sKey & "\s*=") Then
			$sTxt = StringRegExpReplace($sTxt, "(?im)^(\s*" & $sKey & "\s*=)[^\r\n]*", "\1" & $sVal)
		Else
			If $sTxt <> "" And Not (StringRight($sTxt, 1) = @LF) Then $sTxt &= @CRLF
			$sTxt &= $sKey & "=" & $sVal & @CRLF
		EndIf
	Else
		If Not $bOn Then Return ; nothing to disable, no file needed
		$sTxt = "[FileAssociatorPortable]" & @CRLF & $sKey & "=" & $sVal & @CRLF
	EndIf
	$hFile = FileOpen($sIni, 2 + $iEnc) ; overwrite, keep the encoding
	If $hFile = -1 Then
		_LanguageMsgBox(48, "Settings", "Could not write " & $sIni)
		Return
	EndIf
	FileWrite($hFile, $sTxt)
	FileClose($hFile)
EndFunc
#EndRegion Settings (Data\settings\settings.ini)

#Region Profile action icons
; Icons converted from the SVG files: New_Profile.svg, Clone_Profile.svg, Rename_Profile.svg, Remove_Profile.svg, Settings.svg (the files are recolored: black / white)
; Embedded as 32x32 PNG (base64), no extra files needed. Variants per icon:
;   <Name>               black   (light theme)        <Name>_Disabled        grey (light theme, disabled)
;   <Name>_Dark          white   (dark theme)         <Name>_Dark_Disabled   grey (dark theme, disabled)

Func _ProfileIconsReload()
	Local $i, $j, $sName, $bBin, $hBmp, $hHBmp, $iBg, $sSuffix = ""
	If Not $fGDIP Then $fGDIP = _GDIPlus_Startup()
	If Not $fGDIP Then Return
	Local $aOld = $aProfIcons
	$iBg = BitOR(0xFF000000, $iBgCol) ; blend transparent PNG with the current window colour
	If $fDark Then $sSuffix = "_Dark"
	For $i = 0 To 4
		For $j = 0 To 1
			$aProfIcons[$i][$j] = 0
			$sName = $aProfIconNames[$i] & $sSuffix
			If $j = 1 Then $sName &= "_Disabled"
			$bBin = _B64ToBinary(_ProfileIconData($sName))
			If @error Then ContinueLoop
			$hBmp = _GDIPlus_BitmapCreateFromMemory($bBin)
			If $hBmp = 0 Then ContinueLoop
			$hHBmp = _GDIPlus_BitmapCreateHBITMAPFromBitmap($hBmp, $iBg)
			_GDIPlus_BitmapDispose($hBmp)
			$aProfIcons[$i][$j] = $hHBmp
		Next
	Next
	_ProfileIconsSet($state = 0)
	If $aProfIcons[4][0] Then GUICtrlSendMsg($nSettings, 0x0172, 0, $aProfIcons[4][0]) ; Settings icon is always enabled
	; free the previous bitmaps after the controls switched to the new ones
	For $i = 0 To 4
		For $j = 0 To 1
			If $aOld[$i][$j] Then DllCall("gdi32.dll", "bool", "DeleteObject", "handle", $aOld[$i][$j])
		Next
	Next
EndFunc

Func _ProfileIconsSet($bEnabled)
	Local $aCtrl[4] = [$nNew, $nClone, $nRename, $nRemove], $i, $h, $iIdx = 1
	If $bEnabled Then $iIdx = 0
	For $i = 0 To 3
		$h = $aProfIcons[$i][$iIdx]
		If $h Then GUICtrlSendMsg($aCtrl[$i], 0x0172, 0, $h) ; STM_SETIMAGE, IMAGE_BITMAP
	Next
EndFunc

Func _ProfileIconsFree()
	Local $i, $j
	For $i = 0 To 4
		For $j = 0 To 1
			If $aProfIcons[$i][$j] Then DllCall("gdi32.dll", "bool", "DeleteObject", "handle", $aProfIcons[$i][$j])
			$aProfIcons[$i][$j] = 0
		Next
	Next
	If $fGDIP Then _GDIPlus_Shutdown()
	$fGDIP = False
EndFunc

#Region Update checker
;=======================================================================================
; Update checker.  Reads the latest version from .github/version.pfa (GitHub, main branch), the file only contains the
; version number (ie 3.0.1.0).  If it is newer than the running version, a message offers the release page
;   https://github.com/ShihabUddinX/FileAssociatorPortable/releases/tag/<version>
; Source 1 is the GitHub API (changes show up within seconds), source 2 is raw.githubusercontent.com (fallback, GitHub
; caches that for about 5 minutes).  The request is asynchronous (the program does not wait for the network), the main
; loop polls it (_UpdatePoll).
;=======================================================================================
Func _UpdateComErr($oErr)
	$iUpdateComErr = $oErr.number
EndFunc

Func _UpdateCheckManual()
	TrayTip(_LanguageText("FileAssociatorPortable"), _LanguageText("Checking for updates..."), 3)
	_UpdateCheckStart(True)
EndFunc

Func _UpdateCheckStart($fManual = False)
	If $fManual Then $fUpdateManual = True ; show "up to date" / error messages too
	If IsObj($oUpdate) Then Return ; a check is already running
	ObjEvent("AutoIt.Error", "_UpdateComErr")
	$iUpdateStage = 1
	If Not _UpdateSend(1) Then _UpdateFail()
EndFunc

Func _UpdateSend($iStage)
	; starts the request of source 1 (GitHub API) or 2 (raw file), True = started
	Local $sUrl, $sStamp = @YEAR & @MON & @MDAY & @HOUR & @MIN & @SEC & @MSEC
	$iUpdateComErr = 0
	$oUpdate = ObjCreate("MSXML2.XMLHTTP.6.0")
	If Not IsObj($oUpdate) Then $oUpdate = ObjCreate("MSXML2.XMLHTTP")
	If Not IsObj($oUpdate) Then
		$oUpdate = 0
		Return False
	EndIf
	If $iStage = 1 Then
		$sUrl = $UPDATE_API_URL & "&t=" & $sStamp
	Else
		$sUrl = $UPDATE_VERSION_URL & "?t=" & $sStamp
	EndIf
	$oUpdate.open("GET", $sUrl, True)
	$oUpdate.setRequestHeader("Cache-Control", "no-cache, no-store")
	$oUpdate.setRequestHeader("Pragma", "no-cache")
	$oUpdate.setRequestHeader("User-Agent", "FileAssociatorPortable/" & $version)
	If $iStage = 1 Then $oUpdate.setRequestHeader("Accept", "application/vnd.github.raw+json") ; file content as plain text
	$oUpdate.send()
	If $iUpdateComErr Then
		$oUpdate = 0
		Return False
	EndIf
	$hUpdateTimer = TimerInit()
	Return True
EndFunc

Func _UpdateFail()
	; source 1 failed -> try source 2, otherwise the check failed
	$oUpdate = 0
	If $iUpdateStage = 1 Then
		$iUpdateStage = 2
		If _UpdateSend(2) Then Return
	EndIf
	$iUpdateStage = 0
	_UpdateFinish(False, "")
EndFunc

Func _UpdatePoll()
	If Not IsObj($oUpdate) Then Return
	Local $iState = $oUpdate.readyState, $iStatus = 0, $sText = ""
	If $iUpdateComErr Then
		_UpdateFail()
		Return
	EndIf
	If $iState <> 4 Then ; not finished yet
		If TimerDiff($hUpdateTimer) > 8000 Then ; give up this source after 8 seconds
			$oUpdate.abort()
			_UpdateFail()
		EndIf
		Return
	EndIf
	$iStatus = $oUpdate.status
	If $iStatus = 200 And Not $iUpdateComErr Then $sText = $oUpdate.responseText
	If $iStatus <> 200 Or $iUpdateComErr Then
		_UpdateFail()
		Return
	EndIf
	; the file only contains the version number: first line, no BOM / spaces
	$sText = StringStripWS(StringReplace($sText, ChrW(0xFEFF), ""), 3)
	$sText = StringStripWS(StringRegExpReplace($sText, "(?s)[\r\n].*$", ""), 3)
	If Not StringRegExp($sText, "^\d+(\.\d+){1,3}$") Then
		_UpdateFail()
		Return
	EndIf
	$oUpdate = 0
	$iUpdateStage = 0
	_UpdateFinish(True, $sText)
EndFunc

Func _UpdateFinish($bOK, $sLatest)
	Local $fManual = $fUpdateManual
	$fUpdateManual = False
	If Not $bOK Then
		If $fManual Then _LanguageMsgBox(48 + 262144, "Check For Update", "Could not check for updates." & @CRLF & "Please check your internet connection and try again.")
		Return
	EndIf
	If _VersionIsNewer($sLatest, $version) Then
		If 1 = _LanguageMsgBox(1 + 64 + 262144, "Update available", "A new version of FileAssociatorPortable is available." & @CRLF & @CRLF & _
				"Installed version:  " & $version & @CRLF & "Latest version:  " & $sLatest & @CRLF & @CRLF & _
				"Click OK to open the download page, or Cancel to close.") Then ShellExecute($UPDATE_RELEASE_URL & $sLatest)
	ElseIf $fManual Then
		_LanguageMsgBox(64 + 262144, "Check For Update", "You are running the latest version (" & $version & ").")
	EndIf
EndFunc

Func _VersionIsNewer($sNew, $sCur)
	; True if version $sNew (ie 3.0.1.0) is higher than $sCur, compared number by number
	Local $a = StringSplit($sNew, "."), $b = StringSplit($sCur, "."), $i, $x, $y
	For $i = 1 To 4
		$x = 0
		$y = 0
		If $i <= $a[0] Then $x = Number($a[$i])
		If $i <= $b[0] Then $y = Number($b[$i])
		If $x > $y Then Return True
		If $x < $y Then Return False
	Next
	Return False
EndFunc
#EndRegion Update checker

Func _SplashDisabledByINI()
	If StringLower(EnvGet("PortableApps.comDisableSplash")) = "true" Then Return True
	Return _ExeIniFlag("DisableSplash")
EndFunc

Func _ExeIniFlag($sKey)
	; <exe name>.ini in the folder of the exe (ie FileAssociatorPortable.ini), optional, no section needed:
	;    DisableSplash=true        -> no splash screen
	;    DisableUpdateCheck=true   -> only read once, to take it over into Settings > Check for updates on startup
	; (missing file, missing key or any other value = False; true, 1, yes, on = True)
	Local $sIni = @ScriptDir & "\" & StringRegExpReplace(@ScriptName, "\.[^.]*$", "") & ".ini"
	If Not FileExists($sIni) Then Return False
	Local $sTxt = FileRead($sIni)
	If @error Or $sTxt = "" Then Return False
	Local $aM = StringRegExp($sTxt, "(?im)^\s*" & $sKey & "\s*=\s*([^\r\n;#]*)", 3)
	If @error Then Return False
	Local $sVal = StringLower(StringStripWS(StringReplace($aM[0], '"', ""), 8))
	Return ($sVal = "true" Or $sVal = "1" Or $sVal = "yes" Or $sVal = "on")
EndFunc

Func _SplashShow(ByRef $hTimer)
	; shows the embedded splash image (_SplashData.au3) in its own borderless window, returns the window handle (0 = no splash)
	Local $sFile = @TempDir & "\FAP_splash_" & @AutoItPID & ".jpg", $bData, $hFile, $hGUI, $idPic
	If _SplashDisabledByINI() Then Return 0
	$bData = _B64ToBinary(_SplashJpgBase64())
	If @error Or BinaryLen($bData) = 0 Then Return 0
	$hFile = FileOpen($sFile, 2 + 16) ; overwrite, binary
	If $hFile = -1 Then Return 0
	FileWrite($hFile, $bData)
	FileClose($hFile)
	$hGUI = GUICreate("FileAssociatorPortable splash", 416, 249, -1, -1, $WS_POPUP, BitOR($WS_EX_TOPMOST, $WS_EX_TOOLWINDOW))
	$idPic = GUICtrlCreatePic($sFile, 0, 0, 416, 249) ; the image is loaded here, the file is not needed afterwards
	FileDelete($sFile)
	If $idPic = 0 Then
		GUIDelete($hGUI)
		Return 0
	EndIf
	GUISetState(@SW_SHOW, $hGUI)
	Sleep(50) ; let Windows draw the window before the work starts
	$hTimer = TimerInit()
	Return $hGUI
EndFunc

Func _SplashHide($hGUI, $hTimer)
	If Not $hGUI Then Return
	Local $iLeft = 2000 - TimerDiff($hTimer) ; show it for at least 2 seconds
	If $iLeft > 0 Then Sleep($iLeft)
	GUIDelete($hGUI)
EndFunc

Func _B64ToBinary($sB64)
	; CRYPT_STRING_BASE64 = 1
	Local $aRet = DllCall("crypt32.dll", "bool", "CryptStringToBinaryA", "str", $sB64, "dword", 0, "dword", 1, "ptr", 0, "dword*", 0, "ptr", 0, "ptr", 0)
	If @error Or Not $aRet[0] Then Return SetError(1, 0, Binary(""))
	Local $iSize = $aRet[5]
	Local $tBuf = DllStructCreate("byte[" & $iSize & "]")
	$aRet = DllCall("crypt32.dll", "bool", "CryptStringToBinaryA", "str", $sB64, "dword", 0, "dword", 1, "struct*", $tBuf, "dword*", $iSize, "ptr", 0, "ptr", 0)
	If @error Or Not $aRet[0] Then Return SetError(2, 0, Binary(""))
	Return DllStructGetData($tBuf, 1)
EndFunc


Func _ProfileIconData($sName)
	Local $s = ""
	Switch $sName
		Case "New_Profile"
			$s = "iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABdUlEQVR42u3WMUscURDA8Z93ghaa"
			$s &= "DyCR2CSgV4saSJfOOsJFISSkEMFGzOewUhDMFwhYp4uKJApiZXohioXFJSZt7s7mLRyHt/vW8xRh"
			$s &= "Bwb27Xsz83/z5s0uhRRSSLaUsYwT/Ec9PC+jdB/Bt9HsoNu9hlhKCZ7oYoaPVdRQuQ3AcQTAUYaP"
			$s &= "L2Hdm5sms9I3HgE50U2KswAaET7q3QD0ZcwfYipjzQFetow/YbJlPIOnYd15y8bWsZ8F+C6iBhba"
			$s &= "bGoRNk1sxmSgD1v40GH+Mz62vau01cUKprEWspAc2w5+xx7VW+ziMugOqpG2yS2Ye6hOmgpQugeA"
			$s &= "Rtpt6U8xHMEsXoVzfYbhsJu/+IWfoZK/4qKDnw38wbcY2kHMYy+QNyO1EWqkioHbpuo1znIE7aSn"
			$s &= "IWu5ZAz/7iB4olcYzdOK32PoDgvvSUrvuBHgeQ+q/0UegF5cx3IegB89APgesyjpA+stX65yl4Hr"
			$s &= "YUMbxe90IY9CrgFsvJLxojipagAAAABJRU5ErkJggg=="
		Case "New_Profile_Disabled"
			$s = "iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAACIUlEQVR42u2WsWsUURDGf9/uFRYq"
			$s &= "ufYQtFGI2mpIcZ2dXUIULATv2HdgERAU1Cr/gVVy3i7ngUgCW6S1s/Aw2JtYi8KlvDVNkGR3bBII"
			$s &= "IXe7x+UK8T7YYmfmvfn4Zua9B1NM8b9DeQFxHPtJkjw1MydpFpCZfZcU9nq91ZWVlWxiBOI49vv9"
			$s &= "fixp4Sy/mW3u7u4ujUOiNMyZJEljUHIASQuVSsUBbwfFhGH4HHgNVJ1zO6f9Xg7Beq6EUj3Hfxco"
			$s &= "m9nNs/x5BGbzCAzauCjyCBSpbToOgVKOfxuYy5F4++R/FEUvgDsnFJoH8DzvWRRFSwBZlmWe560G"
			$s &= "QdAt5cjblDSXQ3Lt1JpXQPmMveZPkCbLst9Ad2gJnHPvgXdDQtpBEHw4Zaua2YPjD/h6ZH9zbJO0"
			$s &= "mKbpy0IHEUCr1XokyQHHDbcjKQyCYCNvbRRFsZktAQ+dc/GoPQBAo9FYB9YncRR7TBhZlmXDpmWg"
			$s &= "Au12u5Km6X2gCtySdNXMLgEG7AE/jyag63nex3q93hvQyGuSksPDw0+5d0Gn07lwcHCwKMmZWbVo"
			$s &= "jxyR+iyptb+/v7m8vPxn5MsoDMN7QAe4MqbqPyQ9DoKgW5hAs9m85vv+N+DiOZV+r1Qq3a7Var8K"
			$s &= "NaHv+0/OMTnA5TRNa6NMwfUJDMCNwgTMzJvA+PmjKLB17m896Uvh27BcLq/2+30kzUvyx0lsZimw"
			$s &= "NTMzszZ9ck/xT+AvMarRAaOfsUkAAAAASUVORK5CYII="
		Case "New_Profile_Dark"
			$s = "iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABfUlEQVR42u2WMUscQRTHf3MnxEKF"
			$s &= "tEKITYR4tSYWdulSJ3AakKiFCFco+jlSnRDQLxCwThcTjiQfQHvBQAoLk5jWu5/NFstxdzPreYbA"
			$s &= "/mHZZWfee7+ZeW9moFSpUhGpVbWhnqjXajv7bqiV+wh+ZH8djRRC3TKuzYiPXfVSrfVqj9GvJ3DG"
			$s &= "+iwAD4G52wA8TQCYG2aWYwCdBB/tYQDGIu2nwLOEPvk13wPmc78Ws/e2+io3sGYIoRVLwtWEJHzT"
			$s &= "ZXNpmt4DhAhAAA6AtT5dDkMIG102ta682AGeA++A77llOw4h/Eotx2X1s3qRPcdqPdH2Qzbi1/9q"
			$s &= "Jx0IULkHhs6gahkbQD4NvASWgBrwGJgEBK6A86wCWsDHEMLPPq72gd/Ap5TpGldX1C9qx3R1shyp"
			$s &= "qw9uu1Yv1B8OrzN1qWjwGfWvd6c/6qMiW/FbYOIOE29qwN7RE+DJCLJ/tgjAKMqxWgTg2wgAvhY5"
			$s &= "DZu5k6s6ZOB2NqD98kZd6r/QDQG9CSRq1m19AAAAAElFTkSuQmCC"
		Case "New_Profile_Dark_Disabled"
			$s = "iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAACIklEQVR42u2Wv2sTYRjHP8+9GRyM"
			$s &= "kEzJIeii0Oiq0iGbm1vLKThIVIggyaWCgjr1L2hILq1aUEGkQoaubg4Gi7utsyjYTkW7mSbv43KB"
			$s &= "UNLchSSDmAcO7p4f93x5nu/zPi/MZCb/u0iUg+d5JpvN3geKwFwY8xVYT6fTq8vLy3ZqADzPM67r"
			$s &= "NlV1YWCwyGYqlfLGAZEYZnRd995xyQFUdWF/f78IPD/Ox/f9h8BTY0y+Wq3uHLU7wwBYa+9GllAk"
			$s &= "yucykLLW5gYZnYifz0UBUNXcOBxwIuxxetsdB0Aiwr4NXImowHb/d7lcfiQil/pU82E7H/i+74Ux"
			$s &= "FlgNgqAVBeBZFADHcdaOtO0JkBrQzvm+d4DfQGtoC+r1+hvg1RCXl7Va7W2/whiTF5HrvQf4HJqq"
			$s &= "PZ2qLh4eHj6OdRABVCqVm6paBHJhCXeA9SAI3kXF+r7fBDzgRr1eb47KAQBqtdoGsDGNo9hhyhIS"
			$s &= "DhHpjjQFpVLJNcZcU9W8ql4QkTNAElDgAPgObItIq9vtvm80Gj+HkPRXu93+ELkLCoXCiWQyuSgi"
			$s &= "RSAflyMhqI+q+gLYDILgz8jLqFwuXxWR18DpMav+TVVvBUHQig1gaWnprLX2C3ByQq0/SCQSF1dW"
			$s &= "Vn7EIqGq3p5gcoBTnU7nzihTcG4KA3A+NgBrrTOF8TOjVGBr4nc9kU+xt+He3t5qJpPpLQwzZu4u"
			$s &= "sLW7u7s2u3LP5J+Qv0MYuYVNwT8fAAAAAElFTkSuQmCC"
		Case "Clone_Profile"
			$s = "iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABmklEQVR42u3WMWgVQRAG4M8XFUEs"
			$s &= "bBQFtVER0UY7wdYmYhALi2ATLcTWRrCws7Gxs7Kz01aEWAniw0KLEJCgCBIJhphGREFf8mzmYAnZ"
			$s &= "zXn3Agr3w7AH/9z+A7vzz9Khw3+GLQ25VtiOW3iHVQzwFlcT0WtYyXCtxZ9jmImHkbcV7zNcK9wu"
			$s &= "iFdxOXJvFrjG+FijgOnIPV3gGmFHDfEhPkf+vgKXRa/ArcYmG2El1rEC16iAX3GxNsJsrPsLXKMC"
			$s &= "4EGNAqqcsw3/L2IMTwrnfy9pw7kM1xq9MJaXWMJieMNEknMFy8FN40I3NEYxXA5iHGdwAgewK9rz"
			$s &= "Gz5hBi/wDF+T+zCOS1iITnhds6PsxBT6NU2oikEUcRHbYq+jmE9yPuAO9ubEz+PLXwqvF3M4FXue"
			$s &= "xO81/DLOrRU/jp8jEK9iEbtj76fr8N9xODWi6+H9o8IeTMb3TOaob6QFHNmEC34s1vkS36tpyU1d"
			$s &= "tBpq2TFQCfc3oYBXsR7K8P2qZ+EufsSjou1bbhDe8CiZqo8Tfog3uN/ZcId/An8ALqG5WPb/BRgA"
			$s &= "AAAASUVORK5CYII="
		Case "Clone_Profile_Disabled"
			$s = "iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAACaklEQVR42u2VT0gUYRTAf+9biWAJ"
			$s &= "FaJg7Q8dKpGCoksE3TplUBCsSIcgZ2eWPQbe51SXDkGEO7OSYZ2MbkqQBXko6aAH8ZQVRLCSSCNB"
			$s &= "IbYzr0OjWO2/dhUK9l1/b+b95n1v3getaMX/FKoqjbBqUfOhsbGxHUEQXBeRq8BRIFLVOWPMXcuy"
			$s &= "7omIep5niYj30+NXVuv9plbxlZWVCRG5CXTHwgkROamqw4VCYRhgcXHxPvC+HGtKIAiCQeBclZRr"
			$s &= "hUKhz3Xdkqrmy7GmBERkoI65GAAwxryoxBoSGBkZ2QkcqqOLPQBRFBUrsYYEkslkBGgdAmHcgUQl"
			$s &= "1pBAOp1eAxbqEJiPjytViTUzA0N1CAwBhGF4thJrWKC9vf0O8LhKyi3btsdd120TEbsca0ognU6H"
			$s &= "xWIxLSIW8BJYBpaAZyJyybbtQYBUKtUP7I7ZJHBxnbWi4bvA87wDQC9wRkSOich+Vd0FRMAX4AMw"
			$s &= "B0yp6hPHcZYBXNdt6+rq6lXVy0BRRObDMHydzWYXagqMjo4mV1dX+4AMcPovPiQUkUlV9VV13HGc"
			$s &= "777vHwGeA/vinHci8gDIZzKZT38I+L5/ARgG9jbZ1Teq2u84zqznecdFZBZo28Q/x/zphkA+n+8x"
			$s &= "xswAO7foaJdKpVJ3LpcLfN+fAM7/xr8aY05YlvXWxGs0u4XFAfYkEokr8TKbK7fpoyjKbewBETm8"
			$s &= "DQPeHd+IH6txEyeZLf+9RNYvp6jaElwXmN6GDryKRQ5WEJxmfTo7OztvBEHwTUROiYg0U1VVS6o6"
			$s &= "Zdv2Q9u2UdU1EXm0iauqznR0dNxureFW/BPxA4ur/Y2Nvu5/AAAAAElFTkSuQmCC"
		Case "Clone_Profile_Dark"
			$s = "iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABtklEQVR42u2WP2gUQRTGf3MXQyBY"
			$s &= "2CgK0UZFRBvTCbY2iiIWFmKjFmJrI1jY2djYWdnZaSuBWAnikUKLEJBwIkhEDJpGRCFe/Nm8gyXs"
			$s &= "rpO9Cyjs17wdvjfzvmXen4EWLf4nqKkJV4dORtBJ9bb6FthQB+ob9dowqHodGJRxo/7xpPrcajwK"
			$s &= "vwm1X8aNKuCOf8el8L1VxY0i4H2GgPnwna3imgafMg8fw39vFdc0CX8DZmjdCNut4bYuIKW0DvQz"
			$s &= "BCyF3VfDNS7DhxkChj6nGu6vzYOu+rTm/u8XynC5jBtHKXaisbxUv6ir0RvOF3yuqGvBzavn2rmR"
			$s &= "i7rhsh84A5wEjgEzwM4oz2/AB2AReAHMpZS+DvMh9l0EPkUlLKSU+jn3Pa1eVXtuDQN1Tr2g7oiz"
			$s &= "DqsrBZ936l11T1Xws+pnR8eyeiLOPK7+2sSvqac3Bz+q/nR8WFV3xdnPSvjv6sFiI7oBTI0xt3YD"
			$s &= "l+N7sYSfBm4WBRzahgQ/Enalju/kvowaoFsYapVjYBi4tw0CXoU9UMH3ACZicQ/4AczW9YZMDKI3"
			$s &= "PI71OvCkmPPAa+BB24Zb/BP4A5Wp60tfBBu8AAAAAElFTkSuQmCC"
		Case "Clone_Profile_Dark_Disabled"
			$s = "iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAACg0lEQVR42u2WT0gUURzHP78ZXQTp"
			$s &= "MkRB9McO1SIlRZc16Nohg4KgkA4JWkTqLIRBxzkVQuLOLrG1SAR1W7opQRbkoWQPejCDyAoiEBMZ"
			$s &= "ISh0a+bXZYzFXNdGhYL9Xh6Pz++9932/93tvBqqq6j+TRGTRBzmOE5ufn7+mqheBA0AATIjIHdd1"
			$s &= "7wNq23YHcA/Q5azS/EalxT3PG1LVW0A8NGwCR1R1wLbtAQDLsh6o6seVWCWZq8GmpqYbQMcqIUcS"
			$s &= "icTb3t7e183NzTHgxHJWKBTeRM4A0F5pB6raHrYvyrFIBtra2uqAvWvIYiOAYRjT5VgkAw0NDcFa"
			$s &= "igjwAXzfN8uxSAYcxykCU2swMBm2O1Zh0WpAVbMV77FINjyC4+VYZAMzMzMZ4PEqIbdd1x10HKdG"
			$s &= "VS+vxNZlIJ/P+5ZlnRORDhF5CcyJyCzwDDiTTqevA3ie1wpsDdmwiJxeYlVF/hYkk8ndQRC0iMgx"
			$s &= "4CCwC9gCBCLyVVU/ARPASG1t7ZO+vr658PbUeJ7XApwVkWlgUlUL6XR6qqKBnp6e+sXFxfMicglI"
			$s &= "/MVGfGAYyC0sLAzmcrkfnZ2d+03TfA7sDGM+AA9F5K7rul/+MJBMJk+p6gCwfZ1ZfWcYRmsqlRrv"
			$s &= "6uo6ZBjGOFBTwj1Vbc1kMk9/G+ju7m4UkTGgbkPOVWS2WCzGs9nsvG3bQ8DJZSHfTNM83N/f/94I"
			$s &= "B1zZqMXDB2xbLBa7EHYnVgip933/auk7sG+jq1tV4+HmPpfJUrzUgLEJN8wMjQQrwSAIjNKFRzfB"
			$s &= "wKuw3VMmA6MsVadlWTc9z/sOHI36c1ky8c8gCEYymcyjsF9U1Xzp6QBjlmWlqs9wVf+EfgFdWfUP"
			$s &= "qsgIzgAAAABJRU5ErkJggg=="
		Case "Rename_Profile"
			$s = "iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABaElEQVR42u2WvUoDQRCAP0UwVjZq"
			$s &= "7HwAwcIX0EYtFETLoJUvIZaSJxDUJlUKH8G/lBaxiII/EQsb02g6URJP1MRmDpYjtzcb2atuYOH2"
			$s &= "Zm6/WebvIJNMMulPNoAa8A38AFfAZlrwfaAbsw58wwsWeLgKPh2oKhyo+nSgpXCg5XLgoKMDHYXN"
			$s &= "r08HrhU2NZ8hWFWEYMV3JRQt8GJavWAZOAdegSZQSePm/5Ex4Bj4AMrASJrwceAmEqoKkHM9aBLY"
			$s &= "AkqS6U0gkLp/lga0B6xH4LcCfQDmgRfZ72igORk8F9IDkiogkPwAmADuDN22vC/LvpQEnwMaCmgc"
			$s &= "/D6i7wBn8twGZm3wKeC9T3i+B9xcbWAh6fa7DvCu8S+QB+oWu09gURP7Iwd4Xb4Z7pHtUfiSdhYM"
			$s &= "OVTHo5EzMzE2AbAmOaBywGWihbajMfovKc1Tl5seAgPKaXlp0YXwkzQ63jTwZsT8SZPtmWTyB3by"
			$s &= "wjc2LNSnAAAAAElFTkSuQmCC"
		Case "Rename_Profile_Disabled"
			$s = "iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAACNklEQVR42u2VvWtTYRTGf+fWNC7S"
			$s &= "RatLFcTJ+jmKShdxKWKtTn4MRd73jQVR8j/UUWohXHJTGmhQN0VQtJ90EQSloIK6uDo5FhrJ9T0u"
			$s &= "KYSSXG9C42IeuNN9cp7fPTnveaGnnv53SSc/KpVKN1X1PnCyXuMjMG2trXQdIIqiAjDZtJhIaIyZ"
			$s &= "7BpAsVi8LiKPkzyqesM59yRtzaAtWpG7O+HpGAA4sUOejgF8Cs/vrgGIyHoK24duduDhDnk6AzDG"
			$s &= "vBCRqYQOTVlrX3Z9ERWLxVERuVcfOAE+AY/aDe8YoAPgvSIyD5wHnm9sbLh8Pr/5TwDm5ub2xXG8"
			$s &= "vO14LmcymUsTExPVXWkLFQqFA/39/aOqegY4BQwBA/Vj9xP4AbwXkTVjzLOG8BXgOPBVRCaBp6p6"
			$s &= "IY7jPPAgEaBcLu+O4/iaqjrgrKq26tjB+nPae78AEIbhYK1WWxGRY/UVPW+tXYuiaAm4paqHE/+C"
			$s &= "KIpGVLUiIkMpm/RLVa86516FYTjY19e3Cgw3XhPAEnAR2FTVc8659aYAs7Ozh7z3n4E97YaXSqX9"
			$s &= "qrqyLbxRmyJy2Riz1HIPqOrtNsIBTEP4akJ4VVXHtsKTAI60Ef7FWluZmZnJquoicLRVODDmnFv8"
			$s &= "6yYUkdSnQ1W/AWSz2ZGEm7Dqvb9irV1ItYpVNfWNFgTBlneg1XwA47lc7k2zl02/1HsfiogEQRCk"
			$s &= "6MC7pOEUkXFjzOuur+IoioaBtw2d+C4idxoHrqeemukPenHk0GQpeo0AAAAASUVORK5CYII="
		Case "Rename_Profile_Dark"
			$s = "iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABfElEQVR42u2WO07DQBCGZxESAQoa"
			$s &= "Xh0HQKLgAqEBiiAhUkak4hKIEuUESECTKgVHAEJKilAEJB5BFDTQQDoEijEC/NFsJMuK7d0gu/Lf"
			$s &= "+DGz8816Z3cskilTpgEEbAIt4Bv4AS6BclrwfcJ1kDS8RLxKSSbQNEigaRNTWSbQFZGxGDdHKTVu"
			$s &= "GnPI8iN4Bj6/NgFtE7gy8GklWQPrBjWwlvROqETAK2mdBQXgDHgFOkAj8Zn/M+FJ4Bj4AGrAaJrw"
			$s &= "KeA6sFQNIGcbaBbYAqq6D3QAF+gCT/qQ2gOKAfiNht4DS8CLft4xgeZ04zkHPIMd4AIFPXYauPXZ"
			$s &= "tvX7mn6uxsHzwDPmCsLvAnYPqOt7B1iMgs8B7wPCZ/rA/XKA5bjZ72Knsg/ejvD7BFZM1v7IAt7W"
			$s &= "Y0b6VHsQvmraC4YtNsiDvuZFZCHExxWRDaVU3TQBm47W850IsX+JSFEpdWoz00P9r2DSLS8ibD34"
			$s &= "SRon3jzw5lvzx9hqz5RJRP4ACe8xFkMNUZIAAAAASUVORK5CYII="
		Case "Rename_Profile_Dark_Disabled"
			$s = "iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAACX0lEQVR42u1WO2sUURg9ZyaDFso0"
			$s &= "JtpEQayMz8Ik4iON2IgYo5UoBESybpgdY36DYpXMY0XLkBR2Wokmm4Q0ooshIAEfiK2VVQoTIbnH"
			$s &= "ZiPLsruZWbM27oGBgXvmO2fm3u98A7TQwv8ONvKQ7/s3Jd0DcBwAJX0gGURRNNV0A7lc7jGAbNVi"
			$s &= "5JMwDLNp6tkp3/wGgEd1KKd6e3u/FovF5aQ1rTQGJHnbwWnYAIBj28Rp2IBJwNlopoGlBJzFZhoY"
			$s &= "27KtyLGmdUGxWPzS09PjADhfg/IgiqKnTTNQMjHf3d29SLIdwC6SPwG8JemnFW84CdNidHR0z/r6"
			$s &= "+qSkcwBe2LY9ND4+vvpPDHie105ytqI9Z1dWVi5PTEystSUtlM1m9zmOc0nSaQAnSHZKcktt9wPA"
			$s &= "dwDvJS3Ecfx8U9yyrDlJRwF8siwra4x5BuCC67r3ATysa2BwcHCn67rXJQ0BOCOJZYlXTt1fuk4C"
			$s &= "mAaATCbTQXJO0pFSd0wGQbCQy+UKAG5JOlh3CzzP6wMwRbIz4Uf6JelaHMcvM5lMh+M48yS7ylMa"
			$s &= "QAHARQCrlmWdDYJgqaqB4eHhA7ZtLwPYnVbc9/29xpi5CvFyrJK8EoZhAQCqboFt27dTiAPAnU1x"
			$s &= "SfMkD9fgrUnqj6KoUDcJSR5KIf4xiqIpz/N2SJoBUFOcZH8cxzNbRrGkxN1B8nPptq/OJFwDcDUM"
			$s &= "w+nKhba/nWiSNgDAsiy3ojP+nA9jzEA+n39dbbGt1q+VMYYkkwyrd/UOJ4CBfD7/qulRPDIy0mWM"
			$s &= "eVMKJwD4RvLu5mlvoYVa+A3vW+qHUrxYhQAAAABJRU5ErkJggg=="
		Case "Remove_Profile"
			$s = "iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABMUlEQVR42u3Wu0oDQRQG4C9GULw9"
			$s &= "gCDaaGVhp43YWPkG0UorEfI2Xhp9hNSWKkIUxEp7QUHELhFvaBKbTZfdzOKuIOwPP7vMObPnnzNn"
			$s &= "ziwFChTojzKquME3WtF7FQN/EbyGTgxreYvYSQje5XaeAq4DBFzlKeAtQMDrbwIM9rG3A74R5zOC"
			$s &= "oR7jH3gPFXgZkIF6j3kr+Irx/8RCaAYOsNjHZ7/HWBNPGO1ha6TZthKOElZ/+FfNaB2neI54gkrR"
			$s &= "o7NAKcE2iTUsYx7TGI/2vol73OIcx3jMQtAwNnAWne9OINtRjVRizn4QVvGQImgc76KspcIMXjII"
			$s &= "3mUDUyGBu1fpJsYyrK0JbKURMJtDgc+lEZDHT0U5jYCLHATU01zHu9FzKVR5AlrRgvaKNlvgX+AH"
			$s &= "F4WOzfTWlIwAAAAASUVORK5CYII="
		Case "Remove_Profile_Disabled"
			$s = "iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAB0UlEQVR42u2VsW4TQRCG///2JFAw"
			$s &= "yG6tSEkDUlAKOmgiGirKoDQUSNxxh0Thwk/ghyBYXmO5RLoiLT2RyAMkUCOQbKp4YwnZyL6dNElj"
			$s &= "HG6j8xWIG2mbndHOp39mZ4DSSvvfjVkBSZIoY8wbEYlJbgGgiHwlqQeDwX6r1bKFASRJokajUUJy"
			$s &= "d5lfRA6Gw+FeHgjvb05jzOurkgMAyd16vR7nUcDL8IeZEpJhkQBbWQ+IyP08AH6G36W2S2M6nc5a"
			$s &= "mqY3Fu+n0+m02WxOXBU4cSjB8eKd1voxyTPf908XT6VSMVrrB04KiEib5MMMhnd/1NXzxtbanwBu"
			$s &= "LYk/s9b+cvqGIsJut/seQHBFSC+O41eFDqKLej4nGQO4bLgvJHUURR/KWV7YLuj1evX5fP6U5A6A"
			$s &= "bZIbInIbgAAYA/hO8gTAoed5H8MwHOQG6Pf7N2ez2TOSsYjsuPbIBdQnkp3JZHLQaDR+XxtAa/0E"
			$s &= "QB/Aek5Vv5F8EUXRoTNAu93eVEodA6isqLRj3/e3gyD44bQLlFIvV5gcAO6kaRpcZxndLaDB7zkD"
			$s &= "iIi36uzWWuUMQPKoAAU+O6/jarX61hgDAI9IqjxZRSQVkaNarbZfjtnS/gk7B3VfpaOcBrfNAAAA"
			$s &= "AElFTkSuQmCC"
		Case "Remove_Profile_Dark"
			$s = "iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABQ0lEQVR42u2WvUrEQBSFz3WF9f8B"
			$s &= "BNFGKws7bRYbK99gtdJKhH0bfxp9hK0tVYRVECvtBQURu1VcFd18NmOXZCa7yYKQD0JCZjLnzL2X"
			$s &= "O5FKSko8ABWgAdwCP0DXPTeAoUGIN0mmWagJYBc/O0UauAkwcN2PhnkMdCSNetbomNl4rwaGPeNR"
			$s &= "wBpRgvkxSdWYoU8z+whNwVVAClox360C3wnzv4Cl0AgcSlr2zDmIefcq6VlSXGrakt5DI2DAccru"
			$s &= "jwbVjDaAM+DFXadAvWzTeWApYZ+WtC6pJmlR0qykSUm4InuQdCfpQtKJmT3lkesRYBM4ByLCiVyN"
			$s &= "1IFqr+JrwCP9cw/UsorPAW/kRxuYCdH+O0q3JE3kWFtTkrazGJgvoMAXshgo4qeiksXAZQEGWlmO"
			$s &= "4z13Xwl1nkLXbWi/bLMl/4JfV6QafW+A+/AAAAAASUVORK5CYII="
		Case "Remove_Profile_Dark_Disabled"
			$s = "iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAB20lEQVR42u2VP4gTURDGf7Ob4KJG"
			$s &= "yGGzi6CNwskVdqY5bKwsT7aVeCcRJBu2tkplmUA2pyiKvcUVNvYeeATLO2xsRMGkCt6B/yD7xiY2"
			$s &= "IZd9xyaFmA+2mZn35ttv5s3AEkv875CsgDAMXd/3HwA1YHV85gPwbGVlZbvZbJqFEQjD0A2C4JWq"
			$s &= "bkw9LLJTLpfDPCScWc4gCO4flxxAVTeGw2EtjwIzCRhjtjIlFNlaGAERWc26QFWv5iFQyPDb1HZq"
			$s &= "TK1WO+267qlJu+d5v9rt9k8rBYADCwX2J21RFN3wPO+wWCwOJ780Tb/FcXzNVoEnwPWZNXScx1PM"
			$s &= "R8AAODPFd2iM+W47B6TRaDwHNo/xv+h0Ovfy9ICbFdDr9V5XKpWPwPnxH/1Q1ffAwyRJHi1n+cJ2"
			$s &= "Qb1eDxzHuaWq68CaiFwESoCOm+wzcCAiu2mavul2u19zE6hWq16pVLotIjVg3WZZ/X2NwFtVfQrs"
			$s &= "JEny+8QEoii6KSIvgQs5Vf2kqneSJNm1JhDH8SVjzD5wdk6lPSoUCmutVuuL1S5Q1btzTA5wbjQa"
			$s &= "bZ5kGV1eQINfsSZgjHHmnV1VXWsCIrK3AAXeWa/jfr/f9X0foGIznjOQqureYDDYXo7ZJf4J/AHW"
			$s &= "75selJn+dQAAAABJRU5ErkJggg=="
		Case "Settings"
			$s = "iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABs0lEQVR42u2Xzy9DQRDHP5qmwqEO"
			$s &= "XBBCUkGEG9r4IyTi4tJ/RHuq/4ceXdqLRKJCgqQugrTiUFKpW6vqspKXze6+3fVaByaZy8z7zsy+"
			$s &= "nV8Lf52GPHGrwJIkuwWuBxH0AtABehJ3gJSrsZhHABtAXCGPC13fA1g06JajCiAGjGl0KwZ7axp5"
			$s &= "0uWwMaAEdIFDICPkm0BZcfcynwJbApMWNrrAsW3SZxVGLzSJp+MPgZHle2HOR4BHB0euXANGTQHk"
			$s &= "++j8m/dNjegJmLLMlRfgTNhYByYscXVgRqcsWJygK06RCOASQE7owvCFsAh3gTfbXyhRzoBrANu2"
			$s &= "pTivScaGdHKZEuIbGXcHTLo0onugqZBXgLYhgDZwrpC/A8+urbj3m1N3zvMKhkV1yLgHU+arkrDp"
			$s &= "mYSmPvIK7IQ5ty3DnKIM85ZleGC6mzow7dCIKoFGNG6JqwGzPnXcl1Y86GFUDxtGunF8KUbsT8dx"
			$s &= "1nYhKYuEOgosJGngxHEhyQQWkpLrVpTU6IoG50XXlUwX0SfQ0uhMu/+VRt4SNiPZiqueusgoJYaO"
			$s &= "/PvbPg+TKJ9mVeCGf3KkL5EOO0+bEtDnAAAAAElFTkSuQmCC"
		Case "Settings_Disabled"
			$s = "iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAADBElEQVR42u1XQUhUURQ9931pCIf8"
			$s &= "mistaxMWUWCghQS2tIKCiFm0aPXff7MSkkqIiT5IEEYGs3H+/BgKgmBokS5qI9QmsgwUi2oRBdXQ"
			$s &= "JhwoKTDn3zYjyPTezHzRWtRdfd7h3Xveu+fedz/wrxutZpPv+3sA7KxYfqOUerHuBDKZzA4hxCsA"
			$s &= "DRXQkhBil+M4b6P4E1EJCCF6NMEBoKFUKvVE9hf5yog6q2C71oSA53nC9/0mHRaG4e4q/vbqFtPp"
			$s &= "9CbP80RdGvA8T7S1tU0C6AMwEYbhSDKZfOL7/n4iugLgUI1DTQkhzjqO8zgIggPMPATgGIBJKWU/"
			$s &= "EXFVAkEQnGbmWyvXmHmGiPYYcq+zEjPPEVFXRYpOSSnvGAmMjo5ujMfjbwB0rFPZf2LmTqXUd60G"
			$s &= "Ghsbz65jcADYAuCMUYRElIzg7AuA+wAelL/rraJktSrI1eEjZOaUbdvtrusedV33iG3b7QAuAgjr"
			$s &= "2H+zlghPMvMNANoyZOaUUuqyDstmsykAw6YbIyJHSjletQ9IKe+W1ftB56S5ufmq6Wi2bY/o0sHM"
			$s &= "75h5b2VwYyOSUr4HUNRA04lEYtFEIJFILBLRc03evymlPkdtxfwnXl0tgbGxse0AWjRQdz6f32By"
			$s &= "lk6nYwC6NVBTLpfbWheBIAhOWpY1Y+gHrcVi8ZyJQCwWO8/MmzXQtqWlpdkgCE5UvZpsNjsMIFWr"
			$s &= "DAFcsm17ZFkP+Xx+Q7FYHCIir9YLS0SXpZQpE4FPANojNKJpIiIA3YaT68r4o1Kqw5SCTARhtQI4"
			$s &= "zMz99QZfnuiMGlhYWLhmqP+1sgKA60YCg4ODP4joombjLIBShEAlZp7R5P/CypdQWwWFQuE2gEdl"
			$s &= "sY2HYdjrum4XER0E8LiO4FNCiD6l1L4wDHsB3Cv7elj2XbtBeJ4nWlpa4gMDA181/X68POHobMJ1"
			$s &= "3eO6kWx+fn7B87zfHqsGA4EQwFdDGb1gZhOBOd2i7iCrnoqZ+fVqsLX8L3gK4KcG+mlZ1rO/9mtm"
			$s &= "WdZrx3Fe4r9FtF/GjxhpvPpjQQAAAABJRU5ErkJggg=="
		Case "Settings_Dark"
			$s = "iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAB8ElEQVR42u2Xz0tUURTHv2eQETcj"
			$s &= "VJu0kQLLImxnKf0RQbhp0/8QuGpmVvb/lMs2uhEEDYsKdBMhKi0qDIOC0eenRXfxmO69777Hm1rk"
			$s &= "d3nP+37P4Z0f91zpf4dVIQGzkm4OHO+a2buhRwxcB074EyfAdFm9RoUY7koa8ZyPONvQA5iJ2G7V"
			$s &= "EgDQAMYDnNsRvTsBvRbQSM1xA1gFMuA5sODO7wFrFGMDuO84804jA14ClhLAY4/odqDwQjh1nEE8"
			$s &= "irYhMCZpV9LUkJroQNKMmf0I1cDSEJ1L0hVJT2J/4FDSRKLYF0mbTmNO0qXUv2Bm7VD+lxPymwEd"
			$s &= "oJnjNYGusxVhuagIF4FvEYFOhNuN8D4DD1Jb8RqwFxBpRnhN980gPgCXkweRmX2UdOQxbZlZP3iz"
			$s &= "/ba98pi+m9mnsqOYv3HrhkbxVUkXPKa5ghSMuo4YxDjQTs3/InBUsQh7Ed5X4GGR89Q27HrasJfY"
			$s &= "hs9ig+hA0mSJQbSVG0QXE3n7ZjZVpY/rQudfXkaHkm4ELyMz+ymp5yG+kZSVcJRJeu05f5p3HltI"
			$s &= "1lxBvcgtJPPAesmFZCG3kKyW3YpaAdtKxPlK2ZUsNIrPzOw4EF9s938b0Ds2s7O6tuKdirbaHibT"
			$s &= "QN/z+/tVHiZ1Ps12zOy9zlESvwB6OKDW+wX0GwAAAABJRU5ErkJggg=="
		Case "Settings_Dark_Disabled"
			$s = "iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAADBUlEQVR42u1XO2gVQRQ9M7vECGJ4"
			$s &= "u+mi0UZUJEKERAmCllFBQVJZWEmwyLxNgh+QFxwQQSLyXma30CCiINhYmBTaCNqIX1CMmBSi4Acb"
			$s &= "s4KKPkx2rs0K8pzZ7NNEC73VMoe598zMuZ8F/nVjv7Kpr6+vzXGcNT+uJUkyFUXRxIITKBaLqwA8"
			$s &= "BeDWQLOO46wtl8vP6vHH6yVARJ2G4ADgaq076/VXNwHG2OoMeO28EJBS8t7e3iYLgXU2Z1rr9aZ1"
			$s &= "IcRSKSXPpQEpJY/j+DqALUQ07jjOcKVSuR0EwUat9QnG2NY5DnVHa30giqJbQohNAA4zxnYCuK6U"
			$s &= "6gZAmQSCINhLRBdqlh8CaLO8vckSAI8BtNfoZ08YhpesBAYGBhYnSTIFoHWB0v51tVpdPTo6+tmo"
			$s &= "gSRJDixgcABY1tjYOJAlwv11OHsH4Cpj7Fr6ndf2Wwkwxs7lcKABlDzPa1FK7RgZGdnueV4LEQ2l"
			$s &= "2FxpfD5ThEKIHs75WSJqsvgoKaWOW9KtxBg7lnFj+5RSY5l1IAzDy0mStAN4aXLied5J2+l83x+2"
			$s &= "PMdzzvn62uDWQhRF0QsA7w3Xd19K+dVGIMUeGKCPlUrlbb2lmP5E1zUS6O/vXwnAMzSiDillg82Z"
			$s &= "EGIRgA4D1DQ4OLg8FwEhRI/W+qGlHjTHcXwwQ+GHAPgGaMXs7OwjIcTuzKsJguAYEZXmSkMiOur7"
			$s &= "/vB3PUgpG+I4PgxA5uiwx5VSJSOBYrH4GkBL3kLEGLtPRCy9dj/nPPEqDMNW4xMQ0ek6hNVMRNsA"
			$s &= "dOcNnj7TGasGXNc9Zcn/+bI31Wq1bCVQLpe/MMaGDBsfpS02ryVpC689/ZEfO6ExCwqFwkUiupnW"
			$s &= "9THOeZdSqp2INjPGbuUIfkdrvUUptYFz3kVEV1JfNwqFwsVcBUJKyaenp5eEYfjBkKZj6YRjEth4"
			$s &= "GIa7TCOZ7/ufpJQ/NSvXQkAD+GAR0QQAIwHO+WPTuukgvzOWT2bAkws+lruuexfAjAGa4Zzf+2u/"
			$s &= "ZkQ0qZR6gv9Wp30DST4q+au+xXAAAAAASUVORK5CYII="
	EndSwitch
	Return $s
EndFunc
#EndRegion Profile action icons

#Region Embedded Readme
; The text of Readme.txt, built into the program (shown by the ? button of the Associations window).
; Nothing is written to a file.  The text is kept here only (there is no separate Readme.txt).
Func _ReadmeText()
	Local $s = ""
	$s &= "==========" & @CRLF
	$s &= "README.TXT" & @CRLF
	$s &= "==========" & @CRLF
	$s &= "" & @CRLF
	$s &= "FileAssociator Portable  (version 3.0.1.0)   (formerly PortableFileAssociator)" & @CRLF
	$s &= "Take your file associations with you.  Open local files with your portable applications." & @CRLF
	$s &= "Version 3.0.1.0 wraps translated button captions and localizes the main window title." & @CRLF
	$s &= "Per-machine association snapshots, portable app-local environment forwarding, Unicode language packs," & @CRLF
	$s &= "and Windows 7-11 Light and Dark themes are also supported." & @CRLF
	$s &= "" & @CRLF
	$s &= "Owner / Trademark:  ShihabUddinX" & @CRLF
	$s &= "Original work by Erik Pilsits." & @CRLF
	$s &= "" & @CRLF
	$s &= "" & @CRLF
	$s &= "Main Window:" & @CRLF
	$s &= "============" & @CRLF
	$s &= "Add File Associations    = Writes all enabled associations of the active profile to the registry (HKCU only)." & @CRLF
	$s &= "" & @CRLF
	$s &= "Remove File Associations = Removes them again and restores what was backed up." & @CRLF
	$s &= "" & @CRLF
	$s &= "Configuration:" & @CRLF
	$s &= "   Associations = Opens the association editor (context-menu entries)." & @CRLF
	$s &= "   File Types   = Opens the file type editor (icons, defaults, ""New"" menu)." & @CRLF
	$s &= "   SendTo       = Opens the SendTo editor." & @CRLF
	$s &= "" & @CRLF
	$s &= "System Restore:" & @CRLF
	$s &= "   Create System Restore Point = Creates a Windows restore point (see ""System Restore"" below)." & @CRLF
	$s &= "" & @CRLF
	$s &= "Profile  = Profile selection and the profile buttons (see ""Profile"" below)." & @CRLF
	$s &= "" & @CRLF
	$s &= "Settings = The gear icon at the bottom right opens the Settings window: theme, start and exit options," & @CRLF
	$s &= "           update check, splash screen (see ""Settings"" below)." & @CRLF
	$s &= "" & @CRLF
	$s &= "Version  = The version number (ie v3.0.1.0) is shown at the bottom left of the main window.  It is also the" & @CRLF
	$s &= "           file version of FileAssociatorPortable.exe." & @CRLF
	$s &= "" & @CRLF
	$s &= "Owner    = ShihabUddinX (owner and trademark).  Also written in the file properties of" & @CRLF
	$s &= "           FileAssociatorPortable.exe (Company, Legal copyright, Legal trademarks).  Original work by" & @CRLF
	$s &= "           Erik Pilsits." & @CRLF
	$s &= "" & @CRLF
	$s &= "" & @CRLF
	$s &= "Associations:" & @CRLF
	$s &= "=============" & @CRLF
	$s &= "The Associations button opens a list of all associations of the active profile (columns Name with the icon of" & @CRLF
	$s &= "the entry, Group, Targets, Options, State).  Select an entry and use the buttons below the list:" & @CRLF
	$s &= "" & @CRLF
	$s &= "Add    = Opens the ""Add Association"" window to create a new association." & @CRLF
	$s &= "Delete = Deletes the selected association (asks first).  The last association cannot be deleted." & @CRLF
	$s &= "Edit   = Opens the ""Edit Association"" window for the selected entry.  A double-click on an entry does the same." & @CRLF
	$s &= "Groups... = Opens the group manager (see Groups below)." & @CRLF
	$s &= "Close  = Closes the list." & @CRLF
	$s &= "?      = Opens this Readme." & @CRLF
	$s &= "" & @CRLF
	$s &= "The Add / Edit window groups the details of one association:  General (name, extensions), Also add to" & @CRLF
	$s &= "(Files, Folders, Drives, Recycle Bin, Background), Options (Disabled, Single file type, Run as Admin)," & @CRLF
	$s &= "Context menu (title, icon) and Commands (Command, Drive Command, Folder Command).  The Group drop-down puts" & @CRLF
	$s &= "the entry in a group (see Groups below).  Save stores the" & @CRLF
	$s &= "association and returns to the list, Cancel closes the window without saving.  The name can be changed" & @CRLF
	$s &= "in Edit (the entry is renamed).  If another association already has that name you are asked before it is" & @CRLF
	$s &= "overwritten.  The fields are:" & @CRLF
	$s &= "" & @CRLF
	$s &= "Association Name = The name of the association as recorded in the GUI list and INI file." & @CRLF
	$s &= "                   It cannot include the characters ',' or '*' and cannot start with '@'." & @CRLF
	$s &= "" & @CRLF
	$s &= "Associated Types = File extensions only, separated by the | (pipe) character, ie txt|log|ini" & @CRLF
	$s &= "                   (do not include the period [.]).  The extension entry is added to that specific file" & @CRLF
	$s &= "                   extension.  'exe' and 'com' add an entry to program files without changing their" & @CRLF
	$s &= "                   normal open action." & @CRLF
	$s &= "" & @CRLF
	$s &= "                   This box is disabled while ""Files"" is ticked (see below)." & @CRLF
	$s &= "" & @CRLF
	$s &= "Also add to      = Tick boxes for the special targets:" & @CRLF
	$s &= "" & @CRLF
	$s &= "                   Files       -> all files, any extension ('*' wildcard)  (HKCU\Software\Classes\*\shell)" & @CRLF
	$s &= "                                  The Associated Types box is disabled, because Files already covers" & @CRLF
	$s &= "                                  every file." & @CRLF
	$s &= "                   Folders     -> all folders (HKCU\Software\Classes\Directory\shell)" & @CRLF
	$s &= "                                  Folders can have their own optional ""Folder Command""." & @CRLF
	$s &= "                   Drives      -> all drives (HKCU\Software\Classes\Drive\shell)" & @CRLF
	$s &= "                                  Drives can have their own optional ""Drive Command""." & @CRLF
	$s &= "                   Recycle Bin -> the Recycle Bin" & @CRLF
	$s &= "                   Background  -> the empty space of a folder window and of the Desktop, like" & @CRLF
	$s &= "                                  ""Open Terminal here""" & @CRLF
	$s &= "                                  (HKCU\Software\Classes\Directory\Background\shell)" & @CRLF
	$s &= "" & @CRLF
	$s &= "                   Any combination can be ticked, together with file extensions." & @CRLF
	$s &= "" & @CRLF
	$s &= "                   NOTE:  Older INI files that listed drives, files, folders, recycle or background in the" & @CRLF
	$s &= "                          Associated Types box are converted automatically when the profile is loaded:" & @CRLF
	$s &= "                          the word is removed from the box and the matching tick box is set.  If 'files'" & @CRLF
	$s &= "                          was used, the extension list is dropped (Files covers every file).  An" & @CRLF
	$s &= "                          association that was only for drives keeps its old command as the Drive Command." & @CRLF
	$s &= "                          These words can no longer be typed into the Associated Types box." & @CRLF
	$s &= "" & @CRLF
	$s &= "Single file type = Show the association only when ONE item is selected.  When several items are selected" & @CRLF
	$s &= "                   the entry is hidden in the context menu.  Works for Files, Folders, Drives and file extensions" & @CRLF
	$s &= "                   (ie iso).  Unchecked = the entry is shown for single and multiple selection." & @CRLF
	$s &= "                   (Not used by Recycle Bin and Background.  The setting applies to every" & @CRLF
	$s &= "                   target of the association; use two associations if you need different behaviour.)" & @CRLF
	$s &= "" & @CRLF
	$s &= "Run as Admin = Starts the command with administrator rights (Windows asks for confirmation, UAC), for" & @CRLF
	$s &= "               programs that need admin access.  Unchecked = the command runs normally." & @CRLF
	$s &= "               Works for Files, Folders, Drives, Background and file extensions.  Not used by Recycle Bin." & @CRLF
	$s &= "               The setting applies to every target of the association; use two associations if you need" & @CRLF
	$s &= "               different behaviour." & @CRLF
	$s &= "               Admin entries do not start your program directly.  They start FileAssociatorPortable.exe" & @CRLF
	$s &= "               (internal parameters multi_open_admin / bg_open_admin), which then starts the program" & @CRLF
	$s &= "               elevated.  So FAP must stay at the same place while associations are active." & @CRLF
	$s &= "" & @CRLF
	$s &= "Title = File Association Name as it will appear in the file's context menu (make sure it is UNIQUE so" & @CRLF
	$s &= "        it does not conflict with local entries)." & @CRLF
	$s &= "" & @CRLF
	$s &= "Context-menu icon = Optional icon shown next to the entry (.ico, .exe or .dll).  Relative paths are portable." & @CRLF
	$s &= "Icon index        = Icon number inside a multi-icon file.  Usually 0 for .ico files." & @CRLF
	$s &= "" & @CRLF
	$s &= "Disabled = Check this box to disable the current association." & @CRLF
	$s &= "" & @CRLF
	$s &= "Command = Command line to execute.  The application path must be surrounded by "" (double quotes) if it" & @CRLF
	$s &= "          contains spaces and cannot use environment variables.  Use these tokens (placeholders) for the" & @CRLF
	$s &= "          clicked-on item(s):" & @CRLF
	$s &= "" & @CRLF
	$s &= "          %1   = path of the clicked-on file, folder or drive.  Explorer starts one run per selected item." & @CRLF
	$s &= "                 Example -  ""X:\PortableApps\App Path\app.exe"" ""%1""" & @CRLF
	$s &= "" & @CRLF
	$s &= "          %%1  = ALL selected items in ONE run, each one in quotes." & @CRLF
	$s &= "                 Example -  ""X:\FastCopy\FastCopy.exe"" %%1" & @CRLF
	$s &= "                 With three files selected this runs:  FastCopy.exe ""file1"" ""file2"" ""file3""" & @CRLF
	$s &= "                 Notes:  Explorer starts one process per selected item, so FAP registers a small" & @CRLF
	$s &= "                 wrapper (FileAssociatorPortable.exe multi_open ...).  The wrapper processes collect their" & @CRLF
	$s &= "                 files and the first one starts your command (it waits about 1.5 seconds for the other" & @CRLF
	$s &= "                 files).  Files are passed in name order, like Explorer's default sort.  Very long" & @CRLF
	$s &= "                 selections are split into several runs (about 30000 characters per command line)." & @CRLF
	$s &= "                 %%1 works for Files, Folders, Drives and file extensions.  With Folders or Drives it" & @CRLF
	$s &= "                 passes all selected folders / drives in one run.  A drive root such as E:\ is passed" & @CRLF
	$s &= "                 safely (as ""E:\\""), so the closing quote is not swallowed." & @CRLF
	$s &= "                 The command is started with ShellExecute, so programs that need administrator rights" & @CRLF
	$s &= "                 (for example FastCopy) show the normal Windows confirmation (UAC) instead of failing" & @CRLF
	$s &= "                 silently.  Tick ""Run as Admin"" to always start the command elevated." & @CRLF
	$s &= "" & @CRLF
	$s &= "          %V   = the current folder.  Meant for Background (and also works for folders)." & @CRLF
	$s &= "                 Example -  ""wt.exe"" -d ""%V""      or      cmd.exe /k cd /d ""%V""" & @CRLF
	$s &= "                 Notes:  The command is started inside that folder.  A drive root such as C:\ is passed" & @CRLF
	$s &= "                 safely (as ""C:\\""), so terminals do not fail on the trailing backslash.  For Background" & @CRLF
	$s &= "                 %V, %1 and %%1 all mean ""this folder""." & @CRLF
	$s &= "                 When ""Run as Admin"" is ticked, %1 commands of Files, Folders and Drives are started the" & @CRLF
	$s &= "                 same way (through FAP) and %V / %1 mean ""the clicked-on item""." & @CRLF
	$s &= "" & @CRLF
	$s &= "          NOTE:  FAP must stay at the same place while associations are active, because %%1 and" & @CRLF
	$s &= "                 Background entries start FileAssociatorPortable.exe." & @CRLF
	$s &= "" & @CRLF
	$s &= "          The Command box is disabled when only Folders and / or Drives are ticked (no Files, Recycle Bin," & @CRLF
	$s &= "          Background or extensions).  Then each ticked Folders / Drives box must have its own Folder" & @CRLF
	$s &= "          Command / Drive Command.  Otherwise the Command is needed." & @CRLF
	$s &= "" & @CRLF
	$s &= "Folder Command = Command used for folders.  Enabled only when Folders is ticked." & @CRLF
	$s &= "                 Use %1 for the folder (one run per folder) or %%1 for all selected folders in one run." & @CRLF
	$s &= "Drive Command  = Command used for drives.  Enabled only when Drives is ticked." & @CRLF
	$s &= "" & @CRLF
	$s &= "          If a Folder Command / Drive Command is empty and the association also has other targets" & @CRLF
	$s &= "          (Files, Recycle Bin, Background or extensions), folders / drives simply use the Command." & @CRLF
	$s &= "          Fill them in when folders or drives need a different command line." & @CRLF
	$s &= "" & @CRLF
	$s &= "          Examples -" & @CRLF
	$s &= "          * Only Folders ticked, Folder Command filled in:  the Command box is disabled and only the" & @CRLF
	$s &= "            Folder Command is used." & @CRLF
	$s &= "          * Only Drives ticked, Drive Command filled in:  the Command box is disabled and only the" & @CRLF
	$s &= "            Drive Command is used." & @CRLF
	$s &= "          * Only Folders ticked, Folder Command empty:  Save shows an error, a Folder Command is needed." & @CRLF
	$s &= "          * Folders + Drives + Background ticked:  Command is used for Background; folders and drives" & @CRLF
	$s &= "            use their own command if one is entered, otherwise the Command." & @CRLF
	$s &= "" & @CRLF
	$s &= "          A drive path such as E:\ ends with a backslash, so write %1 or %V WITHOUT quotes in the" & @CRLF
	$s &= "          Drive Command:  ""..."" would turn  ""E:\""  into an escaped quote and many programs fail." & @CRLF
	$s &= "" & @CRLF
	$s &= "          Example (the same portable terminal for folders, background and drives) -" & @CRLF
	$s &= "          Command       = ""E:\PortableApps\TerminalPortable\TerminalPortable.exe"" -d ""%1""" & @CRLF
	$s &= "          Drive Command = ""E:\PortableApps\TerminalPortable\TerminalPortable.exe"" -d %1" & @CRLF
	$s &= "                          (or  ... -d %V )" & @CRLF
	$s &= "          Folder Command = ""E:\PortableApps\TerminalPortable\TerminalPortable.exe"" -d ""%1""" & @CRLF
	$s &= "" & @CRLF
	$s &= """..."" (next to each command box) = Browse for the program.  Inserts ""%V"" in the Command when Background" & @CRLF
	$s &= "                          is the only target, ""%1"" otherwise.  In the Folder Command it inserts ""%1""." & @CRLF
	$s &= "                          In the Drive Command it inserts %1." & @CRLF
	$s &= "" & @CRLF
	$s &= "Save = Save the association and return to the list.  Asks before overwriting another association that" & @CRLF
	$s &= "       has the same name." & @CRLF
	$s &= "" & @CRLF
	$s &= "Cancel = Close the Add / Edit window without saving.  The close button (X) of that window does the same." & @CRLF
	$s &= "" & @CRLF
	$s &= "? = Opens this Readme in a window.  The Readme is built into the program, no Readme file is needed." & @CRLF
	$s &= "" & @CRLF
	$s &= "Groups:" & @CRLF
	$s &= "=======" & @CRLF
	$s &= "Entries can be put in a group.  A group has a name and an icon.  All entries of a group are shown in ONE" & @CRLF
	$s &= "submenu of the context menu with the name and the icon of the group; entries without a group are shown" & @CRLF
	$s &= "directly in the context menu." & @CRLF
	$s &= "" & @CRLF
	$s &= "Groups... (list window or Add / Edit window) = Opens the group manager: a list of the groups (icon, name, number" & @CRLF
	$s &= "        of entries) with Add, Delete, Edit and Close.  In Add / Edit a group gets its name and an optional icon" & @CRLF
	$s &= "        (.ico, .exe or .dll, with Browse and an icon index).  Renaming a group moves its entries to the new" & @CRLF
	$s &= "        name.  Deleting a group does not delete its entries, they are shown directly again." & @CRLF
	$s &= "Group = Drop-down of the Add / Edit window: (none) or one of the groups." & @CRLF
	$s &= "" & @CRLF
	$s &= "Notes:  The submenu is used for every target of the entry (files, folders, drives, background, recycle bin and" & @CRLF
	$s &= "        file extensions).  Entries of different associations can share a group.  For a file extension an entry" & @CRLF
	$s &= "        in a group has no default (double-click) action, because the double-click action needs a verb that is" & @CRLF
	$s &= "        not in a submenu; it is not offered under ""Default FAP Association"" of the File Types window." & @CRLF
	$s &= "        The submenu is only shown for several selected items when at least one of its entries is not" & @CRLF
	$s &= "        'Single file type'." & @CRLF
	$s &= "        Groups are stored in the association INI as [@group:<name>] (icon=<path,index>), the group of an" & @CRLF
	$s &= "        association as group=<name>, so profiles (Clone, Rename) keep their groups." & @CRLF
	$s &= "" & @CRLF
	$s &= "" & @CRLF
	$s &= "Associations are stored in Data\settings\<profile>_assoc.ini, one section per association:" & @CRLF
	$s &= "" & @CRLF
	$s &= "    [My Association]" & @CRLF
	$s &= "    mode=iso|img" & @CRLF
	$s &= "    files=1" & @CRLF
	$s &= "    folders=1" & @CRLF
	$s &= "    drives=1" & @CRLF
	$s &= "    recycle=1" & @CRLF
	$s &= "    background=1" & @CRLF
	$s &= "    title=Open with MyApp" & @CRLF
	$s &= "    command='""..\MyApp\MyApp.exe"" ""%1""'" & @CRLF
	$s &= "    foldercommand='""..\MyApp\MyApp.exe"" ""%1""'" & @CRLF
	$s &= "    drivecommand='""..\MyApp\MyApp.exe"" %1'" & @CRLF
	$s &= "    icon=..." & @CRLF
	$s &= "    disabled=4" & @CRLF
	$s &= "    single=1" & @CRLF
	$s &= "    admin=1" & @CRLF
	$s &= "" & @CRLF
	$s &= "'mode' holds the file extensions only.  The keys files, folders, drives, recycle, background, single and" & @CRLF
	$s &= "admin are only present when the tick box is checked (=1).  'foldercommand' and 'drivecommand' are only" & @CRLF
	$s &= "present when a Folder Command / Drive Command is set." & @CRLF
	$s &= "" & @CRLF
	$s &= "NOTE:  Older INI files where a folders-only association kept its command in 'command' are converted" & @CRLF
	$s &= "       automatically when the profile is loaded: the command becomes the 'foldercommand'.  If Drives was" & @CRLF
	$s &= "       ticked as well and there is no Drive Command, the same command is used as 'drivecommand'." & @CRLF
	$s &= "" & @CRLF
	$s &= "" & @CRLF
	$s &= "File Types:" & @CRLF
	$s &= "===========" & @CRLF
	$s &= "The File Types button opens a list of the file types (extensions) of the associations.  The columns are File Type" & @CRLF
	$s &= "(with its icon), Association, Default FAP Association, Icon and Options (Hide ext, Host, New menu); a Global Icon or" & @CRLF
	$s &= "Global Default of an association is shown as such.  Select a file type and use Edit.  Above the list:" & @CRLF
	$s &= "" & @CRLF
	$s &= "Association = Filter the list of file types by association name.  Choose All to show every extension." & @CRLF
	$s &= "" & @CRLF
	$s &= "Global Icon = One icon for ALL file types of the SELECTED association.  The box and the icon file, index and ""...""" & @CRLF
	$s &= "        button next to it are only available when a single association is selected in the Association list" & @CRLF
	$s &= "        (not for ""All associations"").  While Global Icon is on, no separate icon can be chosen for these file" & @CRLF
	$s &= "        types (Iconfile, Index and the icon button of the file type are locked and the preview shows the global" & @CRLF
	$s &= "        icon).  It does not change the icon settings of the single file types: switch it off and they are" & @CRLF
	$s &= "        available again.  It is saved with Done and used instead of the own icon when the" & @CRLF
	$s &= "        associations are added.  If a file type is in two associations, the Global Icon of an association that" & @CRLF
	$s &= "        has it switched on is used.  Stored in the association INI as globalicon=<path,index> and" & @CRLF
	$s &= "        globaliconon=1." & @CRLF
	$s &= "" & @CRLF
	$s &= "Global Default FAP Association = The SELECTED association becomes the Default FAP Association (double-click" & @CRLF
	$s &= "        action) of ALL its file types.  The box is only available when a single association is selected in the" & @CRLF
	$s &= "        Association list (not for ""All associations"") and not for an association that is in a group (an entry in" & @CRLF
	$s &= "        a group has no default action).  While it is on, no separate Default FAP Association can be chosen for" & @CRLF
	$s &= "        these file types (the Default FAP Association of the file type is locked and shows the association).  It does not change" & @CRLF
	$s &= "        the Default FAP Association settings of the single file types: switch it off and they are available" & @CRLF
	$s &= "        again.  It is saved with Done and used instead of the own setting when the associations are" & @CRLF
	$s &= "        added.  If a file type is in two associations, the association that has it switched on is used." & @CRLF
	$s &= "        Stored in the association INI as globaldefault=1." & @CRLF
	$s &= "" & @CRLF
	$s &= "Edit = Opens the ""Edit File Type"" window for the selected file type.  A double-click on a file type does the" & @CRLF
	$s &= "       same.  The settings of the window (all below) belong to that one file type." & @CRLF
	$s &= "" & @CRLF
	$s &= "Done = Saves the Global Icon / Global Default FAP Association of the selected association, closes the window and" & @CRLF
	$s &= "       prompts to apply changes if any have been made while the associations are active." & @CRLF
	$s &= "" & @CRLF
	$s &= "Close button (X) = Works like Cancel: the window is closed without saving the Global settings, without applying" & @CRLF
	$s &= "       anything and without asking." & @CRLF
	$s &= "" & @CRLF
	$s &= "The Edit File Type window:" & @CRLF
	$s &= "--------------------------" & @CRLF
	$s &= "File Type = The file type (extension) that is edited." & @CRLF
	$s &= "" & @CRLF
	$s &= "Default FAP Association = Default FAP association for the selected extension (dbl-click action)." & @CRLF
	$s &= "" & @CRLF
	$s &= "Hide Extension = Prevent the selected extension from being displayed in Explorer." & @CRLF
	$s &= "" & @CRLF
	$s &= "Copy Host Associations = Copy the file type associations already present on the host computer for the" & @CRLF
	$s &= "                         selected extension." & @CRLF
	$s &= "" & @CRLF
	$s &= "Host Precedence = If host default association exists, it will take precedence over the FAP default." & @CRLF
	$s &= "" & @CRLF
	$s &= "Iconfile = The file to extract the icon from.  This can be an .exe, .dll, or .ico file.  Used when a" & @CRLF
	$s &= "           Host computer association is not the default action." & @CRLF
	$s &= "" & @CRLF
	$s &= "Index = The index of the embedded icon in a multi-icon resource.  Locate the desired icon with the arrow" & @CRLF
	$s &= "        buttons or type the index in the input box.  .ico files do not use an index, leave it set to 0." & @CRLF
	$s &= "" & @CRLF
	$s &= "        NOTE:  The index in the dialog will not exactly match the index used by Windows, however the" & @CRLF
	$s &= "               correct Windows index will be saved and written to the registry." & @CRLF
	$s &= "" & @CRLF
	$s &= "Show in New menu in context menu = Adds the file type to Explorer's right-click > New submenu." & @CRLF
	$s &= "" & @CRLF
	$s &= "New menu name = Name shown under right-click > New.  Default: FAP_<extension> File." & @CRLF
	$s &= "" & @CRLF
	$s &= "Use template file = New items are created from a template instead of an empty file.  FAP looks for the" & @CRLF
	$s &= "                    exact filename  Data\newitems\<EXTENSION IN CAPITALS>.<extension>  (ie Data\newitems\TXT.txt)." & @CRLF
	$s &= "                    A message appears if the file is missing.  The host's own ""New"" entry for the extension" & @CRLF
	$s &= "                    is backed up and restored when the associations are removed." & @CRLF
	$s &= "" & @CRLF
	$s &= "Save = Save the changes of the file type and return to the list." & @CRLF
	$s &= "" & @CRLF
	$s &= "Cancel = Close the Edit window without saving.  The close button (X) of that window does the same." & @CRLF
	$s &= "" & @CRLF
	$s &= "" & @CRLF
	$s &= "For new file extensions, the icon will initially be set to the first association defined in the INI file" & @CRLF
	$s &= "which is associated with the extension." & @CRLF
	$s &= "" & @CRLF
	$s &= "When selecting a host default, FAP first looks to see if one is explicitly defined.  If so this association" & @CRLF
	$s &= "is used.  If not, FAP searches for a registry verb named 'open' and uses this association." & @CRLF
	$s &= "" & @CRLF
	$s &= "FAP's behavior when applying the default association and icon depends on several factors:" & @CRLF
	$s &= "" & @CRLF
	$s &= "1)  A FAP default association is selected:" & @CRLF
	$s &= "a)  Host Precedence is selected:  If a host default association exists it will be set as the default and the" & @CRLF
	$s &= "host DefaultIcon will be used.  If a DefaultIcon does not exist, the FAP icon will be used.  If a host default" & @CRLF
	$s &= "is not found, the FAP default association and DefaultIcon will be used.  If no default is found and no FAP" & @CRLF
	$s &= "default is set, then the OS will decide what association to use and the FAP icon will be used." & @CRLF
	$s &= "b)  Host Precedence is not selected:  The default action for this extension will be set to the selected" & @CRLF
	$s &= "FAP association.  The DefaultIcon will be set to the user-defined icon from this dialog." & @CRLF
	$s &= "" & @CRLF
	$s &= "2)  No FAP default association is selected:" & @CRLF
	$s &= "a)  Copy Host Associations is selected:  If a host default association exists it will be set as the default" & @CRLF
	$s &= "and the host DefaultIcon will be used.  If a DefaultIcon does not exist, the FAP icon will be used." & @CRLF
	$s &= "If no host default action is found, then the OS will decide what action to use as the default.  The FAP" & @CRLF
	$s &= "defined icon will be used." & @CRLF
	$s &= "b)  Copy Host Associations is not selected:  No default action is defined and the OS will decide.  The FAP" & @CRLF
	$s &= "defined icon will be used." & @CRLF
	$s &= "" & @CRLF
	$s &= "" & @CRLF
	$s &= "SendTo:" & @CRLF
	$s &= "=======" & @CRLF
	$s &= "Shortcuts defined here will show up in the system's 'Send to ->' context menu." & @CRLF
	$s &= "" & @CRLF
	$s &= "ListView = Lists the currently defined shortcut names and targets.  Drag-and-drop files / folders onto this" & @CRLF
	$s &= "           control to add new shortcuts (you are asked for a shortcut name and optional parameters)." & @CRLF
	$s &= "" & @CRLF
	$s &= "Add... = Add a shortcut by browsing to it." & @CRLF
	$s &= "" & @CRLF
	$s &= "Remove = Remove a shortcut from the listview." & @CRLF
	$s &= "" & @CRLF
	$s &= "Clear = Clear all shortcuts from the listview." & @CRLF
	$s &= "" & @CRLF
	$s &= "Save = Save the current settings." & @CRLF
	$s &= "" & @CRLF
	$s &= "Done = Close the dialog (asks to save unsaved changes)." & @CRLF
	$s &= "" & @CRLF
	$s &= "Close button (X) = Works like Cancel: the window is closed without saving and without asking (unsaved" & @CRLF
	$s &= "       changes are lost)." & @CRLF
	$s &= "" & @CRLF
	$s &= "" & @CRLF
	$s &= "Profile:" & @CRLF
	$s &= "========" & @CRLF
	$s &= "Profile settings are stored per profile (Data\settings\<profile>_assoc.ini, _state.ini, _types.ini," & @CRLF
	$s &= "_sendto.ini)." & @CRLF
	$s &= "" & @CRLF
	$s &= "Whether a profile's associations are active is tracked separately for each computer in" & @CRLF
	$s &= "Data\Machine\data-<computername>.ini. This prevents using the portable drive on another computer from" & @CRLF
	$s &= "making FAP think that the first computer's associations are already active there. On the first run after" & @CRLF
	$s &= "upgrading, an existing shared state is attributed to the first computer that loads that profile." & @CRLF
	$s &= "When associations are added, FAP also saves that computer's applied association, file-type and SendTo INI" & @CRLF
	$s &= "files under Data\Machine\Snapshots\<computername>\. Removing associations uses those snapshots, so it can" & @CRLF
	$s &= "remove entries that were later deleted or changed in the shared profile." & @CRLF
	$s &= "" & @CRLF
	$s &= "Dropdown = Displays the active profile.  Switch profiles by choosing a new one." & @CRLF
	$s &= "" & @CRLF
	$s &= "New    = Create a new profile (the name is asked in a window that follows the theme)." & @CRLF
	$s &= "" & @CRLF
	$s &= "Clone  = Create a copy of an existing profile." & @CRLF
	$s &= "" & @CRLF
	$s &= "Rename = Rename the active profile." & @CRLF
	$s &= "" & @CRLF
	$s &= "Remove = Remove the active profile.  This action cannot be undone." & @CRLF
	$s &= "" & @CRLF
	$s &= "The last used profile is stored as 'active' in 'Data\settings\profile.ini'." & @CRLF
	$s &= "" & @CRLF
	$s &= "The profile buttons are icons (New, Clone, Rename, Remove).  They are shown greyed out and cannot be used" & @CRLF
	$s &= "while the associations are active." & @CRLF
	$s &= "" & @CRLF
	$s &= "" & @CRLF
	$s &= "Settings:" & @CRLF
	$s &= "=========" & @CRLF
	$s &= "Click the gear icon at the bottom right of the main window (or 'Settings' in the tray menu).  Done saves the" & @CRLF
	$s &= "options, Cancel and the close button (X) discard the changes (language and theme are previewed and undone by Cancel)." & @CRLF
	$s &= "They are stored in 'Data\settings\settings.ini' ([settings] section), the" & @CRLF
	$s &= "splash screen option in 'FileAssociatorPortable.ini' next to the exe.  The profile files only keep profile data" & @CRLF
	$s &= "('Data\settings\profile.ini' has [profile] active=<last used profile>)." & @CRLF
	$s &= "" & @CRLF
	$s &= "Theme = System / Light / Dark (Windows 7 to Windows 11)." & @CRLF
	$s &= "        System = Follow the Windows app theme (light or dark)." & @CRLF
	$s &= "        Light  = Always light." & @CRLF
	$s &= "        Dark   = Always dark.  Buttons, checkboxes and combo boxes are custom-drawn on Windows 7 to 11;" & @CRLF
	$s &= "                 title bars, system menus and Windows-owned dialogs may still use the Windows theme." & @CRLF
	$s &= "        settings.ini:  theme=system | light | dark" & @CRLF
	$s &= "" & @CRLF
	$s &= "Language = Loads locale-coded language packs from the runtime language folder.  PortableApps.comLocaleglibc is read at startup." & @CRLF
	$s &= "        Source packs live in the repository Languages folder; compiled apps load extra packs from App\Languages." & @CRLF
	$s &= "        Languages\en_US.ini is embedded in the executable as the default.  Other packs are UTF-8/UTF-16 INIs" & @CRLF
	$s &= "        named by locale code, e.g. bn_BD.ini, pt_BR.ini or sr@latin.ini; [Language] Name sets the display name." & @CRLF
	$s &= "        The selected code is saved in settings.ini.  Missing packs or translations use embedded English." & @CRLF
	$s &= "" & @CRLF
	$s &= "Add associations on start = The associations of the last active profile are added automatically when FAP" & @CRLF
	$s &= "        is started without command line arguments." & @CRLF
	$s &= "        settings.ini:  addassociationonstart=true | false" & @CRLF
	$s &= "" & @CRLF
	$s &= "Remove associations on exit = The file associations are removed again when FAP is closed (Exit, close" & @CRLF
	$s &= "        button, Windows shutdown).  On by default." & @CRLF
	$s &= "        settings.ini:  removeonexit=true | false" & @CRLF
	$s &= "" & @CRLF
	$s &= "Check for updates on startup = Looks for a newer version in the background each time FAP starts (a message" & @CRLF
	$s &= "        is only shown when a newer version exists).  The tray menu item ""Check for updates"" checks at any time." & @CRLF
	$s &= "        (Releases: github.com/ShihabUddinX/FileAssociatorPortable)" & @CRLF
	$s &= "        settings.ini:  checkupdateonstartup=true | false" & @CRLF
	$s &= "" & @CRLF
	$s &= "Start minimized = On: FAP starts minimized to the tray.  Off: the main window is shown." & @CRLF
	$s &= "        settings.ini:  startminimized=true | false" & @CRLF
	$s &= "" & @CRLF
	$s &= "Disable splash screen = No splash screen when FAP starts." & @CRLF
	$s &= "        FileAssociatorPortable.ini (next to the exe):  DisableSplash=true" & @CRLF
	$s &= "" & @CRLF
	$s &= "Close button (X) minimizes to the tray = The close button hides the window in the tray instead of exiting" & @CRLF
	$s &= "        (use the tray menu item Exit to quit).  Off by default." & @CRLF
	$s &= "        settings.ini:  closetotray=true | false" & @CRLF
	$s &= "" & @CRLF
	$s &= "Values:  true, 1, yes, on = on;  false, 0 or blank = off.  Example settings.ini:" & @CRLF
	$s &= "" & @CRLF
	$s &= "    [settings]" & @CRLF
	$s &= "    theme=dark" & @CRLF
	$s &= "    addassociationonstart=true" & @CRLF
	$s &= "    removeonexit=true" & @CRLF
	$s &= "    checkupdateonstartup=true" & @CRLF
	$s &= "    startminimized=false" & @CRLF
	$s &= "    closetotray=false" & @CRLF
	$s &= "    language=en_US" & @CRLF
	$s &= "" & @CRLF
	$s &= "Settings of older versions are taken over automatically the first time this version starts (no settings.ini" & @CRLF
	$s &= "yet):  theme and 'commandline=add_gui' (-> add associations on start + start minimized, and its profile" & @CRLF
	$s &= "name) from profile.ini, the per-profile 'remove on close' state, and DisableUpdateCheck=true from" & @CRLF
	$s &= "FileAssociatorPortable.ini.  The old 'commandline' and 'theme' lines are then removed from profile.ini." & @CRLF
	$s &= "" & @CRLF
	$s &= "NOTE:  The interface uses Segoe UI.  Buttons, checkboxes and combo boxes are custom-drawn on Windows 7 to 11." & @CRLF
	$s &= "       Windows-owned message/file dialogs, scrollbars and some system menus are not custom themed." & @CRLF
	$s &= "" & @CRLF
	$s &= "" & @CRLF
	$s &= "Tray Menu:" & @CRLF
	$s &= "==========" & @CRLF
	$s &= "Left-click the tray icon to show the main window.  Right-click it to access these options." & @CRLF
	$s &= "" & @CRLF
	$s &= "Settings = Opens the Settings window directly (the main window is shown first)." & @CRLF
	$s &= "" & @CRLF
	$s &= "Refresh icons now = Sends the SHChangeNotify() system message so Explorer refreshes the icons." & @CRLF
	$s &= "" & @CRLF
	$s &= "Check for updates = Checks online if a newer version of FAP is available (needs an internet connection)." & @CRLF
	$s &= "" & @CRLF
	$s &= "Exit = Close FAP." & @CRLF
	$s &= "" & @CRLF
	$s &= "The options ""Add associations on start"" and ""Remove associations on exit"" are in the Settings window." & @CRLF
	$s &= "" & @CRLF
	$s &= "System Restore:" & @CRLF
	$s &= "===============" & @CRLF
	$s &= "While nothing destructive should happen as a result of using this app, it's always a good idea to have a backup." & @CRLF
	$s &= "Press the Create System Restore Point button to create a System Restore Point." & @CRLF
	$s &= "" & @CRLF
	$s &= "Remember, this is a safety measure.  Under normal circumstances, Adding and Removing the file associations is" & @CRLF
	$s &= "all that is necessary." & @CRLF
	$s &= "" & @CRLF
	$s &= "" & @CRLF
	$s &= "Modes of Operation:" & @CRLF
	$s &= "===================" & @CRLF
	$s &= "If run directly, the program starts the GUI where you can add or remove the associations, edit the" & @CRLF
	$s &= "associations, file types and SendTo entries, or create a restore point.  Depending on the setting" & @CRLF
	$s &= "'Remove associations on exit', the file associations are removed when FAP is closed." & @CRLF
	$s &= "" & @CRLF
	$s &= "You can also run the program via command line: FileAssociatorPortable.exe <param1> <param2>" & @CRLF
	$s &= "" & @CRLF
	$s &= "<param1> can be one of the following:" & @CRLF
	$s &= "" & @CRLF
	$s &= "add = Adds the file associations, then exits." & @CRLF
	$s &= "add_gui = Adds the file associations, starts the GUI minimized to the tray." & @CRLF
	$s &= "remove = Removes the file associations, then exits." & @CRLF
	$s &= "" & @CRLF
	$s &= "<param2> is an optional parameter and must specify the profile to activate and use.  This parameter is" & @CRLF
	$s &= "ignored if <param1> is 'remove'.  If it is left out, the last active profile is used (the profile" & @CRLF
	$s &= "that was selected the last time FAP was used, stored as 'active' in 'Data\Settings\profile.ini')." & @CRLF
	$s &= "" & @CRLF
	$s &= "Examples -" & @CRLF
	$s &= "    FileAssociatorPortable.exe add_gui                  (last active profile)" & @CRLF
	$s &= "    FileAssociatorPortable.exe add_gui DefaultProfile   (this profile)" & @CRLF
	$s &= "" & @CRLF
	$s &= "Without command line arguments the Settings decide:  'Add associations on start' adds the associations of" & @CRLF
	$s &= "the last active profile, 'Start minimized' starts the GUI in the tray.  Older versions used" & @CRLF
	$s &= "'commandline=add_gui' in 'Data\Settings\profile.ini' for this; that line is no longer read (it is taken over" & @CRLF
	$s &= "into the Settings automatically).  A launcher that can pass arguments can still use the command line above." & @CRLF
	$s &= "" & @CRLF
	$s &= "Only one copy of the program runs at a time.  If FileAssociatorPortable.exe is started again while it is running" & @CRLF
	$s &= "(also when it is hidden in the tray or minimized), no second copy is started: the running program shows its main" & @CRLF
	$s &= "window and comes to the front (an open dialog is brought to the front).  This also works when the running" & @CRLF
	$s &= "program was started as administrator." & @CRLF
	$s &= "" & @CRLF
	$s &= "This also holds for older versions (PortableFileAssociator, earlier FileAssociatorPortable): they cannot run" & @CRLF
	$s &= "together with this version.  If an older version is running when this one is started, a message asks whether to" & @CRLF
	$s &= "close the older version and start this one (Yes) or to leave (No).  The older version is closed the way its" & @CRLF
	$s &= "Exit does it (associations are removed depending on its setting).  If it cannot be closed (ie it runs as" & @CRLF
	$s &= "administrator) you are asked to close it yourself.  With the command line parameter exit the older version is" & @CRLF
	$s &= "closed without asking; add / remove are not done while another version runs.  An older version that is started" & @CRLF
	$s &= "while this version runs just stops, as before." & @CRLF
	$s &= "" & @CRLF
	$s &= "If FAP is already running, there is one command line parameter available:" & @CRLF
	$s &= "" & @CRLF
	$s &= "exit = Close the running instance of FAP.  File associations are removed based on the setting" & @CRLF
	$s &= "       'Remove associations on exit'." & @CRLF
	$s &= "" & @CRLF
	$s &= "Internal parameters:  multi_open and bg_open are used by context-menu entries created for %%1, Background" & @CRLF
	$s &= "and PortableApps.com environment forwarding.  multi_open_admin and bg_open_admin are the same with ""Run as Admin""" & @CRLF
	$s &= "(elevated start); env_open runs Recycle Bin entries with the environment.  These are not meant to be started by hand." & @CRLF
	$s &= "" & @CRLF
	$s &= "" & @CRLF
	$s &= "PortableApps.com Platform environment:" & @CRLF
	$s &= "======================================" & @CRLF
	$s &= "When FAP is started by the PortableApps.com Platform it captures its language / locale variables and" & @CRLF
	$s &= "PortableApps.comDisableSplash when associations are added.  Context-menu registry commands then use a small" & @CRLF
	$s &= "FAP launcher: it applies those values to its own process and starts the target app, which inherits them.  This" & @CRLF
	$s &= "is process-local; FAP does not change Windows or user-wide environment settings.  Values are captured at Add time." & @CRLF
	$s &= "The executable path still cannot contain environment-variable references.  Windows does not pass this environment" & @CRLF
	$s &= "to elevated apps started with ""Run as Admin"", and SendTo shortcuts do not use the launcher." & @CRLF
	$s &= "" & @CRLF
	$s &= "" & @CRLF
	$s &= "Windows versions:" & @CRLF
	$s &= "=================" & @CRLF
	$s &= "FileAssociatorPortable works on Windows 7 to Windows 11 (Windows 7 is the minimum; on older Windows the program" & @CRLF
	$s &= "shows a message and closes).  Light and Dark themes are available throughout that range:" & @CRLF
	$s &= "" & @CRLF
	$s &= "- System follows the Windows app theme where available; Light and Dark can be selected directly.  Buttons," & @CRLF
	$s &= "  checkboxes and combo-box items are custom-drawn on Windows 7 to 11.  Theme changes apply immediately." & @CRLF
	$s &= "- Windows-specific dark APIs are only called on supported Windows 10 builds and newer.  The optional" & @CRLF
	$s &= "  darkmodeapi=false setting disables those OS APIs but keeps FAP's custom-drawn Dark theme." & @CRLF
	$s &= "- Windows-owned title bars, message/file dialogs, scrollbars and some system menus may still use the Windows theme." & @CRLF
	$s &= "" & @CRLF
	$s &= "Known Issues / Notes:" & @CRLF
	$s &= "=====================" & @CRLF
	$s &= "- FAP's own splash screen is suppressed when PortableApps.comDisableSplash=true is present.  Associations added while" & @CRLF
	$s &= "  FAP is running under the PortableApps.com Platform pass its language / locale variables to non-elevated" & @CRLF
	$s &= "  context-menu apps through the process-local launcher.  This does not modify system-wide environment settings." & @CRLF
	$s &= "- The product is displayed as FileAssociator Portable; the executable remains FileAssociatorPortable.exe (short name FAP).  The old" & @CRLF
	$s &= "  PortableFileAssociator.ini (DisableSplash / DisableUpdateCheck) is copied to FileAssociatorPortable.ini" & @CRLF
	$s &= "  automatically; Data\settings and the INI files keep their names, so profiles keep working.  The registry" & @CRLF
	$s &= "  entries now use the prefix FAP_ (before: PortableFileAssoc_ / PFA_).  Entries added by the old version start" & @CRLF
	$s &= "  the old exe and are not found by the new one: remove the associations with the old version first (or Remove," & @CRLF
	$s &= "  then Add once with the new exe)." & @CRLF
	$s &= "- Windows protects extension defaults.  FAP preserves an existing UserChoice; the saved Default FAP Association" & @CRLF
	$s &= "  is used for double-click only when Windows permits it.  Change protected defaults through Windows Settings > Default apps." & @CRLF
	$s &= "- Windows 11 shows these registry-based context-menu entries under ""Show more options""; native modern-menu integration is not implemented." & @CRLF
	$s &= "- 'Single file type' relies on the Windows verb setting MultiSelectModel=Single." & @CRLF
	$s &= "- Mixed file-and-folder selections use AllFilesystemObjects; FAP dispatches each item to its file or folder command." & @CRLF
	$s &= "- Windows-owned message boxes, input boxes, file dialogs, scrollbars and some system menus are not custom themed." & @CRLF
	$s &= "- Background entries do not appear in virtual folders such as This PC or Control Panel." & @CRLF
	$s &= "- File extension entries are also written to SystemFileAssociations\.<ext>\shell, so they show up even when" & @CRLF
	$s &= "  Windows has a default app chosen for the extension (typical for media files such as mp3 and mp4).  Use" & @CRLF
	$s &= "  Remove File Associations and then Add File Associations once after updating." & @CRLF
	$s &= "- ""Run as Admin"" shows the Windows confirmation (UAC) every time the entry is used.  It is not available for" & @CRLF
	$s &= "  the Recycle Bin." & @CRLF
	$s &= "- After updating FAP, use Remove File Associations and then Add File Associations once, so the new" & @CRLF
	$s &= "  commands (%%1, Run as Admin, Folder Command, mixed file/folder dispatch, PortableApps.com environment forwarding)" & @CRLF
	$s &= "  are written to the registry." & @CRLF
	$s &= "" & @CRLF
	$s &= "" & @CRLF
	$s &= "Owner / Trademark:" & @CRLF
	$s &= "==================" & @CRLF
	$s &= "FileAssociator Portable is owned by ShihabUddinX.  ShihabUddinX is a trademark of ShihabUddinX." & @CRLF
	$s &= "Original work by Erik Pilsits." & @CRLF
	Return $s
EndFunc
#EndRegion Embedded Readme
