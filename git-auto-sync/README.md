# Git Auto Sync Skill

🚀 AI开发过程中的智能Git版本控制和GitHub同步工具

## 📋 简介

Git Auto Sync是一个强大的Claude Skill,专为AI辅助开发工作流设计。它能够在AI完成任务时自动管理代码提交、生成有意义的commit message,并自动同步到GitHub仓库。

### 核心特性

- ✅ **智能提交**: 自动分析代码变更,生成符合约定式提交(Conventional Commits)规范的消息
- 🔍 **安全检查**: 自动检测敏感文件和大文件,防止意外提交
- 🎯 **任务驱动**: 在AI任务完成节点自动触发提交
- 🌐 **GitHub集成**: 自动创建和管理GitHub仓库
- 🔄 **智能同步**: 自动处理拉取、推送和冲突检测
- 📊 **变更分析**: 详细的文件变更统计和分类

## 🛠️ 安装与配置

### 前置要求

1. **Git**: 版本 2.x 或更高
   ```bash
   git --version
   ```

2. **GitHub CLI**: 用于仓库管理
   ```bash
   # macOS
   brew install gh

   # Linux
   sudo apt install gh

   # Windows
   winget install --id GitHub.cli
   ```

3. **认证GitHub CLI**:
   ```bash
   gh auth login
   ```

### 安装Skill

1. **克隆或复制此skill到Claude skills目录**:
   ```bash
   # macOS/Linux
   cp -r git-auto-sync ~/.claude/skills/

   # 或者在Claude Code中
   # /plugin install git-auto-sync@local
   ```

2. **验证安装**:
   ```bash
   cd ~/.claude/skills/git-auto-sync
   ./scripts/auto-commit.sh --help
   ```

## 📚 使用指南

### 基础使用

#### 1. 项目初始化

当开始一个新项目时:

```
你: "初始化这个项目并创建GitHub仓库"

AI: 正在初始化项目...
    [执行 git init]
    [运行 repo-manager.sh create]

    请提供仓库信息:
    - 仓库名称: my-awesome-project
    - 可见性: private

    ✓ GitHub仓库已创建
    ✓ 远程仓库已配置
    ✓ 初始提交已完成
```

#### 2. 单任务自动提交

```
你: "修复用户登录验证错误,完成后自动提交"

AI: [修复代码...]

    检测到变更:
    - 修改: src/auth/login.js
    - 修改: tests/auth.test.js

    生成commit message: "fix(auth): 修复登录表单验证逻辑错误"

    ✓ 已提交: a1b2c3d
    ✓ 已推送到 origin/main
```

#### 3. 阶段性批量提交

```
你: "实现完整的用户认证模块,包括注册、登录和密码重置"

AI: [完成多个子任务...]

    完成的任务:
    1. ✓ 创建用户模型
    2. ✓ 实现注册API
    3. ✓ 实现登录API
    4. ✓ 添加密码重置功能

    检测到变更:
    - 新增: src/models/User.js
    - 新增: src/api/auth.js
    - 新增: tests/auth.test.js
    - 修改: src/routes/index.js

    生成commit message: "feat(auth): 完成用户认证模块实现"

    ✓ 已提交并同步
```

### 脚本直接使用

#### 自动提交

```bash
# 自动分析变更并提交
./scripts/auto-commit.sh

# 使用自定义commit message
./scripts/auto-commit.sh "feat: 添加新功能"
```

#### 仓库管理

```bash
# 创建GitHub仓库(交互式)
./scripts/repo-manager.sh create

# 查看仓库状态
./scripts/repo-manager.sh status

# 推送到远程
./scripts/repo-manager.sh push main
```

#### 完整同步

```bash
# 自动提交并同步
./scripts/full-sync.sh

# 使用自定义message并指定分支
./scripts/full-sync.sh "fix: 修复bug" dev
```

## 🎯 AI使用模式

### 模式1: 自动模式

AI在每个任务完成后自动执行提交和同步:

```yaml
触发条件:
  - TodoWrite标记任务为completed
  - 检测到文件变更

执行流程:
  1. 分析变更文件
  2. 生成commit message
  3. 执行auto-commit.sh
  4. 执行full-sync.sh
  5. 报告结果
```

### 模式2: 询问模式

AI在执行提交前询问用户:

```
AI: 任务已完成,检测到以下变更:
    - 新增: src/feature.js
    - 修改: package.json

    建议的commit message: "feat: 添加新功能模块"

    是否立即提交并同步? (yes/no/customize)
```

### 模式3: 批量模式

AI完成一组相关任务后统一提交:

```
AI: 已完成3个相关任务:
    1. ✓ 设计数据模型
    2. ✓ 实现API端点
    3. ✓ 添加单元测试

    是否批量提交这些变更? (yes/no)
```

