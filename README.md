# 地囚 Online / Prisonearth Online

> 现实任务契约 + 虚拟押金 + 伙伴陪伴的轻量人生 RPG demo。
>
> A lightweight life-RPG demo built around real-world task contracts, virtual deposits, and an AI companion.

[中文](#中文) | [English](#english)

---

## 中文

### 项目简介

地囚 Online 是一个把现实行动包装成 RPG 任务系统的 demo。它不是普通待办清单，而是通过“签订契约、提交证据、系统结算、伙伴复盘”的流程，让用户更容易启动现实行动。

当前版本优先面向个人使用和原型验证，支持 Windows 11、Android WebView/PWA 方向。

### 核心概念

- **系统**：无形规则之手，只负责任务、验证、奖励和押金结算。
- **用户**：现实行动者，自愿接取任务并提交证据。
- **伙伴**：虚拟角色，负责聊天、问答和复盘，但不能参与任务裁决。

系统与伙伴必须分离：任务完成、奖励、押金永远由确定性代码结算，不交给语言模型临场判断。

### 当前功能

- 今日任务终端
- 健身、背单词、清游戏体力三条初始任务
- 自我确认、专注计时、图片证据
- 虚拟押金锁定、返还和封印金库
- XP、等级、金币和连击
- 伙伴聊天与结算复盘
- Hermes Agent 代理接口、连接检测和本地回退
- PWA 离线缓存
- Windows `.exe` demo 打包脚本
- Android `.apk` WebView demo 打包脚本

### 快速启动

需要 Node.js 20.6 或更高版本。

```powershell
npm.cmd run dev
```

打开：

```text
http://localhost:4173/?demo=gui-demo-1
```

### 检查

```powershell
npm.cmd run check
npm.cmd test
```

### 打包 Windows EXE

```powershell
powershell.exe -ExecutionPolicy Bypass -File scripts\build-windows-exe.ps1
```

输出：

```text
dist\DijiuOnline-demo.exe
```

### 打包 Android APK

第一次需要下载便携 JDK 和 Android command line tools：

```powershell
powershell.exe -ExecutionPolicy Bypass -File scripts\setup-android-tools.ps1
```

然后构建：

```powershell
powershell.exe -ExecutionPolicy Bypass -File scripts\build-android-apk.ps1
```

输出：

```text
dist\DijiuOnline-demo.apk
```

这个 APK 是 debug/demo 签名，手机安装时可能需要允许“安装未知来源应用”。

### Hermes 接入

Hermes 使用 OpenAI 兼容 API。浏览器不会直接保存 API Key，所有请求通过本地 Node 服务代理。

复制 `.env.example` 为 `.env.local`：

```dotenv
HERMES_BASE_URL=http://备用机局域网IP:8642
HERMES_API_KEY=与备用机一致的密钥
HERMES_MODEL=hermes-agent
HERMES_SESSION_KEY=dijiu-online:local-player
PORT=4173
```

`.env.local` 已被 Git 忽略。不要把 API Key 提交到仓库。

### 角色和版权

当前默认显示名 `Roxy` 仅用于个人本地原型。仓库不包含《无职转生》的官方图像、声音、文本或其他受版权保护素材。公开发布前应替换为完全原创角色。

### 开发交接

其他 Codex 或开发者接手时，请先阅读：

- [`CODEX_HANDOFF.md`](./CODEX_HANDOFF.md)
- [`MVP_ARCHITECTURE.md`](./MVP_ARCHITECTURE.md)
- [`PRODUCT_FRAMEWORK.md`](./PRODUCT_FRAMEWORK.md)

---

## English

### Overview

Prisonearth Online is a life-RPG demo that turns real-world actions into task contracts. It is not a normal to-do list. The intended loop is:

```text
Create a task contract
→ submit real-world evidence
→ let the system settle rewards/deposits
→ review with a virtual companion
```

The current version is a personal-use prototype for Windows 11 and Android/PWA experiments.

### Core Model

- **System**: the invisible rule engine for tasks, verification, rewards, and deposits.
- **User**: the real-world actor who accepts contracts and submits evidence.
- **Companion**: a virtual character for chat, Q&A, and reflection.

The system and companion must stay separate. Task completion, rewards, and deposits are always handled by deterministic code, not by an LLM.

### Features

- Daily task terminal
- Three starter tasks: workout, vocabulary review, and clearing game stamina
- Self-confirmation, focus timer, and image-evidence flows
- Virtual deposit locking, refunding, and sealed vault
- XP, levels, credits, and streaks
- Companion chat and settlement reflection
- Hermes Agent proxy, connection checks, and local fallback
- PWA offline cache
- Windows `.exe` demo packaging script
- Android `.apk` WebView demo packaging script

### Quick Start

Requires Node.js 20.6 or newer.

```powershell
npm.cmd run dev
```

Open:

```text
http://localhost:4173/?demo=gui-demo-1
```

### Checks

```powershell
npm.cmd run check
npm.cmd test
```

### Build Windows EXE

```powershell
powershell.exe -ExecutionPolicy Bypass -File scripts\build-windows-exe.ps1
```

Output:

```text
dist\DijiuOnline-demo.exe
```

### Build Android APK

The first run downloads a portable JDK and Android command line tools into `.tools/`:

```powershell
powershell.exe -ExecutionPolicy Bypass -File scripts\setup-android-tools.ps1
```

Then build:

```powershell
powershell.exe -ExecutionPolicy Bypass -File scripts\build-android-apk.ps1
```

Output:

```text
dist\DijiuOnline-demo.apk
```

This APK is demo/debug signed. Android may require allowing installation from unknown sources.

### Hermes Integration

Hermes uses an OpenAI-compatible API. The browser does not store the API key; requests go through the local Node proxy.

Copy `.env.example` to `.env.local`:

```dotenv
HERMES_BASE_URL=http://LAN-IP:8642
HERMES_API_KEY=your-local-hermes-key
HERMES_MODEL=hermes-agent
HERMES_SESSION_KEY=dijiu-online:local-player
PORT=4173
```

`.env.local` is ignored by Git. Never commit API keys.

### Character and Copyright Notes

The current default display name `Roxy` is for a local personal prototype only. This repository does not include official Mushoku Tensei images, audio, text, or other copyrighted assets. Replace the character with a fully original one before public release.

### Handoff Docs

For other Codex agents or developers, start with:

- [`CODEX_HANDOFF.md`](./CODEX_HANDOFF.md)
- [`MVP_ARCHITECTURE.md`](./MVP_ARCHITECTURE.md)
- [`PRODUCT_FRAMEWORK.md`](./PRODUCT_FRAMEWORK.md)

