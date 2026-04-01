#!/bin/bash
################################################################################
# Claude Code 安装脚本测试工具
# 功能：验证安装脚本的各个功能模块
# 版本：1.0.0
################################################################################

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 统计变量
TESTS_PASSED=0
TESTS_FAILED=0
TESTS_TOTAL=0

# 测试函数
test_result() {
    local test_name="$1"
    local result="$2"
    local message="$3"

    TESTS_TOTAL=$((TESTS_TOTAL + 1))

    if [ "$result" = "0" ]; then
        echo -e "${GREEN}✓ PASS${NC} - $test_name"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}✗ FAIL${NC} - $test_name: $message"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
}

# 测试网络检测
test_network_detection() {
    echo ""
    echo "=== 测试网络检测功能 ==="

    # 测试 ping google.com
    if timeout 3 ping -c 1 google.com > /dev/null 2>&1; then
        test_result "Ping google.com" 0 ""
    else
        test_result "Ping google.com" 1 "无法连接"
    fi

    # 测试镜像源连接
    if curl -s --head https://registry.npmmirror.com > /dev/null 2>&1; then
        test_result "中国镜像源连接" 0 ""
    else
        test_result "中国镜像源连接" 1 "无法连接"
    fi
}

# 测试 Node.js 检测
test_nodejs_detection() {
    echo ""
    echo "=== 测试 Node.js 检测功能 ==="

    # 测试 node 命令
    if command -v node > /dev/null 2>&1; then
        NODE_VERSION=$(node -v)
        test_result "Node.js 检测" 0 "版本: $NODE_VERSION"
    else
        test_result "Node.js 检测" 1 "未安装"
    fi

    # 测试 npm 命令
    if command -v npm > /dev/null 2>&1; then
        NPM_VERSION=$(npm -v)
        test_result "npm 检测" 0 "版本: $NPM_VERSION"
    else
        test_result "npm 检测" 1 "未安装"
    fi
}

# 测试 npm 配置
test_npm_config() {
    echo ""
    echo "=== 测试 npm 配置功能 ==="

    # 测试 registry 获取
    if command -v npm > /dev/null 2>&1; then
        CURRENT_REGISTRY=$(npm config get registry)
        test_result "获取 registry" 0 "当前: $CURRENT_REGISTRY"
    else
        test_result "获取 registry" 1 "npm 未安装"
    fi
}

# 测试 Claude Code 检测
test_claude_detection() {
    echo ""
    echo "=== 测试 Claude Code 检测功能 ==="

    # 测试 claude 命令
    if command -v claude > /dev/null 2>&1; then
        CLAUDE_VERSION=$(claude --version)
        test_result "Claude Code 检测" 0 "版本: $CLAUDE_VERSION"
    else
        test_result "Claude Code 检测" 1 "未安装"
    fi

    # 测试配置文件
    if [ -f ~/.config/claude-code/config.json ]; then
        test_result "Claude Code 配置文件" 0 "存在"
    else
        test_result "Claude Code 配置文件" 1 "不存在"
    fi
}

# 测试脚本语法
test_script_syntax() {
    echo ""
    echo "=== 测试脚本语法 ==="

    # 测试 bash 脚本
    if bash -n /home/adam/install-claude-code.sh 2>/dev/null; then
        test_result "install-claude-code.sh 语法" 0 ""
    else
        test_result "install-claude-code.sh 语法" 1 "语法错误"
    fi

    # 测试 quickstart 脚本
    if bash -n /home/adam/quickstart.sh 2>/dev/null; then
        test_result "quickstart.sh 语法" 0 ""
    else
        test_result "quickstart.sh 语法" 1 "语法错误"
    fi
}

# 测试文件权限
test_file_permissions() {
    echo ""
    echo "=== 测试文件权限 ==="

    # 测试执行权限
    if [ -x /home/adam/install-claude-code.sh ]; then
        test_result "install-claude-code.sh 执行权限" 0 ""
    else
        test_result "install-claude-code.sh 执行权限" 1 "无执行权限"
    fi

    if [ -x /home/adam/quickstart.sh ]; then
        test_result "quickstart.sh 执行权限" 0 ""
    else
        test_result "quickstart.sh 执行权限" 1 "无执行权限"
    fi
}

# 测试镜像源速度
test_mirror_speed() {
    echo ""
    echo "=== 测试镜像源速度 ==="

    # 测试官方源
    echo -n "测试官方源速度... "
    START_TIME=$(date +%s%N)
    if curl -s https://registry.npmjs.org > /dev/null 2>&1; then
        END_TIME=$(date +%s%N)
        ELAPSED=$(( (END_TIME - START_TIME) / 1000000 ))
        echo "${ELAPSED}ms"
        test_result "官方源速度测试" 0 "${ELAPSED}ms"
    else
        echo "失败"
        test_result "官方源速度测试" 1 "无法连接"
    fi

    # 测试中国镜像源
    echo -n "测试中国镜像源速度... "
    START_TIME=$(date +%s%N)
    if curl -s https://registry.npmmirror.com > /dev/null 2>&1; then
        END_TIME=$(date +%s%N)
        ELAPSED=$(( (END_TIME - START_TIME) / 1000000 ))
        echo "${ELAPSED}ms"
        test_result "中国镜像源速度测试" 0 "${ELAPSED}ms"
    else
        echo "失败"
        test_result "中国镜像源速度测试" 1 "无法连接"
    fi
}

# 测试文档完整性
test_documentation() {
    echo ""
    echo "=== 测试文档完整性 ==="

    # 检查 README
    if [ -f /home/adam/README.md ]; then
        test_result "README.md 存在" 0 ""
    else
        test_result "README.md 存在" 1 "文件不存在"
    fi

    # 检查安装指南
    if [ -f /home/adam/INSTALL_GUIDE.md ]; then
        test_result "INSTALL_GUIDE.md 存在" 0 ""
    else
        test_result "INSTALL_GUIDE.md 存在" 1 "文件不存在"
    fi

    # 检查对比文档
    if [ -f /home/adam/COMPARISON.md ]; then
        test_result "COMPARISON.md 存在" 0 ""
    else
        test_result "COMPARISON.md 存在" 1 "文件不存在"
    fi
}

# 主测试函数
main() {
    echo -e "${BLUE}=====================================${NC}"
    echo -e "${BLUE}  Claude Code 安装脚本测试套件${NC}"
    echo -e "${BLUE}=====================================${NC}"
    echo ""

    # 运行所有测试
    test_network_detection
    test_nodejs_detection
    test_npm_config
    test_claude_detection
    test_script_syntax
    test_file_permissions
    test_mirror_speed
    test_documentation

    # 显示测试结果
    echo ""
    echo -e "${BLUE}=====================================${NC}"
    echo -e "${BLUE}  测试结果汇总${NC}"
    echo -e "${BLUE}=====================================${NC}"
    echo ""
    echo -e "总测试数: $TESTS_TOTAL"
    echo -e "${GREEN}通过: $TESTS_PASSED${NC}"
    echo -e "${RED}失败: $TESTS_FAILED${NC}"
    echo ""

    if [ $TESTS_FAILED -eq 0 ]; then
        echo -e "${GREEN}✓ 所有测试通过！${NC}"
        return 0
    else
        echo -e "${RED}✗ 有 $TESTS_FAILED 个测试失败${NC}"
        return 1
    fi
}

# 运行测试
main
exit $?
