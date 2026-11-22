# Clash Verge Rev 反重力专属分流扩展配置

本目录包含适用于 **Clash Verge Rev**（基于 Mihomo / Clash.Meta 内核）的扩展脚本。

## 🎯 解决的问题

1. **精准分流**：将 Google Antigravity 反重力客户端（`Antigravity.exe`、`antigravity-tools.exe` 等）以及 Gemini 模型调用的核心 API 流量，精准导向您指定的「🤖 反重力专属」节点或策略组。
2. **互不干扰**：普通浏览器日常网页浏览不受影响，避免因为全局代理或普通分流规则导致 Antigravity 模型调用受阻。

---

## 🛠️ 配置步骤

1. 打开 **Clash Verge Rev** 客户端。
2. 进入左侧 **「订阅」** (Profiles) 界面。
3. 右键点击您正在使用的订阅配置，选择 **「扩展配置」 (Extend Script)**，或在 **「全局扩展脚本」 (Global Script)** 中添加。
4. 将 [`antigravity-clash-verge.js`](./antigravity-clash-verge.js) 的完整代码复制并粘贴到脚本编辑窗口中。
5. 点击右下角 **保存** 并应用配置。
6. 进入 **「代理」** (Proxies) 页面，您将在顶部看到新增的 **「🤖 反重力专属」** 策略组，自由切换适合 Google / Gemini 调用的优质节点即可。

---

## 📋 规则拦截清单

### 1. 进程级拦截 (PROCESS-NAME)
- `Antigravity.exe`
- `antigravity-tools.exe`
- `webm_encoder.exe`

### 2. 专属域名与认证 (DOMAIN / DOMAIN-SUFFIX / DOMAIN-KEYWORD)
- `antigravity.google`
- `*.antigravity.google`
- 关键字 `antigravity`

### 3. Gemini / Cloud Code 接口
- `generativelanguage.googleapis.com`
- `alkalimakersuite-pa.googleapis.com`
- `cloudcode-pa.googleapis.com`
- `developerprofiles.googleapis.com`