## 📖 Commit Message规范

遵循[Conventional Commits](https://www.conventionalcommits.org/)规范:

### 格式

```
<type>(<scope>): <subject>

[optional body]

[optional footer]
```

### Type类型

| Type | 说明 | 示例 |
|------|------|------|
| `feat` | 新功能 | `feat(auth): 添加OAuth登录支持` |
| `fix` | Bug修复 | `fix(api): 修复用户查询接口500错误` |
| `docs` | 文档更新 | `docs: 更新API文档` |
| `style` | 代码格式 | `style: 统一代码缩进为2空格` |
| `refactor` | 重构 | `refactor(database): 优化查询性能` |
| `test` | 测试 | `test: 添加用户服务单元测试` |
| `chore` | 构建/工具 | `chore: 更新依赖包版本` |
| `perf` | 性能优化 | `perf: 优化图片加载速度` |

### 自动生成规则

脚本根据以下规则自动生成commit message:

1. **分析文件类型**:
   - 代码文件(.js, .py, .go等) → `feat`/`fix`
   - 测试文件 → `test`
   - 文档文件(.md) → `docs`
   - 配置文件 → `chore`

2. **检测变更类型**:
   - 新增文件 → `feat`
   - 修改文件 → `fix`/`refactor`
   - 删除文件 → `chore`

3. **推断scope**:
   - 根据目录结构(src/auth → scope: auth)
   - 单文件变更使用文件名

## ⚙️ 配置

### 创建配置文件

在项目根目录创建`.git-auto-sync.yml`:

```yaml
# 提交策略
commit:
  # 提交模式: auto(自动) | manual(手动) | ask(询问)
  mode: auto

  # 是否批量提交相关文件
  batch_related: true

  # 使用约定式提交格式
  conventional: true

# 同步设置
sync:
  # 提交后自动推送
  auto_push: true

  # 默认分支
  default_branch: main

  # 推送前拉取
  pull_before_push: true

# GitHub设置
github:
  # 自动创建仓库
  auto_create: true

  # 默认可见性
  default_visibility: private

# 安全检查
security:
  # 检测敏感文件
  check_sensitive: true

  # 检测大文件
  check_large_files: true

  # 大文件阈值(字节)
  large_file_threshold: 52428800  # 50MB

# 忽略模式
ignore_patterns:
  - "*.log"
  - "node_modules/"
  - ".env*"
  - "*.tmp"
```

## 🔒 安全特性

### 敏感文件检测

自动检测并警告以下模式的文件:
- `.env` 环境变量文件
- `credentials`、`secret`、`password` 相关文件
- `api_key`、`private_key` 密钥文件
- SSH密钥文件(`.pem`, `id_rsa`)

### 大文件检测

- 检测超过50MB的文件
- 建议使用Git LFS管理大文件
- 可配置阈值

### 提交前检查

- 验证`.gitignore`配置
- 检查是否有未解决的冲突
- 确认远程连接状态

## 🐛 故障排除

### 问题1: GitHub CLI未认证

```
错误: GitHub CLI 未认证
解决: gh auth login
```

### 问题2: 推送被拒绝

```
错误: push被拒绝
原因: 远程有新提交
解决: 脚本会自动拉取并重试
```

### 问题3: 冲突检测

```
警告: 检测到分叉历史
建议: 手动解决冲突后再运行
命令: git pull --rebase origin main
```

### 问题4: 大文件警告

```
警告: 检测到大文件 assets/video.mp4 (150MB)
建议: 使用Git LFS
命令:
  git lfs install
  git lfs track "*.mp4"
  git add .gitattributes
```

## 📊 工作流示例

### 完整开发流程

```mermaid
graph TD
    A[开始任务] --> B[AI实现功能]
    B --> C[任务完成]
    C --> D{检测变更}
    D -->|有变更| E[分析文件]
    D -->|无变更| Z[结束]
    E --> F[生成commit message]
    F --> G[安全检查]
    G --> H[执行提交]
    H --> I[拉取远程更新]
    I --> J{有冲突?}
    J -->|有| K[提示用户]
    J -->|无| L[推送到远程]
    L --> M[报告结果]
    M --> Z
```

## 🤝 贡献

欢迎提交Issues和Pull Requests!

## 📄 许可证

Apache 2.0 License

## 🔗 相关资源

- [Conventional Commits](https://www.conventionalcommits.org/)
- [GitHub CLI文档](https://cli.github.com/manual/)
- [Git最佳实践](https://git-scm.com/book/zh/v2)
- [Claude Skills文档](https://support.claude.com/en/articles/12512198-creating-custom-skills)
