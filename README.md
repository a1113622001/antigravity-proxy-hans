> [!IMPORTANT]
> **项目已停止维护（Archived · 2026-12-27）**  
> 因 Google Antigravity（反重力）已原生支持中文界面与代理配置，本项目不再需要继续维护，现已归档为只读状态。历史文档与脚本仅作留档参考，请直接使用官方原生能力。

# Google Antigravity 中文汉化与 Clash 代理一键分流套件

<p align="center">
  <b>让 Google Antigravity 同时拥有完整的界面中文汉化与专属 Clash 节点分流</b>
</p>

---

## 💡 为什么需要本方案？

在使用 **Google Antigravity** 时，开发者常面临两个核心痛点：

1. **汉化与代理不可兼得**：
   - 官方或原版快捷方式若配置了代理启动参数，则缺少中文语言注入；
   - 汉化工具拉起时默认不带 `--proxy-server` 参数，导致 Chromium 渲染层在 Windows 下忽略系统环境变量，无法走指定的 Clash 端口。
2. **全局代理污染与模型调用受阻**：
   - 若开启全局代理（TUN / System Proxy），反重力的大量并发 API 与本地工具调用容易触发风控或被误拦截；
   - 本套件提供了**进程级与域名级双重精准拦截**，使反重力客户端 100% 走专属优选节点，同时不影响日常浏览器上网。

---

## ⚡ 另一台电脑一键安装（推荐）

在任何 Windows 电脑上打开 **PowerShell**（无需管理员权限），复制并回车运行：

```powershell
irm https://raw.githubusercontent.com/a1113622001/antigravity-proxy-hans/main/install.ps1 | iex
```

> **该命令会自动执行**：
> 1. 创建本地 `~/.antigravity_proxy` 目录并拉取最新启动脚本；
> 2. 检测本地 `Antigravity` 与 `antigravity-hans`；
> 3. 在桌面自动生成绑定官方高清图标的 **「Antigravity 中文代理」** 快捷方式。

---

## 🚀 项目包含内容

```
antigravity-proxy-hans/
├── README.md                          # 项目使用与配置说明文档
├── install.ps1                        # 跨设备一键自动安装配置脚本
├── clash/
│   ├── antigravity-clash-verge.js     # Clash Verge Rev 专属独立分流扩展脚本
│   └── README.md                      # 分流脚本使用指引与规则清单
└── scripts/
    ├── Antigravity_Hans_Proxy.vbs     # 【双合一】中文汉化注入 + Clash 代理静默启动器
    └── Antigravity_Proxy.vbs          # 【仅代理】英文原版 + Clash 代理静默启动器
```

---

## 🛠️ Clash Verge Rev 专属分流配置

如果您的 Clash 客户端为 **Clash Verge Rev**（基于 Mihomo / Clash.Meta 内核），可直接将 [`clash/antigravity-clash-verge.js`](./clash/antigravity-clash-verge.js) 配置到扩展脚本中：

1. 打开 **Clash Verge Rev** 客户端；
2. 进入 **订阅** -> 右键当前订阅 -> 选择 **扩展配置**（或左侧 **扩展脚本**）；
3. 粘贴 `antigravity-clash-verge.js` 代码并保存；
4. 进入 **代理** 页面，顶部将出现 **「🤖 反重力专属」** 策略组，自由为其分配低延迟的高质量节点即可。

### 规则拦截清单：
- **进程级**：`Antigravity.exe`、`antigravity-tools.exe`、`webm_encoder.exe`
- **专有域名**：`antigravity.google`、`*.antigravity.google`
- **模型核心 API**：`generativelanguage.googleapis.com`、`alkalimakersuite-pa.googleapis.com`、`cloudcode-pa.googleapis.com` 等

---

## 🔍 技术实现原理

```
[双击「Antigravity 中文代理」]
         │
         ▼
[WScript 静默启动 Antigravity_Hans_Proxy.vbs]
         │
         ├── 1. 注入进程环境变量 (HTTP_PROXY / HTTPS_PROXY / ALL_PROXY / grpc_proxy)
         │
         ├── 2. 探测可用调试端口 (默认 58321，动态防冲突)
         │
         ├── 3. 启动 Antigravity.exe
         │      ├── 携带 --proxy-server="http://127.0.0.1:7897"
         │      └── 携带 --remote-debugging-port=<端口>
         │
         ├── 4. 轮询探测 CDP /json/version 就绪 (HTTP 200)
         │
         └── 5. SW_HIDE 静默拉起 antigravity-hans.exe --app --attach-only --nogui
                └── 成功连接 CDP 并实时注入汉化，常驻后台监听
```

- **零黑框弹窗**：采用 VBScript 与 `SW_HIDE=0` 隐藏运行，启动过程彻底告别 CMD 黑色控制台闪烁。
- **单例防抖**：若应用已在运行，点击快捷方式将直接唤醒已存在的窗口，不重复占用系统资源。

---

## 🛡️ 安全与隐私说明

- 本项目为 100% 客户端本地脚本，不含任何外部遥测或第三方上报。
- 启动脚本使用标准环境变量与 Chromium 原生启动参数，无任何越权或破坏性补丁。
- 代码公开透明，可任意审计与二次分发。

---

## 📄 开源许可证

[MIT License](LICENSE)
