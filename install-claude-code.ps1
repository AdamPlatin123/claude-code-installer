# =============================================================================
# Claude Code 一键安装脚本 (Windows PowerShell)
# 功能：自动检测网络环境，安装 Node.js，配置镜像源，安装 Claude Code
# 版本：1.0.0
# 日期：2026-04-01
# =============================================================================

#Requires -Version 5.1

# 设置错误处理
$ErrorActionPreference = "Stop"

# 颜色函数
function Write-Info {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor Cyan
}

function Write-Success {
    param([string]$Message)
    Write-Host "[SUCCESS] $Message" -ForegroundColor Green
}

function Write-Warn {
    param([string]$Message)
    Write-Host "[WARN] $Message" -ForegroundColor Yellow
}

function Write-Error-Msg {
    param([string]$Message)
    Write-Host "[ERROR] $Message" -ForegroundColor Red
}

# 检测网络环境
function Test-NetworkEnvironment {
    Write-Info "检测网络环境..."

    $inChina = $false

    try {
        # 测试连接 google.com
        $pingGoogle = Test-Connection -ComputerName "google.com" -Count 1 -Quiet -TimeoutSeconds 2
        if ($pingGoogle) {
            Write-Success "网络环境：国际网络"
            return $inChina
        }
    } catch {
        # 忽略错误
    }

    # 如果失败，假设在中国
    $inChina = $true
    Write-Warn "网络环境：中国大陆（将使用镜像加速）"
    return $inChina
}

# 检测 Node.js
function Test-NodeJs {
    Write-Info "检查 Node.js 安装状态..."

    try {
        $nodeVersion = node -v
        Write-Success "Node.js 已安装: $nodeVersion"
        return $true
    } catch {
        Write-Warn "Node.js 未安装"
        return $false
    }
}

