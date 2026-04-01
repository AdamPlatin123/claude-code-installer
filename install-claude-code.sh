#!/bin/bash
################################################################################
# Claude Code 一键安装脚本 (Linux/macOS)
# 功能：自动检测网络环境，安装 Node.js（如需要），配置镜像源，安装 Claude Code
# 版本：1.0.0
# 日期：2026-04-01
################################################################################

set -e  # 遇到错误立即退出

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 日志函数
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检测操作系统
detect_os() {
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        OS="linux"
        if [ -f /etc/os-release ]; then
            . /etc/os-release
            DISTRO=$ID
        fi
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        OS="macos"
    else
        log_error "不支持的操作系统: $OSTYPE"
        exit 1
    fi
    log_info "检测到操作系统: $OS"
}

# 检测网络环境（判断是否在中国）
detect_network() {
    log_info "检测网络环境..."

    # 测试连接 google.com
    if timeout 5 ping -c 1 google.com > /dev/null 2>&1; then
        IN_CHINA=false
        log_success "网络环境：国际网络"
    else
        IN_CHINA=true
        log_warn "网络环境：中国大陆（将使用镜像加速）"
    fi
}

# 检测 Node.js 是否已安装
check_nodejs() {
    log_info "检查 Node.js 安装状态..."

    if command -v node &> /dev/null; then
        NODE_VERSION=$(node -v)
        log_success "Node.js 已安装: $NODE_VERSION"
        return 0
    else
        log_warn "Node.js 未安装"
        return 1
    fi
}

# 安装 Node.js
install_nodejs() {
    log_info "准备安装 Node.js..."

    if [ "$OS" == "linux" ]; then
        if [ "$IN_CHINA" = true ]; then
            # 使用 nvm 安装（中国镜像）
            log_info "使用 NVM 安装 Node.js（中国镜像）..."
            export NVM_NODEJS_ORG_MIRROR=https://npmmirror.com/mirrors/node/
            curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash
            export NVM_DIR="$HOME/.nvm"
            [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
            nvm install --lts
            nvm use --lts
        else
            # 使用官方源
            log_info "使用 NVM 安装 Node.js（官方源）..."
            curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash
            export NVM_DIR="$HOME/.nvm"
            [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
            nvm install --lts
            nvm use --lts
        fi
    elif [ "$OS" == "macos" ]; then
        if command -v brew &> /dev/null; then
            log_info "使用 Homebrew 安装 Node.js..."
            brew install node
        else
            log_info "使用 NVM 安装 Node.js..."
            if [ "$IN_CHINA" = true ]; then
                export NVM_NODEJS_ORG_MIRROR=https://npmmirror.com/mirrors/node/
            fi
            curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash
            export NVM_DIR="$HOME/.nvm"
            [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
            nvm install --lts
            nvm use --lts
        fi
    fi

    log_success "Node.js 安装完成: $(node -v)"
}

# 配置 npm 镜像源
configure_npm_mirror() {
    log_info "配置 npm 镜像源..."

    if [ "$IN_CHINA" = true ]; then
        npm config set registry https://registry.npmmirror.com
        log_success "已配置中国镜像源: https://registry.npmmirror.com"
    else
        npm config set registry https://registry.npmjs.org
        log_success "已配置官方源: https://registry.npmjs.org"
    fi

    # 显示当前 registry
    CURRENT_REGISTRY=$(npm config get registry)
    log_info "当前 registry: $CURRENT_REGISTRY"
}

# 安装 Claude Code
install_claude_code() {
    log_info "开始安装 Claude Code..."

    if [ "$IN_CHINA" = true ]; then
        # 中国环境：使用镜像加速 GitHub 访问
        log_info "检测到中国网络环境，配置 GitHub 镜像..."

        # 尝试使用常见的 GitHub 代理
        GITHUB_PROXIES=(
            "https://ghproxy.com/"
            "https://mirror.ghproxy.com/"
            "https://ghproxy.net/"
        )

        # 设置环境变量以便 install.sh 脚本使用
        export HTTPS_PROXY="${HTTPS_PROXY:-}"
        export HTTP_PROXY="${HTTP_PROXY:-}"
    fi

    # 使用官方安装脚本
    if [ -n "$HTTP_PROXY" ] || [ -n "$HTTPS_PROXY" ]; then
        log_info "使用代理安装 Claude Code..."
    fi

    curl -fsSL https://claude.ai/install.sh | bash

    # 验证安装
    if command -v claude &> /dev/null; then
        CLAUDE_VERSION=$(claude --version)
        log_success "Claude Code 安装成功: $CLAUDE_VERSION"
    else
        log_error "Claude Code 安装失败"
        log_info "请尝试手动安装或检查网络连接"
        return 1
    fi
}

# 安装 zcf（可选）
install_zcf() {
    log_info "是否安装 ZCF（零配置框架）？[y/N]"
    read -r response

    if [[ "$response" =~ ^[Yy]$ ]]; then
        log_info "安装 ZCF..."

        if [ "$IN_CHINA" = true ]; then
            npm install -g @ufomiao/zcf --registry=https://registry.npmmirror.com
        else
            npm install -g @ufomiao/zcf
        fi

        if command -v zcf &> /dev/null; then
            log_success "ZCF 安装成功"
            log_info "使用 'npx zcf' 或 'zcf' 命令启动"
        else
            log_warn "ZCF 安装失败，请稍后手动执行: npx zcf"
        fi
    fi
}

# 主函数
main() {
    echo -e "${GREEN}=====================================${NC}"
    echo -e "${GREEN}  Claude Code 一键安装脚本${NC}"
    echo -e "${GREEN}  版本: 1.0.0${NC}"
    echo -e "${GREEN}=====================================${NC}"
    echo ""

    # 检测操作系统
    detect_os

    # 检测网络环境
    detect_network

    # 检查并安装 Node.js
    if ! check_nodejs; then
        log_info "是否自动安装 Node.js？[Y/n]"
        read -r response
        if [[ ! "$response" =~ ^[Nn]$ ]]; then
            install_nodejs
        else
            log_error "Node.js 是运行 Claude Code 的必需依赖"
            exit 1
        fi
    fi

    # 配置 npm 镜像源
    configure_npm_mirror

    # 安装 Claude Code
    install_claude_code

    # 可选：安装 zcf
    install_zcf

    echo ""
    echo -e "${GREEN}=====================================${NC}"
    echo -e "${GREEN}  安装完成！${NC}"
    echo -e "${GREEN}=====================================${NC}"
    echo ""
    log_info "快速开始："
    echo "  1. 运行 'claude --version' 验证安装"
    echo "  2. 运行 'claude' 启动 Claude Code"
    echo "  3. 运行 'npx zcf' 配置 ZCF（可选）"
    echo ""
}

# 执行主函数
main "$@"
