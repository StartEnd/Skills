#!/usr/bin/env bash

# Git Auto Commit Script
# 智能分析变更并自动创建提交

set -euo pipefail

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 日志函数
log_info() { echo -e "${BLUE}ℹ${NC} $1"; }
log_success() { echo -e "${GREEN}✓${NC} $1"; }
log_warning() { echo -e "${YELLOW}⚠${NC} $1"; }
log_error() { echo -e "${RED}✗${NC} $1"; }

# 检查是否在git仓库中
check_git_repo() {
    if ! git rev-parse --git-dir > /dev/null 2>&1; then
        log_error "当前目录不是Git仓库"
        log_info "运行 'git init' 初始化仓库"
        exit 1
    fi
}

# 检查是否有变更
check_changes() {
    if git diff-index --quiet HEAD -- 2>/dev/null; then
        log_warning "没有检测到变更,无需提交"
        exit 0
    fi
}

# 分析文件变更
analyze_changes() {
    local new_files=$(git diff --cached --name-status | grep "^A" | wc -l | tr -d ' ')
    local modified_files=$(git diff --cached --name-status | grep "^M" | wc -l | tr -d ' ')
    local deleted_files=$(git diff --cached --name-status | grep "^D" | wc -l | tr -d ' ')

    echo "new:$new_files,modified:$modified_files,deleted:$deleted_files"
}

# 智能生成commit message
generate_commit_message() {
    local custom_msg="$1"

    # 如果提供了自定义消息,使用它
    if [[ -n "$custom_msg" ]]; then
        echo "$custom_msg"
        return
    fi

    # 获取变更的文件
    local changed_files=$(git diff --cached --name-only)
    local file_count=$(echo "$changed_files" | wc -l | tr -d ' ')

    # 分析变更类型
    local has_new=$(git diff --cached --name-status | grep -q "^A" && echo "true" || echo "false")
    local has_modified=$(git diff --cached --name-status | grep -q "^M" && echo "true" || echo "false")
    local has_deleted=$(git diff --cached --name-status | grep -q "^D" && echo "true" || echo "false")

    # 分析文件类型
    local has_code=$(echo "$changed_files" | grep -qE '\.(js|ts|py|go|java|rb|php|c|cpp|rs|swift)$' && echo "true" || echo "false")
    local has_config=$(echo "$changed_files" | grep -qE '\.(json|yaml|yml|toml|ini|conf)$' && echo "true" || echo "false")
    local has_docs=$(echo "$changed_files" | grep -qE '\.(md|txt|rst|adoc)$' && echo "true" || echo "false")
    local has_tests=$(echo "$changed_files" | grep -qE '(test|spec)\.' && echo "true" || echo "false")

    # 确定commit类型
    local commit_type="chore"
    local commit_scope=""
    local commit_subject=""

    if [[ "$has_new" == "true" && "$has_code" == "true" ]]; then
        commit_type="feat"
        commit_subject="添加新功能模块"
    elif [[ "$has_modified" == "true" && "$has_code" == "true" ]]; then
        if [[ "$has_tests" == "true" ]]; then
            commit_type="test"
            commit_subject="更新测试用例"
        else
            commit_type="fix"
            commit_subject="修复代码问题"
        fi
    elif [[ "$has_docs" == "true" ]]; then
        commit_type="docs"
        commit_subject="更新文档"
    elif [[ "$has_config" == "true" ]]; then
        commit_type="chore"
        commit_subject="更新配置文件"
    elif [[ "$has_deleted" == "true" ]]; then
        commit_type="chore"
        commit_subject="清理代码"
    fi

    # 根据目录结构推断scope
    local main_dir=$(echo "$changed_files" | head -1 | cut -d'/' -f1)
    if [[ -n "$main_dir" && "$main_dir" != "." ]]; then
        commit_scope="($main_dir)"
    fi

    # 如果变更文件较少,尝试生成更具体的描述
    if [[ $file_count -le 3 ]]; then
        local specific_desc=$(echo "$changed_files" | head -1 | xargs basename)
        commit_subject="更新 $specific_desc"
    fi

    echo "${commit_type}${commit_scope}: ${commit_subject}"
}

# 检查敏感文件
check_sensitive_files() {
    local sensitive_patterns=(
        "\.env$"
        "\.env\.local$"
        "credentials"
        "secret"
        "password"
        "api[_-]?key"
        "private[_-]?key"
        "id_rsa$"
        "\.pem$"
    )

    local staged_files=$(git diff --cached --name-only)
    local found_sensitive=false

    for pattern in "${sensitive_patterns[@]}"; do
        if echo "$staged_files" | grep -qiE "$pattern"; then
            log_warning "检测到可能包含敏感信息的文件: $(echo "$staged_files" | grep -iE "$pattern")"
            found_sensitive=true
        fi
    done

    if [[ "$found_sensitive" == "true" ]]; then
        log_warning "请确认这些文件不包含敏感信息"
        read -p "继续提交? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi
}

# 检查大文件
check_large_files() {
    local max_size=$((50 * 1024 * 1024)) # 50MB
    local staged_files=$(git diff --cached --name-only)

    while IFS= read -r file; do
        if [[ -f "$file" ]]; then
            local size=$(stat -f%z "$file" 2>/dev/null || stat -c%s "$file" 2>/dev/null || echo "0")
            if [[ $size -gt $max_size ]]; then
                log_warning "大文件检测: $file ($(numfmt --to=iec-i --suffix=B $size 2>/dev/null || echo "${size} bytes"))"
                log_info "考虑使用Git LFS管理大文件"
            fi
        fi
    done <<< "$staged_files"
}

# 暂存所有变更
stage_changes() {
    log_info "正在暂存变更..."
    git add -A

    local stats=$(analyze_changes)
    log_info "变更统计: $stats"
}

# 执行提交
perform_commit() {
    local commit_msg="$1"

    log_info "提交信息: $commit_msg"

    if git commit -m "$commit_msg"; then
        local commit_hash=$(git rev-parse --short HEAD)
        log_success "提交成功: $commit_hash"
        echo "$commit_hash"
    else
        log_error "提交失败"
        exit 1
    fi
}

# 显示提交摘要
show_commit_summary() {
    local commit_hash="$1"

    echo ""
    log_info "提交摘要:"
    git show --stat "$commit_hash" | head -20
}

# 主函数
main() {
    local custom_message="${1:-}"

    log_info "开始Git自动提交流程..."

    # 1. 检查Git仓库
    check_git_repo

    # 2. 暂存变更
    stage_changes

    # 3. 检查是否有变更
    check_changes

    # 4. 安全检查
    check_sensitive_files
    check_large_files

    # 5. 生成commit message
    local commit_message=$(generate_commit_message "$custom_message")

    # 6. 执行提交
    local commit_hash=$(perform_commit "$commit_message")

    # 7. 显示摘要
    show_commit_summary "$commit_hash"

    log_success "自动提交完成!"
}

# 运行主函数
main "$@"
