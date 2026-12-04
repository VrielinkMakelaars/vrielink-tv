' Start een onderdeel van Vrielink TV zonder zwart venster
Set fso = CreateObject("Scripting.FileSystemObject")
map = fso.GetParentFolderName(WScript.ScriptFullName)
wat = "start-tv"
If WScript.Arguments.Count > 0 Then wat = WScript.Arguments(0)
cmd = "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & map & "\" & wat & ".ps1"""
If wat = "opstarten" Then
  ' bij het aanzetten van de pc: eerst presentatie, daarna bijwerken
  CreateObject("WScript.Shell").Run "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & map & "\start-tv.ps1""", 0, True
  WScript.Sleep 30000
  CreateObject("WScript.Shell").Run "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & map & "\bijwerken.ps1""", 0, False
Else
  CreateObject("WScript.Shell").Run cmd, 0, False
End If
