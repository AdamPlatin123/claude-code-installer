# Claude Code 单文件快速搭建方案

## 📦 方案文件

| 文件 | 平台 | 描述 |
|------|------|------|
| `install-claude-code.sh` | Linux/macOS | Bash 安装脚本 |
| `install-claude-code.bat` | Windows CMD | 批处理安装脚本 |
| `install-claude-code.ps1` | Windows PowerShell | PowerShell 安装脚本 |
| `quickstart.sh` | Linux/macOS | 快速启动脚本（类似 npx zcf）|

## 🚀 使用方法

### 方式一：一键安装（推荐）

#### Linux/macOS
```bash
curl -fsSL https://raw.githubusercontent.com/your-repo/install-claude-code.sh | bash
```

#### Windows (PowerShell)
```powershell
irm https://raw.githubusercontent.com/your-repo/install-claude-code.ps1 | iex
```

#### Windows (CMD)
```cmd
powershell -Command "Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/your-repo/install-claude-code.bat' -OutFile 'install-claude-code.bat'"
install-claude-code.bat
```

### 方式二：快速启动（交互式菜单）

```bash
curl -fsSL https://raw.githubusercontent.com/your-repo/quickstart.sh | bash
```

### 方式三：命令行参数

```bash
# 完整安装
curl -fsSL https://raw.githubusercontent.com/your-repo/quickstart.sh | bash -s -- install

# 仅安装 Claude Code
curl -fsSL https://raw.githubusercontent.com/your-repo/quickstart.sh | bash -s -- claude

# 仅安装 ZCF
curl -fsSL https://raw.githubusercontent.com/your-repo/quickstart.sh | bash -s -- zcf

# 配置 API
curl -fsSL https://raw.githubusercontent.com/your-repo/quickstart.sh | bash -s -- api

# 查看状态
curl -fsSL https://raw.githubusercontent.com/your-repo/quickstart.sh | bash -s -- status
```

## ✨ 核心特性

### 1. 智能网络检测

脚本会自动检测您的网络环境：

```bash
# 检测方式
ping google.com    # 测试国际网络
```

- **国际网络**：使用官方源
- **中国大陆**：自动切换到镜像源

### 2. 镜像源配置（2026年最新）

| 服务 | 官方源 | 中国镜像 |
|------|--------|----------|
| npm registry | https://registry.npmjs.org | https://registry.npmmirror.com |
| Node.js | https://nodejs.org/dist/ | https://npmmirror.com/mirrors/node/ |

### 3. 自动安装流程

```
1. 检测操作系统
   ↓
2. 检测网络环境
   ↓
3. 检查 Node.js
   ├─ 已安装 → 继续
   └─ 未安装 → 自动安装
   ↓
4. 配置 npm 镜像源
   ↓
5. 安装 Claude Code
   ↓
6. 可选：安装 ZCF
   ↓
7. 完成！
```

## 📋 安装后操作

### 1. 验证安装

```bash
# 查看 Claude Code 版本
claude --version

# 查看 Node.js 版本
node -v

# 查看 npm 版本
npm -v
```

### 2. 配置 API 密钥

```bash
# 使用快速启动脚本配置
curl -fsSL https://raw.githubusercontent.com/your-repo/quickstart.sh | bash -s -- api

# 或手动配置
claude config set api_key YOUR_API_KEY
```

### 3. 启动 Claude Code

```bash
# 直接启动
claude

# 或使用 ZCF（零配置框架）
npx zcf
```

## 🛠️ 高级配置

### 使用代理

```bash
# 设置 HTTP 代理
export HTTP_PROXY=http://proxy.example.com:8080
export HTTPS_PROXY=http://proxy.example.com:8080

# 然后运行安装脚本
./install-claude-code.sh
```

### 自定义 npm 镜像

```bash
# 编辑 ~/.npmrc
vim ~/.npmrc

# 添加自定义镜像
registry=https://your-custom-mirror.com
```

### 项目级配置

```bash
# 在项目目录创建 .npmrc
echo "registry=https://registry.npmmirror.com" > .npmrc
```

## 🔍 故障排查

### 问题：Node.js 安装失败

**Linux/macOS**：
```bash
# 手动安装 NVM
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash
source ~/.bashrc
nvm install --lts
```

**Windows**：
```cmd
# 手动下载安装
# https://nodejs.org/
# 或
# https://npmmirror.com/mirrors/node/
```

### 问题：网络连接超时

```bash
# 使用镜像源
npm config set registry https://registry.npmmirror.com

# 或设置代理
export HTTP_PROXY=http://proxy.example.com:8080
export HTTPS_PROXY=http://proxy.example.com:8080
```

### 问题：命令找不到

**Linux/macOS**：
```bash
# 刷新环境变量
source ~/.bashrc
# 或
source ~/.zshrc
```

**Windows**：
```cmd
REM 重启命令提示窗口
REM 或注销后重新登录
```

## 📚 相关资源

### 官方文档
- [Claude Code 官方文档](https://docs.anthropic.com/en/)
- [Claude Code 安装指南](https://www.morphllm.com/install-claude-code)

### 镜像服务
- [npmmirror 镜像站](https://npmmirror.com/)
- [Node.js 中国镜像](https://npmmirror.com/mirrors/node/)

### 相关工具
- [ZCF - Zero Config Framework](https://github.com/UfoMiao/zcf)
- [NVM - Node Version Manager](https://github.com/nvm-sh/nvm)

## 📝 开发说明

### 脚本结构

```
install-claude-code.sh
├── detect_os()           # 检测操作系统
├── detect_network()      # 检测网络环境
├── check_nodejs()        # 检查 Node.js
├── install_nodejs()      # 安装 Node.js
├── configure_npm_mirror() # 配置镜像源
├── install_claude_code()  # 安装 Claude Code
└── install_zcf()         # 安装 ZCF（可选）
```

### 扩展开发

如需添加新功能：

1. 在相应的脚本文件中添加新函数
2. 遵循现有的日志格式和错误处理
3. 确保跨平台兼容性
4. 更新文档

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

## 📄 许可证

MIT License

---

**Sources:**
- [How to Install Claude Code (2026): Every Platform, One Command](https://www.morphllm.com/install-claude-code)
- [2026年npm淘宝镜像最新配置指南](https://comate.baidu.com/zh/page/xy7y7bn4gmz)
- [npm、yarn、pnpm 设置最新国内镜像源](https://ai.codefather.cn/post/1915410646156521473)
- [Claude Code 2026 最新保姆级安装指南](https://cloud.tencent.com/developer/article/2626713)
- [UfoMiao/zcf: Zero-Config Code Flow](https://github.com/UfoMiao/zcf)
