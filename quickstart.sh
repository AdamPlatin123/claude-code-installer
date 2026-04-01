#!/bin/bash
################################################################################
# Claude Code 快速启动脚本（类似 npx zcf）
# 功能：无需安装，直接下载并运行，自动配置环境
# 用法：curl -fsSL https://your-repo/quickstart.sh | bash
# 版本：1.0.0
################################################################################

set -e

# 颜色定义
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 日志函数
log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }

# 显示菜单
show_menu() {
    echo ""
    echo "======================================"
    echo "  Claude Code 快速启动菜单"
    echo "======================================"
    echo ""
    echo "1) 完整安装（Node.js + Claude Code + ZCF）"
    echo "2) 仅安装 Claude Code"
    echo "3) 仅安装 ZCF（零配置框架）"
    echo "4) 配置 API 密钥"
    echo "5) 查看安装状态"
    echo "6) 退出"
    echo ""
    echo -n "请选择操作 [1-6]: "
}

# 完整安装
full_install() {
    log_info "开始完整安装..."
    bash <(curl -fsSL https://raw.githubusercontent.com/your-repo/install-claude-code.sh)
}

# 仅安装 Claude Code
install_claude_only() {
    log_info "安装 Claude Code..."

    # 检查 Node.js
    if ! command -v node &> /dev/null; then
        log_warn "Node.js 未安装，正在安装..."
        install_nodejs
    fi

    # 配置镜像
    configure_mirror

    # 安装 Claude Code
    curl -fsSL https://claude.ai/install.sh | bash
    log_success "Claude Code 安装完成！"
}

# 仅安装 ZCF
install_zcf_only() {
    log_info "安装 ZCF..."

    # 检查 Node.js
    if ! command -v node &> /dev/null; then
        log_warn "Node.js 未安装，正在安装..."
        install_nodejs
    fi

    # 配置镜像
    configure_mirror

    # 安装 ZCF
    if ping -c 1 -W 2 google.com &> /dev/null; then
        npm install -g @ufomiao/zcf
    else
        npm install -g @ufomiao/zcf --registry=https://registry.npmmirror.com
    fi

    log_success "ZCF 安装完成！使用 'npx zcf' 启动"
}

# 配置 API 密钥
configure_api() {
    log_info "配置 Claude API 密钥..."
    echo ""
    echo "请选择 API 提供商："
    echo "1) Anthropic 官方"
    echo "2) OpenAI"
    echo "3) 自定义端点"
    echo ""
    echo -n "请选择 [1-3]: "
    read -r choice

    case $choice in
        1)
            echo -n "请输入 Anthropic API Key: "
            read -s api_key
            echo ""
            claude config set api_key "$api_key"
            ;;
        2)
            echo -n "请输入 OpenAI API Key: "
            read -s api_key
            echo ""
            claude config set api_key "$api_key"
            claude config set api_provider openai
            ;;
        3)
            echo -n "请输入自定义端点 URL: "
            read -r endpoint
            echo -n "请输入 API Key: "
            read -s api_key
            echo ""
            claude config set api_endpoint "$endpoint"
            claude config set api_key "$api_key"
            ;;
        *)
            log_warn "无效选择"
            ;;
    esac
}

# 查看安装状态
show_status() {
    echo ""
    echo "======================================"
    echo "  安装状态"
    echo "======================================"
    echo ""

    # Node.js
    if command -v node &> /dev/null; then
        echo -e "✅ Node.js: $(node -v)"
    else
        echo -e "❌ Node.js: 未安装"
    fi

    # npm
    if command -v npm &> /dev/null; then
        echo -e "✅ npm: $(npm -v)"
    else
        echo -e "❌ npm: 未安装"
    fi

    # Claude Code
    if command -v claude &> /dev/null; then
        echo -e "✅ Claude Code: $(claude --version)"
    else
        echo -e "❌ Claude Code: 未安装"
    fi

    # ZCF
    if command -v zcf &> /dev/null || npm list -g @ufomiao/zcf &> /dev/null; then
        echo -e "✅ ZCF: 已安装（使用 'npx zcf' 启动）"
    else
        echo -e "❌ ZCF: 未安装"
    fi

    # API 配置
    if [ -f ~/.config/claude-code/config.json ]; then
        echo -e "✅ API 配置: 已配置"
    else
        echo -e "⚠️  API 配置: 未配置"
    fi

    echo ""
}

# 主循环
main() {
    # 如果有命令行参数，直接执行
    if [ $# -gt 0 ]; then
        case "$1" in
            i|install|full)
                full_install
                ;;
            claude)
                install_claude_only
                ;;
            zcf)
                install_zcf_only
                ;;
            api|config)
                configure_api
                ;;
            status)
                show_status
                ;;
            *)
                echo "用法: $0 [install|claude|zcf|api|status]"
                exit 1
                ;;
        esac
        exit 0
    fi

    # 交互式菜单
    while true; do
        show_menu
        read -r choice

        case $choice in
            1)
                full_install
                ;;
            2)
                install_claude_only
                ;;
            3)
                install_zcf_only
                ;;
            4)
                configure_api
                ;;
            5)
                show_status
                ;;
            6)
                log_info "退出"
                exit 0
                ;;
            *)
                log_warn "无效选择，请重试"
                ;;
        esac

        echo ""
        read -p "按 Enter 键继续..."
    done
}

# 运行主函数
main "$@"
