@echo off
REM =============================================================================
REM Claude Code 一键安装脚本 (Windows CMD)
REM 功能：自动检测网络环境，安装 Node.js，配置镜像源，安装 Claude Code
REM 版本：1.0.0
REM 日期：2026-04-01
REM =============================================================================

setlocal enabledelayedexpansion

REM 颜色设置（Windows 10+）
set "INFO=[INFO]"
set "SUCCESS=[SUCCESS]"
set "WARN=[WARN]"
set "ERROR=[ERROR]"

REM 日志函数
:log_info
echo %INFO% %~1
goto :eof

:log_success
echo %SUCCESS% %~1
goto :eof

:log_warn
echo %WARN% %~1
goto :eof

:log_error
echo %ERROR% %~1
goto :eof

REM 检测网络环境
:detect_network
call :log_info "检测网络环境..."

REM 尝试 ping google.com
ping -n 1 -w 2000 google.com >nul 2>&1
if %errorlevel% equ 0 (
    set IN_CHINA=0
    call :log_success "网络环境：国际网络"
) else (
    set IN_CHINA=1
    call :log_warn "网络环境：中国大陆（将使用镜像加速）"
)
goto :eof

REM 检测 Node.js
:check_nodejs
call :log_info "检查 Node.js 安装状态..."

where node >nul 2>&1
if %errorlevel% equ 0 (
    for /f "delims=" %%i in ('node -v') do set NODE_VERSION=%%i
    call :log_success "Node.js 已安装: !NODE_VERSION!"
    exit /b 0
) else (
    call :log_warn "Node.js 未安装"
    exit /b 1
)

REM 安装 Node.js
:install_nodejs
call :log_info "准备安装 Node.js..."

REM 下载 Node.js 安装程序
if !IN_CHINA! equ 1 (
    call :log_info "使用中国镜像下载 Node.js..."
    set "NODE_URL=https://npmmirror.com/mirrors/node/v20.11.0/node-v20.11.0-x64.msi"
) else (
    call :log_info "使用官方源下载 Node.js..."
    set "NODE_URL=https://nodejs.org/dist/v20.11.0/node-v20.11.0-x64.msi"
)

REM 创建临时目录
set "TEMP_DIR=%TEMP%\claude-code-install"
if not exist "%TEMP_DIR%" mkdir "%TEMP_DIR%"

set "NODE_INSTALLER=%TEMP_DIR%\node-installer.msi"

REM 下载安装程序
call :log_info "正在下载 Node.js 安装程序..."
call :log_info "下载地址: !NODE_URL!"

REM 使用 PowerShell 下载
powershell -Command "& {Invoke-WebRequest -Uri '!NODE_URL!' -OutFile '%NODE_INSTALLER%'}"

if %errorlevel% neq 0 (
    call :log_error "下载 Node.js 失败"
    call :log_info "请手动下载并安装 Node.js: https://nodejs.org/"
    pause
    exit /b 1
)

REM 安装 Node.js
call :log_info "正在安装 Node.js..."
msiexec /i "%NODE_INSTALLER%" /qb /norestart

if %errorlevel% neq 0 (
    call :log_error "Node.js 安装失败"
    pause
    exit /b 1
)

REM 刷新环境变量
call :log_info "刷新环境变量..."
call :refresh_env

REM 验证安装
timeout /t 5 /nobreak >nul
where node >nul 2>&1
if %errorlevel% equ 0 (
    for /f "delims=" %%i in ('node -v') do set NODE_VERSION=%%i
    call :log_success "Node.js 安装完成: !NODE_VERSION!"
) else (
    call :log_warn "Node.js 安装完成，但需要重启命令提示窗口"
)

goto :eof

REM 刷新环境变量
:refresh_env
REM 更新 PATH 环境变量
for /f "delims=" %%i in ('path') do set "PATH=%%i"
goto :eof

REM 配置 npm 镜像源
:configure_npm_mirror
call :log_info "配置 npm 镜像源..."

