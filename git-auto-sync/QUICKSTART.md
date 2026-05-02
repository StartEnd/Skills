# 快速开始指南

本指南将帮助您在5分钟内开始使用Git Auto Sync skill。

## 📦 安装步骤

### 1. 安装依赖

```bash
# 检查Git版本(需要2.x+)
git --version

# 安装GitHub CLI
# macOS
brew install gh

# Ubuntu/Debian
sudo apt install gh

# Windows
winget install --id GitHub.cli
```

### 2. 认证GitHub

```bash
# 登录GitHub
gh auth login

# 选择:
# - GitHub.com
# - HTTPS
# - 登录方式(浏览器或token)
```

### 3. 验证安装

```bash
# 检查GitHub CLI状态
gh auth status

# 应该看到: ✓ Logged in to github.com as <username>
```

## 🚀 第一次使用

### 场景1: 新项目初始化

1. **创建项目目录**:
   ```bash
   mkdir my-new-project
   cd my-new-project
   ```

2. **在Claude中说**:
   ```
   "使用git-auto-sync skill初始化这个项目并创建GitHub仓库"
   ```

3. **AI会执行**:
   - 初始化Git仓库
   - 创建GitHub远程仓库
   - 配置remote origin
   - 创建初始提交

### 场景2: 现有项目添加GitHub同步

1. **进入项目目录**:
   ```bash
   cd existing-project
   ```

2. **在Claude中说**:
   ```
   "为这个项目设置GitHub同步,仓库名为 my-existing-project"
   ```

3. **AI会执行**:
   - 检查Git状态
   - 创建GitHub仓库
   - 推送现有代码

## 🎯 基础使用示例

### 示例1: 修复Bug并自动提交

**用户**: "修复登录页面的表单验证问题,完成后自动提交"

**AI执行流程**:
1. 分析问题
2. 修改代码
3. 运行测试
4. 自动执行:
   ```bash
   ./scripts/auto-commit.sh "fix(auth): 修复登录表单验证逻辑"
   ./scripts/full-sync.sh
   ```
5. 报告结果:
   ```
   ✓ 已提交: abc123f
   ✓ 已推送到 origin/main
   📎 https://github.com/username/repo/commit/abc123f
   ```

### 示例2: 添加新功能

**用户**: "添加用户头像上传功能"

**AI执行流程**:
1. 创建新文件和修改相关代码
2. 完成后自动提交:
   ```
   检测到变更:
   - 新增: src/api/upload.js
   - 新增: src/components/AvatarUpload.js
   - 修改: src/routes/user.js

   Commit: "feat(user): 添加头像上传功能"
   ```

### 示例3: 批量任务提交

**用户**: "实现完整的评论系统,包括发布、回复、删除功能"

**AI执行流程**:
1. 完成所有子任务
2. 批量提交:
   ```
   完成的任务:
   ✓ 1. 创建评论模型
   ✓ 2. 实现发布API
   ✓ 3. 实现回复API
   ✓ 4. 实现删除API
   ✓ 5. 添加单元测试

   Commit: "feat(comments): 实现完整的评论系统"
   ```

## 🔧 手动使用脚本

### 基础命令

```bash
# 自动提交当前变更
cd /path/to/your/project
~/.claude/skills/git-auto-sync/scripts/auto-commit.sh

# 使用自定义message
~/.claude/skills/git-auto-sync/scripts/auto-commit.sh "feat: 添加新功能"

# 完整同步(提交+推送)
~/.claude/skills/git-auto-sync/scripts/full-sync.sh

# 创建GitHub仓库
~/.claude/skills/git-auto-sync/scripts/repo-manager.sh create

# 查看状态
~/.claude/skills/git-auto-sync/scripts/repo-manager.sh status
```

### 创建命令别名(可选)

在 `~/.bashrc` 或 `~/.zshrc` 中添加:

