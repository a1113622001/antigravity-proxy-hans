Option Explicit
Dim WshShell, oEnv, fso, localAppData, appDir, appExe, proxyHttp, proxySocks

Set WshShell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
Set oEnv = WshShell.Environment("PROCESS")

proxyHttp = "http://127.0.0.1:7897"
proxySocks = "socks5://127.0.0.1:7897"

oEnv("HTTP_PROXY") = proxyHttp
oEnv("HTTPS_PROXY") = proxyHttp
oEnv("ALL_PROXY") = proxySocks
oEnv("NO_PROXY") = "localhost,127.0.0.1,::1,*.local"
oEnv("grpc_proxy") = proxyHttp

localAppData = WshShell.ExpandEnvironmentStrings("%LOCALAPPDATA%")
appDir = localAppData & "\Programs\antigravity"
appExe = appDir & "\Antigravity.exe"

If fso.FileExists(appExe) Then
    WshShell.CurrentDirectory = appDir
    WshShell.Run """" & appExe & """ --proxy-server=""" & proxyHttp & """ --proxy-bypass-list=""<-loopback>;127.0.0.1;localhost;::1""", 1, False
Else
    MsgBox "Antigravity executable not found:" & vbCrLf & appExe & vbCrLf & vbCrLf & "Please check if Antigravity is installed.", 16, "Antigravity Launcher Error"
End If
