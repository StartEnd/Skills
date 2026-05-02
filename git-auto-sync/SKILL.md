---
name: git-auto-sync
description: AI开发过程中自动化Git提交、GitHub仓库管理和同步。在任务完成节点自动提交代码,创建和维护GitHub仓库,智能生成commit message,支持阶段性任务的版本控制管理。
---

# Git Auto Sync

自动化AI开发工作流中的Git版本控制和GitHub同步,让AI能够在完成任务时自动管理代码提交和远程同步。

## 核心功能

### 🔄 智能提交管理
- **任务完成触发**: 在AI完成单个任务或阶段性任务时自动创建commit
- **智能commit message**: 基于文件变更内容自动生成有意义的提交信息
- **变更分析**: 自动检测新增/修改/删除的文件并分类提交

### 🚀 GitHub仓库管理
- **自动创建仓库**: 首次同步时自动在GitHub创建仓库
- **仓库配置**: 自动配置remote、设置默认分支
- **智能检测**: 检测已存在仓库避免重复创建

### 🔁 同步策略
- **自动push**: 提交后自动推送到远程仓库
- **分支管理**: 支持主分支和特性分支的自动管理
- **冲突提示**: 检测潜在冲突并提供解决建议

## 使用场景

### 场景1: 单任务自动提交
当AI完成一个独立任务(如修复bug、添加功能)时:
```
用户: "修复登录页面的验证错误"
AI: [完成修复后]
   → 自动分析变更文件
   → 生成commit: "fix: 修复登录页面表单验证逻辑错误"
   → 自动提交并push
```

### 场景2: 阶段性批量提交
当AI完成一系列相关任务时:
```
用户: "实现用户认证模块"
AI: [完成多个子任务后]
   → Task 1: 创建用户模型
   → Task 2: 实现登录API
   → Task 3: 添加JWT验证
   → 自动创建结构化commit: "feat: 完成用户认证模块实现"
   → 批量提交相关文件
```

### 场景3: 项目初始化
首次使用时自动设置:
```
用户: "初始化项目并同步到GitHub"
AI: → 检测是否为git仓库,未初始化则执行git init
   → 询问GitHub仓库信息(名称、是否公开)
   → 使用gh CLI创建远程仓库
   → 配置remote origin
   → 提交初始文件并push
```

## 工作流程

### 自动触发时机
1. **任务完成钩子**: 当AI标记todo为completed时
2. **显式请求**: 用户明确要求提交时
3. **阶段完成**: 完成一组相关任务时

### 提交前检查清单
- ✅ 确认当前在git仓库中
- ✅ 检查是否有未提交的变更
- ✅ 验证远程仓库连接状态
- ✅ 检测潜在的大文件或敏感信息

### 智能Commit Message生成规则
遵循Conventional Commits规范:
```
<type>(<scope>): <subject>

<body>

<footer>
```

**Type类型**:
- `feat`: 新功能
- `fix`: Bug修复
- `docs`: 文档更新
- `style`: 代码格式调整
- `refactor`: 重构
- `test`: 测试相关
- `chore`: 构建/工具配置

**生成策略**:
1. 分析git diff获取变更文件
2. 根据文件路径和内容推断变更类型
3. 提取关键变更点生成简洁描述
4. 多文件变更时生成统一主题

## 配置选项

### 环境要求
- Git 已安装并配置
- GitHub CLI (`gh`) 已安装并认证
- 当前目录在项目根目录

### 可配置参数
```yaml
# 提交策略
commit_strategy:
  mode: auto              # auto | manual | ask
  batch_related: true     # 是否批量提交相关文件

# 同步设置
sync:
  auto_push: true         # 提交后自动push
  branch: main            # 默认分支

# GitHub设置
github:
  auto_create_repo: true  # 自动创建仓库
  default_visibility: private  # public | private

# 提交信息
commit_message:
  use_conventional: true  # 使用约定式提交格式
  auto_generate: true     # 自动生成commit message
  include_file_list: false # 在body中列出变更文件
```

## 命令参考

### 基础命令
```bash
# 初始化Git仓库并创建GitHub远程仓库
./scripts/init-repo.sh <repo-name> [--public]

# 智能提交当前变更
./scripts/auto-commit.sh [commit-message]

# 同步到远程仓库
./scripts/sync-remote.sh [branch-name]

# 完整工作流(提交+推送)
./scripts/full-sync.sh [commit-message]
```

### 高级用法
```bash
# 分析变更并生成建议的commit message
./scripts/analyze-changes.sh

# 检查仓库状态和健康度
./scripts/check-repo-status.sh

# 设置自动同步钩子
./scripts/setup-hooks.sh
```

## AI使用指南

### 自动化流程
当AI完成任务时,应该:
1. **评估变更范围**: 检查本次任务涉及的文件数量和类型
2. **生成提交信息**: 基于任务描述和文件变更生成commit message
3. **执行提交**: 调用auto-commit.sh脚本
4. **验证结果**: 确认提交成功并检查远程同步状态
5. **报告用户**: 告知提交的文件和commit hash

### 最佳实践
- **原子提交**: 每个commit只包含一个逻辑变更
- **清晰描述**: commit message准确反映变更内容
- **及时同步**: 重要任务完成后立即push到远程
- **分支策略**: 大型功能使用特性分支开发
- **安全检查**: 提交前检查是否包含敏感信息

### 错误处理
如遇到以下情况,AI应:
- **冲突检测**: 提示用户手动解决冲突
- **网络问题**: 保存本地提交,稍后重试push
- **权限错误**: 引导用户检查GitHub认证状态
- **仓库不存在**: 询问是否创建新仓库

## 示例交互

### 示例1: 完成功能开发
```
用户: "添加用户注册功能,完成后自动提交"

AI: 我将实现用户注册功能并自动提交到Git。

[实现代码...]

✅ 功能已完成,检测到以下变更:
  - 新增: src/api/auth.js
  - 修改: src/routes/index.js
  - 新增: tests/auth.test.js

正在生成commit...
📝 Commit message: "feat(auth): 添加用户注册API端点和表单验证"

正在提交...
✓ 已提交: abc123f
✓ 已推送到 origin/main

GitHub链接: https://github.com/username/repo/commit/abc123f
```

### 示例2: 项目初始化
```
用户: "这是新项目,帮我初始化Git并创建GitHub仓库"

AI: 我将为您初始化Git仓库并设置GitHub远程仓库。

请提供以下信息:
1. GitHub仓库名称: [my-awesome-project]
2. 仓库可见性: [public/private]

[用户输入: my-awesome-project, private]

执行中...
✓ Git仓库已初始化
✓ GitHub仓库已创建: https://github.com/username/my-awesome-project
✓ 远程仓库已配置
✓ 初始提交已完成

您可以开始开发了,我会在任务完成时自动提交代码。
```

## 安全注意事项

⚠️ **重要提醒**:
- 自动提交前会检查 `.gitignore` 配置
- 不会自动提交包含密钥、密码等敏感信息的文件
- 大文件(>50MB)会提示警告
- 建议定期review自动生成的commits

## 依赖项
- Git 2.x+
- GitHub CLI (`gh`) 3.x+
- bash/zsh shell
- jq (用于JSON处理)

## 贡献指南
欢迎提交issues和pull requests来改进此skill!

## 许可证
Apache 2.0
