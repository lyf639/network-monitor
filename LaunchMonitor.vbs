' Launch NetworkMonitor silently - double-click to run
Set ws = CreateObject("WScript.Shell")
scriptPath = CreateObject("Scripting.FileSystemObject").GetParentFolderName(WScript.ScriptFullName) & "\NetworkMonitor.ps1"
ws.Run "powershell -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & scriptPath & """", 0, False
