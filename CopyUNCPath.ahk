; Context-menu helper: copy selected file/folder path as UNC to clipboard.
; Usage: AutoHotkey.exe CopyUNCPath.ahk "Z:\folder\file.txt"
#NoEnv
#NoTrayIcon
#SingleInstance Off
SetBatchLines, -1

#Include %A_ScriptDir%\unc_path.ahk

path = %1%
if (path = "")
{
	; Fallback: convert whatever text is already on the clipboard
	path := Clipboard
}

unc := PathsToUNC(path)
if (unc = "")
{
	TrayTip, Copy UNC Path, No path to convert., 2, 3
	Sleep, 1500
	ExitApp
}

Clipboard := unc
TrayTip, Copy UNC Path, %unc%, 2, 1
Sleep, 1500
ExitApp