# 安装 Node.js
function Install-NodeJs {
    param([bool]$InChina)

    Write-Info "准备安装 Node.js..."

    $tempDir = Join-Path $env:TEMP "claude-code-install"
    if (-not (Test-Path $tempDir)) {
        New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
    }

    # 下载 URL
    if ($InChina) {
        Write-Info "使用中国镜像下载 Node.js..."
        $nodeUrl = "https://npmmirror.com/mirrors/node/v20.11.0/node-v20.11.0-x64.msi"
    } else {
        Write-Info "使用官方源下载 Node.js..."
        $nodeUrl = "https://nodejs.org/dist/v20.11.0/node-v20.11.0-x64.msi"
    }

    $installerPath = Join-Path $tempDir "node-installer.msi"

    # 下载安装程序
    Write-Info "正在下载 Node.js 安装程序..."
    Write-Info "下载地址: $nodeUrl"

    try {
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri $nodeUrl -OutFile $installerPath -UseBasicParsing
        Write-Success "下载完成"
    } catch {
        Write-Error-Msg "下载 Node.js 失败: $_"
        Write-Info "请手动下载并安装 Node.js: https://nodejs.org/"
        throw
    }

    # 安装 Node.js
    Write-Info "正在安装 Node.js..."

    try {
        $installArgs = @(
            "/i"
            "`"$installerPath`""
            "/qb"
            "/norestart"
        )

        $process = Start-Process "msiexec.exe" -ArgumentList $installArgs -Wait -PassThru

        if ($process.ExitCode -ne 0) {
            throw "安装失败，退出代码: $($process.ExitCode)"
        }

        Write-Success "Node.js 安装完成"

        # 刷新环境变量
        Write-Info "刷新环境变量..."
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

        # 验证安装
        Start-Sleep -Seconds 3
        $nodeVersion = node -v
        Write-Success "Node.js 安装成功: $nodeVersion"

    } catch {
        Write-Error-Msg "Node.js 安装失败: $_"
        throw
    }
}

# 配置 npm 镜像源
function Set-NpmMirror {
    param([bool]$InChina)

    Write-Info "配置 npm 镜像源..."

    if ($InChina) {
        npm config set registry "https://registry.npmmirror.com"
        Write-Success "已配置中国镜像源: https://registry.npmmirror.com"
    } else {
        npm config set registry "https://registry.npmjs.org"
        Write-Success "已配置官方源: https://registry.npmjs.org"
    }

    # 显示当前 registry
    $currentRegistry = npm config get registry
    Write-Info "当前 registry: $currentRegistry"
}

# 安装 Claude Code
function Install-ClaudeCode {
    param([bool]$InChina)

    Write-Info "开始安装 Claude Code..."

    if ($InChina) {
        Write-Info "检测到中国网络环境"
        if ($env:HTTP_PROXY) {
            Write-Info "使用 HTTP 代理: $env:HTTP_PROXY"
        }
        if ($env:HTTPS_PROXY) {
            Write-Info "使用 HTTPS 代理: $env:HTTPS_PROXY"
        }
    }

    # 使用官方安装脚本
    Write-Info "使用官方安装脚本安装 Claude Code..."

    try {
        # 设置 TLS 1.2
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

        # 下载并执行安装脚本
        $installScript = Invoke-WebRequest -Uri "https://claude.ai/install.sh" -UseBasicParsing | Select-Object -ExpandProperty Content

        # 将 bash 脚本转换为 PowerShell 命令（简化版）
        # 实际上，Windows 上应该使用官方的 PowerShell 安装方法

        # 尝试使用官方的 PowerShell 安装
        $ProgressPreference = 'SilentlyContinue'
        irm https://claude.ai/install.ps1 | iex

        # 验证安装
        Start-Sleep -Seconds 2
        $claudeVersion = claude --version
        Write-Success "Claude Code 安装成功: $claudeVersion"

    } catch {
        Write-Error-Msg "Claude Code 安装失败: $_"
        Write-Info "请尝试手动安装或检查网络连接"
        Write-Info "手动安装: irm https://claude.ai/install.ps1 | iex"
        throw
    }
}

# 安装 ZCF（可选）
function Install-ZCF {
    param([bool]$InChina)

    $response = Read-Host "是否安装 ZCF（零配置框架）？[y/N]"

    if ($response -eq 'y' -or $response -eq 'Y') {
        Write-Info "安装 ZCF..."

        try {
            if ($InChina) {
                npm install -g @ufomiao/zcf --registry="https://registry.npmmirror.com"
            } else {
                npm install -g @ufomiao/zcf
            }

            # 验证安装
            $zcfPath = Get-Command zcf -ErrorAction SilentlyContinue
            if ($zcfPath) {
                Write-Success "ZCF 安装成功"
                Write-Info "使用 'npx zcf' 或 'zcf' 命令启动"
            } else {
                Write-Warn "ZCF 安装完成，但需要刷新环境变量"
                Write-Info "稍后可以执行: npx zcf"
            }
        } catch {
            Write-Warn "ZCF 安装失败: $_"
            Write-Info "稍后可以手动执行: npx zcf"
        }
    }
}

# 主函数
function Main {
    Write-Host "======================================" -ForegroundColor Green
    Write-Host "  Claude Code 一键安装脚本" -ForegroundColor Green
    Write-Host "  版本: 1.0.0" -ForegroundColor Green
    Write-Host "======================================" -ForegroundColor Green
    Write-Host ""

    # 检查管理员权限
    $isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $isAdmin) {
        Write-Warn "建议以管理员身份运行此脚本以获得最佳体验"
        Write-Info "继续安装可能需要在用户级别安装软件..."
        Write-Host ""
    }

    # 检测网络环境
    $inChina = Test-NetworkEnvironment
    Write-Host ""

    # 检查并安装 Node.js
    $hasNodeJs = Test-NodeJs
    if (-not $hasNodeJs) {
        $response = Read-Host "是否自动安装 Node.js？[Y/n]"
        if ($response -ne 'n' -and $response -ne 'N') {
            Install-NodeJs -InChina $inChina
            Write-Host ""
        } else {
            Write-Error-Msg "Node.js 是运行 Claude Code 的必需依赖"
            Read-Host "按 Enter 键退出"
            exit 1
        }
    }

    # 配置 npm 镜像源
    Set-NpmMirror -InChina $inChina
    Write-Host ""

    # 安装 Claude Code
    Install-ClaudeCode -InChina $inChina
    Write-Host ""

    # 可选：安装 ZCF
    Install-ZCF -InChina $inChina

    Write-Host ""
    Write-Host "======================================" -ForegroundColor Green
    Write-Host "  安装完成！" -ForegroundColor Green
    Write-Host "======================================" -ForegroundColor Green
    Write-Host ""
    Write-Info "快速开始："
    Write-Host "  1. 运行 'claude --version' 验证安装" -ForegroundColor White
    Write-Host "  2. 运行 'claude' 启动 Claude Code" -ForegroundColor White
    Write-Host "  3. 运行 'npx zcf' 配置 ZCF（可选）" -ForegroundColor White
    Write-Host ""
    Write-Warn "如果命令不可用，请重启 PowerShell 窗口或注销后重新登录"
    Write-Host ""

    Read-Host "按 Enter 键退出"
}

# 执行主函数
try {
    Main
} catch {
    Write-Error-Msg "安装过程中发生错误: $_"
    Write-Host ""
    Read-Host "按 Enter 键退出"
    exit 1
}
