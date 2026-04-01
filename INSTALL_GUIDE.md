# Claude Code 单文件快速搭建方案

> 从零安装 Claude Code 的全命令行解决方案，支持 Windows/Linux/macOS 三大平台

## 📋 方案概述

本方案提供了三个平台的一键安装脚本，实现：

- ✅ **零依赖安装**：自动检测并安装 Node.js
- ✅ **智能镜像选择**：根据网络环境自动选择最佳镜像源
- ✅ **全命令行操作**：无需图形界面，适合自动化部署
- ✅ **中国网络优化**：自动检测并使用国内镜像加速
- ✅ **可选 ZCF 集成**：支持一键安装 ZCF（零配置框架）

## 🚀 快速开始

### Linux/macOS

```bash
# 下载并执行
curl -fsSL https://raw.githubusercontent.com/your-repo/install-claude-code.sh | bash

# 或者先下载后执行
wget https://raw.githubusercontent.com/your-repo/install-claude-code.sh
chmod +x install-claude-code.sh
./install-claude-code.sh
```

### Windows CMD

```cmd
REM 下载并执行（PowerShell）
powershell -Command "Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/your-repo/install-claude-code.bat' -OutFile 'install-claude-code.bat'"
install-claude-code.bat
```

### Windows PowerShell

```powershell
# 下载并执行
irm https://raw.githubusercontent.com/your-repo/install-claude-code.ps1 | iex
```

## 🔧 技术实现

### 1. 网络环境检测

通过 `ping google.com` 判断网络环境：

```bash
# 国际网络：使用官方源
# 中国大陆：自动切换到镜像源
```

### 2. 镜像源配置（2026年最新）

#### npm Registry
- **官方源**: `https://registry.npmjs.org`
- **中国镜像**: `https://registry.npmmirror.com`（原淘宝镜像）

#### Node.js 下载
- **官方源**: `https://nodejs.org/dist/`
- **中国镜像**: `https://npmmirror.com/mirrors/node/`

### 3. Node.js 安装策略

| 平台 | 安装方式 | 备注 |
|------|---------|------|
| Linux | NVM | 推荐使用 NVM 管理版本 |
| macOS | Homebrew / NVM | 优先使用 Homebrew |
| Windows | MSI 安装包 | 官方安装程序 |

### 4. Claude Code 安装

使用官方安装脚本：
- **Linux/macOS**: `curl -fsSL https://claude.ai/install.sh | bash`
- **Windows**: `irm https://claude.ai/install.ps1 | iex`

## 📦 脚本功能清单

### 核心功能
- [x] 操作系统检测（Linux/macOS/Windows）
- [x] 网络环境检测（国际/中国）
- [x] Node.js 安装状态检查
- [x] 自动安装 Node.js（如果需要）
- [x] npm 镜像源自动配置
- [x] Claude Code 安装
- [x] 安装验证

### 高级功能
- [x] ZCF 可选安装
- [x] 代理支持（HTTP_PROXY/HTTPS_PROXY）
- [x] 彩色日志输出
- [x] 错误处理和回滚
- [x] 进度提示

## 🌐 中国镜像源配置

### npm 镜像

```bash
# 临时使用
npm --registry https://registry.npmmirror.com install <package>

# 永久配置
npm config set registry https://registry.npmmirror.com

# 查看当前源
npm config get registry
```

### NVM 镜像

```bash
export NVM_NODEJS_ORG_MIRROR=https://npmmirror.com/mirrors/node/
export NVM_NPM_MIRROR=https://npmmirror.com/mirrors/npm/
```

### GitHub 镜像（可选）

常见的 GitHub 加速服务：
- https://ghproxy.com/
- https://mirror.ghproxy.com/
- https://ghproxy.net/

## 🔍 故障排查

### 问题 1：Node.js 安装失败

**Windows**：
```cmd
# 手动下载安装
# https://nodejs.org/
# 或
# https://npmmirror.com/mirrors/node/
```

**Linux/macOS**：
```bash
# 手动安装 NVM
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash
source ~/.bashrc
nvm install --lts
```

### 问题 2：网络连接失败

```bash
# 设置代理
export HTTP_PROXY=http://proxy.example.com:8080
export HTTPS_PROXY=http://proxy.example.com:8080

# 或使用镜像源
npm config set registry https://registry.npmmirror.com
```

### 问题 3：Claude Code 安装后找不到命令

**Windows**：
- 重启命令提示窗口
- 或注销后重新登录

**Linux/macOS**：
```bash
# 刷新环境变量
source ~/.bashrc
# 或
source ~/.zshrc
```

## 📚 参考资源

### 官方文档
- [Claude Code 官方文档](https://docs.anthropic.com/en/)
- [Claude Code 安装指南](https://www.morphllm.com/install-claude-code)

### 镜像服务
- [npmmirror 镜像站](https://npmmirror.com/)
- [Node.js 中国镜像](https://npmmirror.com/mirrors/node/)

### 相关工具
- [ZCF - Zero Config Framework](https://github.com/UfoMiao/zcf)
- [NVM - Node Version Manager](https://github.com/nvm-sh/nvm)

## 📝 版本历史

- **v1.0.0** (2026-04-01)
  - 初始版本
  - 支持 Windows/Linux/macOS
  - 自动网络环境检测
  - 镜像源自动配置

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

## 📄 许可证

MIT License

---

**注意**：本方案提供的脚本会自动检测网络环境并选择最佳配置。如果您在安装过程中遇到问题，请参考故障排查部分或查看官方文档。

**Sources:**
- [How to Install Claude Code (2026): Every Platform, One Command](https://www.morphllm.com/install-claude-code)
- [2026年npm淘宝镜像最新配置指南](https://comate.baidu.com/zh/page/xy7y7bn4gmz)
- [npm、yarn、pnpm 设置最新国内镜像源](https://ai.codefather.cn/post/1915410646156521473)
- [Claude Code 2026 最新保姆级安装指南](https://cloud.tencent.com/developer/article/2626713)
- [UfoMiao/zcf: Zero-Config Code Flow](https://github.com/UfoMiao/zcf)
- [GitHub - Node/NPM/NPX wrapper scripts](https://github.com/wttech/node-wrapper)
- [nvm-sh/nvm: Node Version Manager](https://github.com/nvm-sh/nvm)
- [npmmirror 镜像站](https://npmmirror.com/)
