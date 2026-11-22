Option Explicit
Dim WshShell, oEnv, fso, localAppData, userProfile, appDir, appExe, hansExe, hansDir
Dim proxyPort, proxyHttp, proxySocks, debugPort, http, i, isReady
Dim objWMIService, colProcesses, launchCmd

Set WshShell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
Set oEnv = WshShell.Environment("PROCESS")

' 1. 配置 Clash 7897 端口代理
proxyPort = "7897"
proxyHttp = "http://127.0.0.1:" & proxyPort
proxySocks = "socks5://127.0.0.1:" & proxyPort

' 2. 注入全局代理环境变量（供 Node.js 语言服务、gRPC 通信、Python 侧载进程使用）
oEnv("HTTP_PROXY") = proxyHttp
oEnv("HTTPS_PROXY") = proxyHttp
oEnv("ALL_PROXY") = proxySocks
oEnv("NO_PROXY") = "localhost,127.0.0.1,::1,*.local"
oEnv("grpc_proxy") = proxyHttp

' 3. 动态解析系统路径（完全通用，无硬编码用户名）
localAppData = WshShell.ExpandEnvironmentStrings("%LOCALAPPDATA%")
userProfile = WshShell.ExpandEnvironmentStrings("%USERPROFILE%")

appDir = localAppData & "\Programs\antigravity"
appExe = appDir & "\Antigravity.exe"

hansExe = ""
hansDir = ""
If fso.FileExists(localAppData & "\Antigravity-Hans\antigravity-hans.exe") Then
    hansExe = localAppData & "\Antigravity-Hans\antigravity-hans.exe"
    hansDir = localAppData & "\Antigravity-Hans"
ElseIf fso.FileExists(userProfile & "\Downloads\antigravity-hans-windows-amd64.exe") Then
    hansExe = userProfile & "\Downloads\antigravity-hans-windows-amd64.exe"
    hansDir = userProfile & "\Downloads"
End If

If Not fso.FileExists(appExe) Then
    MsgBox "未找到 Antigravity 主程序文件：" & vbCrLf & appExe & vbCrLf & vbCrLf & "请检查 Antigravity 是否安装正常。", 16, "启动错误"
    WScript.Quit
End If

If hansExe = "" Then
    MsgBox "未找到反重力汉化注入程序 antigravity-hans.exe，请检查是否已放置在 AppData 或 Downloads 目录。", 16, "启动错误"
    WScript.Quit
End If

' 4. 检测 Antigravity 是否已在运行（单例保护与窗口激活）
Set objWMIService = GetObject("winmgmts:\\.\root\cimv2")
Set colProcesses = objWMIService.ExecQuery("Select * from Win32_Process Where Name = 'Antigravity.exe'")

If colProcesses.Count > 0 Then
    WshShell.AppActivate "Antigravity"
    WshShell.CurrentDirectory = hansDir
    WshShell.Run """" & hansExe & """ --app --attach-only --nogui", 0, False
    WScript.Quit
End If

' 5. 获取可用调试端口（从 58321 开始探测）
debugPort = FindAvailablePort(58321)

' 6. 启动 Antigravity（注入 Clash 代理参数与远程调试端口）
WshShell.CurrentDirectory = appDir
launchCmd = """" & appExe & """ --remote-debugging-port=" & debugPort & " --remote-debugging-address=127.0.0.1 --proxy-server=""" & proxyHttp & """ --proxy-bypass-list=""<-loopback>;127.0.0.1;localhost;::1"""
WshShell.Run launchCmd, 1, False

' 7. 轮询等待 CDP 调试端口就绪
isReady = False
For i = 1 To 40
    WScript.Sleep 250
    On Error Resume Next
    Set http = CreateObject("MSXML2.ServerXMLHTTP.6.0")
    http.open "GET", "http://127.0.0.1:" & debugPort & "/json/version", False
    http.setTimeouts 200, 200, 200, 200
    http.send
    If Err.Number = 0 Then
        If http.status = 200 Then
            isReady = True
            On Error GoTo 0
            Exit For
        End If
    End If
    On Error GoTo 0
Next

' 8. 静默在后台拉起汉化注入监视器（0 = SW_HIDE 彻底隐藏黑框控制台）
WshShell.CurrentDirectory = hansDir
WshShell.Run """" & hansExe & """ --app --attach-only --nogui", 0, False

Function FindAvailablePort(startPort)
    Dim p, httpTest
    For p = startPort To startPort + 20
        On Error Resume Next
        Set httpTest = CreateObject("MSXML2.ServerXMLHTTP.6.0")
        httpTest.open "GET", "http://127.0.0.1:" & p & "/json/version", False
        httpTest.setTimeouts 100, 100, 100, 100
        httpTest.send
        If Err.Number <> 0 Then
            FindAvailablePort = p
            On Error GoTo 0
            Exit Function
        End If
        On Error GoTo 0
    Next
    FindAvailablePort = startPort
End Function
