; Shared helpers: mapped drive letter -> UNC (\\server\share\...)
; Included by myhotkey.ahk and CopyUNCPath.ahk

; Convert one local path to UNC when on a mapped network drive.
; Z:\ABC  ->  \\192.168.1.1\share\ABC
; Already-UNC or local disk paths are returned unchanged.
GetUNCPath(path)
{
	path := Trim(path, " `t`r`n""")
	if (path = "")
		return ""

	; Already UNC
	if (SubStr(path, 1, 2) = "\\")
		return path

	; Drive-letter path: Z:\...
	if RegExMatch(path, "i)^([A-Z]):(\\.*)?$", m)
	{
		drive := m1 . ":"
		DriveGet, unc, Remote, %drive%
		if (ErrorLevel || unc = "")
			return path
		rest := m2
		if (rest = "")
			rest := "\"
		return unc . rest
	}
	return path
}

; Convert each non-empty line of a multi-path string.
PathsToUNC(paths)
{
	out := ""
	Loop, Parse, paths, `n, `r
	{
		line := Trim(A_LoopField, " `t""")
		if (line = "")
			Continue
		out .= GetUNCPath(line) . "`r`n"
	}
	return RTrim(out, "`r`n")
}

; Selected items in Explorer / desktop via Shell.Application COM.
GetExplorerSelectedPaths()
{
	WinGet, hwnd, ID, A
	WinGetClass, class, ahk_id %hwnd%
	result := ""

	if (class = "CabinetWClass" || class = "ExploreWClass")
	{
		for window in ComObjCreate("Shell.Application").Windows
		{
			try
			{
				if (window.HWND != hwnd)
					continue
				for item in window.Document.SelectedItems
					result .= item.Path . "`r`n"
				break
			}
			catch e
				continue
		}
	}
	else if (class = "Progman" || class = "WorkerW")
	{
		try
		{
			for item in ComObjCreate("Shell.Application").Namespace(0).SelectedItems
				result .= item.Path . "`r`n"
		}
		catch e
		{
		}
	}
	return RTrim(result, "`r`n")
}
