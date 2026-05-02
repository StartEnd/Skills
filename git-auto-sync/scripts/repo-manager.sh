#!/usr/bin/env bash

# GitHub Repository Manager
# 自动创建和配置GitHub仓库

set -euo pipefail

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() { echo -e "${BLUE}ℹ${NC} $1"; }
log_success() { echo -e "${GREEN}✓${NC} $1"; }
log_warning() { echo -e "${YELLOW}⚠${NC} $1"; }
log_error() { echo -e "${RED}✗${NC} $1"; }

# 检查GitHub CLI
check_gh_cli() {
    if ! command -v gh &> /dev/null; then
        log_error "GitHub CLI (gh) 未安装"
        log_info "请访问: https://cli.github.com/ 安装"
        exit 1
    fi

    # 检查认证状态
    if ! gh auth status &> /dev/null; then
        log_error "GitHub CLI 未认证"
        log_info "运行 'gh auth login' 进行认证"
        exit 1
    fi

    log_success "GitHub CLI 已就绪"
}

# 检查仓库是否存在
check_repo_exists() {
    local repo_name="$1"
    local username=$(gh api user --jq .login)

    if gh repo view "$username/$repo_name" &> /dev/null; then
        echo "true"
    else
        echo "false"
    fi
}

# 创建GitHub仓库
create_github_repo() {
    local repo_name="$1"
    local visibility="$2"
    local description="$3"

    log_info "正在创建GitHub仓库: $repo_name"

    local visibility_flag=""
    if [[ "$visibility" == "public" ]]; then
        visibility_flag="--public"
    else
        visibility_flag="--private"
    fi

    if gh repo create "$repo_name" $visibility_flag --description "$description" --source=. --remote=origin; then
        log_success "仓库创建成功"
        local username=$(gh api user --jq .login)
        echo "https://github.com/$username/$repo_name"
    else
        log_error "仓库创建失败"
        exit 1
    fi
}

# 配置远程仓库
setup_remote() {
    local repo_url="$1"

    # 检查是否已有origin
    if git remote get-url origin &> /dev/null; then
        log_warning "已存在origin远程仓库"
        local current_url=$(git remote get-url origin)
        log_info "当前URL: $current_url"

        if [[ "$current_url" != "$repo_url" ]]; then
            read -p "是否更新为新URL? (y/N): " -n 1 -r
            echo
            if [[ $REPLY =~ ^[Yy]$ ]]; then
                git remote set-url origin "$repo_url"
                log_success "远程仓库URL已更新"
            fi
        fi
    else
        git remote add origin "$repo_url"
        log_success "远程仓库已配置"
    fi
}

# 获取仓库信息
get_repo_info() {
    local repo_name="$1"
    local username=$(gh api user --jq .login)

    gh api "repos/$username/$repo_name" --jq '{
        name: .name,
        url: .html_url,
        visibility: .private,
        default_branch: .default_branch,
        created_at: .created_at
    }'
}

# 初始推送
initial_push() {
    local branch="${1:-main}"

    log_info "正在推送到远程仓库..."

    # 检查是否有提交
    if ! git rev-parse HEAD &> /dev/null; then
        log_warning "没有提交记录,先创建初始提交"
        git add .
        git commit -m "chore: 初始化项目" || true
    fi

    # 获取当前分支
    local current_branch=$(git branch --show-current)

    # 如果当前分支不是目标分支,尝试创建/切换
    if [[ "$current_branch" != "$branch" ]]; then
        if git show-ref --quiet refs/heads/$branch; then
            git checkout "$branch"
        else
            git checkout -b "$branch"
        fi
    fi

    # 推送
    if git push -u origin "$branch"; then
        log_success "推送成功"
    else
        log_error "推送失败"
        exit 1
    fi
}

# 交互式创建仓库
interactive_create() {
    echo ""
    log_info "=== GitHub仓库创建向导 ==="
    echo ""

    # 获取仓库名称
    local default_name=$(basename "$(pwd)")
    read -p "仓库名称 [$default_name]: " repo_name
    repo_name=${repo_name:-$default_name}

    # 检查是否已存在
    if [[ $(check_repo_exists "$repo_name") == "true" ]]; then
        log_warning "仓库 $repo_name 已存在"
        read -p "是否使用现有仓库? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            log_info "操作取消"
            exit 0
        fi

        local username=$(gh api user --jq .login)
        local repo_url="https://github.com/$username/$repo_name"
        setup_remote "$repo_url"
        return
    fi

    # 仓库可见性
    read -p "仓库可见性 (public/private) [private]: " visibility
    visibility=${visibility:-private}

    # 仓库描述
    read -p "仓库描述 (可选): " description
    description=${description:-""}

    echo ""
    log_info "即将创建仓库:"
    echo "  名称: $repo_name"
    echo "  可见性: $visibility"
    echo "  描述: $description"
    echo ""

    read -p "确认创建? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        log_info "操作取消"
        exit 0
    fi

    # 创建仓库
    local repo_url=$(create_github_repo "$repo_name" "$visibility" "$description")

    log_success "仓库已创建: $repo_url"

    # 询问是否立即推送
    read -p "是否立即推送代码? (Y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Nn]$ ]]; then
        initial_push "main"
    fi
}

# 显示仓库状态
show_repo_status() {
    log_info "=== 仓库状态 ==="

    # Git状态
    echo ""
    log_info "本地仓库:"
    if git rev-parse --git-dir &> /dev/null; then
        local branch=$(git branch --show-current)
        local commit=$(git rev-parse --short HEAD 2>/dev/null || echo "无提交")
        echo "  分支: $branch"
        echo "  提交: $commit"

        if git remote get-url origin &> /dev/null; then
            local remote_url=$(git remote get-url origin)
            echo "  远程: $remote_url"

            # 提取仓库名称
            if [[ $remote_url =~ github\.com[:/]([^/]+)/([^/\.]+) ]]; then
                local username="${BASH_REMATCH[1]}"
                local repo_name="${BASH_REMATCH[2]}"

                echo ""
                log_info "GitHub仓库信息:"
                get_repo_info "$repo_name" | while IFS= read -r line; do
                    echo "  $line"
                done
            fi
        else
            echo "  远程: 未配置"
        fi
    else
        log_warning "不是Git仓库"
    fi

    echo ""
}

# 主函数
main() {
    local command="${1:-}"

    check_gh_cli

    case "$command" in
        create)
            interactive_create
            ;;
        status)
            show_repo_status
            ;;
        push)
            local branch="${2:-main}"
            initial_push "$branch"
            ;;
        *)
            log_info "用法: $0 {create|status|push [branch]}"
            echo ""
            echo "命令:"
            echo "  create  - 创建GitHub仓库(交互式)"
            echo "  status  - 显示仓库状态"
            echo "  push    - 推送到远程仓库"
            exit 1
            ;;
    esac
}

main "$@"
