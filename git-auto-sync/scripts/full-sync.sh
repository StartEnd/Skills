#!/usr/bin/env bash

# Full Sync Script
# 完整的提交和同步工作流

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

# 获取脚本目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 检查网络连接
check_network() {
    if ! ping -c 1 github.com &> /dev/null; then
        log_warning "无法连接到GitHub,请检查网络"
        return 1
    fi
    return 0
}

# 检查远程仓库
check_remote() {
    if ! git remote get-url origin &> /dev/null; then
        log_error "未配置远程仓库"
        log_info "运行 './repo-manager.sh create' 创建GitHub仓库"
        exit 1
    fi
}

# 拉取远程更新
pull_remote() {
    local branch="${1:-main}"

    log_info "检查远程更新..."

    # 获取远程更新
    git fetch origin

    # 检查是否有远程分支
    if git show-ref --quiet refs/remotes/origin/$branch; then
        # 检查是否有冲突
        local local_commit=$(git rev-parse HEAD)
        local remote_commit=$(git rev-parse origin/$branch)

        if [[ "$local_commit" == "$remote_commit" ]]; then
            log_info "已是最新版本"
        else
            # 检查是否可以快进合并
            if git merge-base --is-ancestor HEAD origin/$branch; then
                log_info "发现远程更新,正在拉取..."
                git pull origin $branch
                log_success "远程更新已合并"
            elif git merge-base --is-ancestor origin/$branch HEAD; then
                log_info "本地领先于远程"
            else
                log_warning "检测到分叉历史"
                log_info "建议手动解决冲突"
                read -p "是否尝试合并? (y/N): " -n 1 -r
                echo
                if [[ $REPLY =~ ^[Yy]$ ]]; then
                    git pull origin $branch
                else
                    exit 1
                fi
            fi
        fi
    else
        log_info "远程分支不存在,这是首次推送"
    fi
}

# 推送到远程
push_remote() {
    local branch="${1:-main}"

    log_info "正在推送到远程仓库..."

    # 检查当前分支
    local current_branch=$(git branch --show-current)

    if [[ "$current_branch" != "$branch" ]]; then
        log_warning "当前分支 ($current_branch) 与目标分支 ($branch) 不同"
        read -p "是否切换到 $branch 分支? (y/N): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            git checkout "$branch" || git checkout -b "$branch"
        else
            branch="$current_branch"
        fi
    fi

    # 推送
    if git push origin "$branch"; then
        log_success "推送成功"

        # 获取仓库URL
        local remote_url=$(git remote get-url origin)
        if [[ $remote_url =~ github\.com[:/]([^/]+)/([^/\.]+) ]]; then
            local username="${BASH_REMATCH[1]}"
            local repo_name="${BASH_REMATCH[2]}"
            local commit_hash=$(git rev-parse --short HEAD)

            echo ""
            log_success "查看提交: https://github.com/$username/$repo_name/commit/$commit_hash"
        fi
    else
        log_error "推送失败"

        # 检查是否是因为远程有新提交
        if git status | grep -q "Your branch is behind"; then
            log_info "远程仓库有新提交,需要先拉取"
            pull_remote "$branch"
            log_info "重新推送..."
            git push origin "$branch"
        else
            exit 1
        fi
    fi
}

# 显示同步状态
show_sync_status() {
    log_info "=== 同步状态 ==="
    echo ""

    # 本地状态
    git status --short --branch

    # 检查与远程的差异
    if git remote get-url origin &> /dev/null; then
        local branch=$(git branch --show-current)
        git fetch origin &> /dev/null || true

        if git show-ref --quiet refs/remotes/origin/$branch; then
            local ahead=$(git rev-list --count origin/$branch..HEAD)
            local behind=$(git rev-list --count HEAD..origin/$branch)

            echo ""
            if [[ $ahead -gt 0 ]]; then
                log_info "本地领先远程 $ahead 个提交"
            fi
            if [[ $behind -gt 0 ]]; then
                log_warning "本地落后远程 $behind 个提交"
            fi
            if [[ $ahead -eq 0 && $behind -eq 0 ]]; then
                log_success "本地与远程同步"
            fi
        fi
    fi

    echo ""
}

# 主工作流
main() {
    local commit_message="${1:-}"
    local branch="${2:-main}"

    log_info "开始完整同步工作流..."
    echo ""

    # 1. 检查远程仓库配置
    check_remote

    # 2. 检查网络连接
    if ! check_network; then
        log_warning "网络不可用,仅执行本地提交"
        "$SCRIPT_DIR/auto-commit.sh" "$commit_message"
        exit 0
    fi

    # 3. 拉取远程更新
    pull_remote "$branch"

    # 4. 执行自动提交
    if ! git diff-index --quiet HEAD -- 2>/dev/null || [[ -n $(git ls-files --others --exclude-standard) ]]; then
        log_info "检测到本地变更,执行提交..."
        "$SCRIPT_DIR/auto-commit.sh" "$commit_message"
    else
        log_info "没有本地变更"
    fi

    # 5. 推送到远程
    push_remote "$branch"

    # 6. 显示同步状态
    echo ""
    show_sync_status

    log_success "同步完成!"
}

# 显示帮助
show_help() {
    echo "用法: $0 [commit-message] [branch]"
    echo ""
    echo "参数:"
    echo "  commit-message  - 可选的提交信息(留空则自动生成)"
    echo "  branch          - 目标分支(默认: main)"
    echo ""
    echo "示例:"
    echo "  $0                              # 自动提交并同步到main分支"
    echo "  $0 \"feat: 添加新功能\"           # 使用自定义提交信息"
    echo "  $0 \"fix: 修复bug\" dev          # 同步到dev分支"
}

# 处理参数
if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
    show_help
    exit 0
fi

main "$@"