if !IN_CHINA! equ 1 (
    npm config set registry https://registry.npmmirror.com
    call :log_success "已配置中国镜像源: https://registry.npmmirror.com"
) else (
    npm config set registry https://registry.npmjs.org
    call :log_success "已配置官方源: https://registry.npmjs.org"
)

REM 显示当前 registry
for /f "delims=" %%i in ('npm config get registry') do set CURRENT_REGISTRY=%%i
call :log_info "当前 registry: !CURRENT_REGISTRY!"
goto :eof

REM 安装 Claude Code
:install_claude_code
call :log_info "开始安装 Claude Code..."

REM 如果在中国，设置代理（如果可用）
if !IN_CHINA! equ 1 (
    call :log_info "检测到中国网络环境"
    if not "%HTTP_PROXY%"=="" (
        call :log_info "使用 HTTP 代理: %HTTP_PROXY%"
    )
    if not "%HTTPS_PROXY%"=="" (
        call :log_info "使用 HTTPS 代理: %HTTPS_PROXY%"
    )
)

REM 使用 PowerShell 安装（推荐）
call :log_info "使用官方安装脚本安装 Claude Code..."

REM 创建临时 PowerShell 脚本
set "PS_SCRIPT=%TEMP_DIR%\install-claude.ps1"

echo $ProgressPreference = 'SilentlyContinue' > "%PS_SCRIPT%"
echo Set-ExecutionPolicy Bypass -Scope Process -Force >> "%PS_SCRIPT%"
echo irm https://claude.ai/install.sh | iex >> "%PS_SCRIPT%"

REM 执行安装
powershell -ExecutionPolicy Bypass -File "%PS_SCRIPT%"

REM 验证安装
timeout /t 3 /nobreak >nul
where claude >nul 2>&1
if %errorlevel% equ 0 (
    for /f "delims=" %%i in ('claude --version') do set CLAUDE_VERSION=%%i
    call :log_success "Claude Code 安装成功: !CLAUDE_VERSION!"
) else (
    call :log_error "Claude Code 安装失败"
    call :log_info "请尝试手动安装或检查网络连接"
    call :log_info "手动安装: irm https://claude.ai/install.sh ^| iex"
    pause
    exit /b 1
)

goto :eof

REM 安装 ZCF（可选）
:install_zcf
echo.
set /p INSTALL_ZCF="是否安装 ZCF（零配置框架）？[y/N]: "
if /i "%INSTALL_ZCF%"=="y" (
    call :log_info "安装 ZCF..."

    if !IN_CHINA! equ 1 (
        npm install -g @ufomiao/zcf --registry=https://registry.npmmirror.com
    ) else (
        npm install -g @ufomiao/zcf
    )

    where zcf >nul 2>&1
    if %errorlevel% equ 0 (
        call :log_success "ZCF 安装成功"
        call :log_info "使用 'npx zcf' 或 'zcf' 命令启动"
    ) else (
        call :log_warn "ZCF 安装失败，请稍后手动执行: npx zcf"
    )
)
goto :eof

REM 主函数
:main
echo =====================================
echo   Claude Code 一键安装脚本
echo   版本: 1.0.0
echo =====================================
echo.

REM 检测网络环境
call :detect_network
echo.

REM 检查并安装 Node.js
call :check_nodejs
if %errorlevel% neq 0 (
    set /p INSTALL_NODE="是否自动安装 Node.js？[Y/n]: "
    if /i not "%INSTALL_NODE%"=="n" (
        call :install_nodejs
        echo.
    ) else (
        call :log_error "Node.js 是运行 Claude Code 的必需依赖"
        pause
        exit /b 1
    )
)

REM 配置 npm 镜像源
call :configure_npm_mirror
echo.

REM 安装 Claude Code
call :install_claude_code
echo.

REM 可选：安装 ZCF
call :install_zcf

echo.
echo =====================================
echo   安装完成！
echo =====================================
echo.
call :log_info "快速开始："
echo   1. 运行 'claude --version' 验证安装
echo   2. 运行 'claude' 启动 Claude Code
echo   3. 运行 'npx zcf' 配置 ZCF（可选）
echo.
call :log_warn "如果命令不可用，请重启命令提示窗口或注销后重新登录"
echo.

pause