```bash
# Git Auto Sync别名
alias gas-commit='~/.claude/skills/git-auto-sync/scripts/auto-commit.sh'
alias gas-sync='~/.claude/skills/git-auto-sync/scripts/full-sync.sh'
alias gas-repo='~/.claude/skills/git-auto-sync/scripts/repo-manager.sh'
```

然后可以直接使用:
```bash
gas-commit "feat: 新功能"
gas-sync
gas-repo status
```

## 📋 常见工作流

### 工作流1: 功能开发

```
1. 开始新功能
   你: "创建用户设置页面"
   AI: [开发代码...]

2. 自动提交
   AI: ✓ feat(user): 添加用户设置页面

3. 继续开发
   你: "添加密码修改功能"
   AI: [开发代码...]

4. 自动提交
   AI: ✓ feat(user): 添加密码修改功能

5. 查看历史
   git log --oneline
```

### 工作流2: Bug修复

```
1. 发现问题
   你: "用户报告无法上传图片"

2. 诊断并修复
   AI: [分析并修复代码...]

3. 自动提交
   AI: ✓ fix(upload): 修复图片上传失败问题

4. 验证修复
   你: "运行测试验证修复"
   AI: [运行测试...]
```

### 工作流3: 重构代码

```
1. 计划重构
   你: "重构用户认证模块,提高代码可读性"

2. 执行重构
   AI: [重构代码...]

3. 自动提交
   AI: ✓ refactor(auth): 重构认证模块提高可维护性
```

## 🔍 验证安装

运行以下命令确认everything工作正常:

```bash
# 1. 检查脚本存在
ls -l ~/.claude/skills/git-auto-sync/scripts/

# 2. 检查脚本可执行
~/.claude/skills/git-auto-sync/scripts/auto-commit.sh --help

# 3. 检查Git配置
git config --global user.name
git config --global user.email

# 4. 检查GitHub认证
gh auth status

# 5. 测试创建仓库(可选)
cd /tmp/test-project
git init
echo "# Test" > README.md
~/.claude/skills/git-auto-sync/scripts/repo-manager.sh create
```

## ⚡ 快速参考

### AI触发提交的方式

| 用户说法 | AI行为 |
|---------|--------|
| "完成后提交" | 任务完成后自动提交 |
| "自动提交" | 立即检查并提交当前变更 |
| "提交到GitHub" | 提交并推送到远程 |
| "创建commit" | 仅提交不推送 |

### Commit类型速查

| 变更类型 | Commit Type | 示例 |
|---------|-------------|------|
| 新增功能 | `feat` | feat(auth): 添加OAuth登录 |
| 修复Bug | `fix` | fix(api): 修复500错误 |
| 文档更新 | `docs` | docs: 更新API文档 |
| 代码重构 | `refactor` | refactor: 优化查询逻辑 |
| 性能优化 | `perf` | perf: 减少API响应时间 |
| 添加测试 | `test` | test: 添加用户模块测试 |

## 🆘 遇到问题?

### 问题: "GitHub CLI未认证"

```bash
# 解决方案
gh auth login
# 按提示完成认证
```

### 问题: "推送被拒绝"

```bash
# 解决方案: 先拉取远程更新
git pull origin main
# 然后重新运行同步
~/.claude/skills/git-auto-sync/scripts/full-sync.sh
```

### 问题: "检测到敏感文件"

```bash
# 解决方案: 将敏感文件添加到.gitignore
echo ".env" >> .gitignore
echo ".env.local" >> .gitignore
git add .gitignore
```

## 🎓 下一步

- 阅读完整的 [README.md](README.md)
- 查看 [配置示例](config.example.yml)
- 了解 [SKILL.md](SKILL.md) 中的AI使用指南

## 💡 提示

- **使用描述性的任务说明**: 明确告诉AI你在做什么,这样生成的commit message会更准确
- **定期同步**: 重要变更及时推送到GitHub
- **检查commit历史**: 偶尔运行 `git log` 查看AI生成的commits
- **自定义配置**: 根据需要调整 `.git-auto-sync.yml` 配置

开始享受自动化的Git工作流吧! 🚀
